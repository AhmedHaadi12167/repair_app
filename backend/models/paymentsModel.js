const db = require("../config/db");
const Notifications = require("./notificationsModel");

module.exports = {
  createPayment: async (paymentData) => {
    const conn = await db.getConnection();

    try {
      await conn.beginTransaction();

      // Insert into payments
      const insertSql = `
        INSERT INTO payments (repair_id, amount, note, method, created_at)
        VALUES (?, ?, ?, ?, ?)
      `;
      const insertValues = [
        paymentData.repair_id,
        paymentData.amount,
        paymentData.note || "",
        paymentData.method,
        paymentData.created_at || new Date(),
      ];
      await conn.query(insertSql, insertValues);

      // Update repair's payment status to Paid
      const updateSql = `UPDATE repair_list SET payment_status = 1 WHERE id = ?`;
      await conn.query(updateSql, [paymentData.repair_id]);

      // 1. Get customer user_id from repair_list
      const [rows] = await conn.query(
        `SELECT user_id FROM repair_list WHERE id = ?`,
        [paymentData.repair_id]
      );
      const customerUserId = rows[0]?.user_id;

      const message = `💰 Payment of $${paymentData.amount} received from user #${customerUserId} for Repair #${paymentData.repair_id}.`;

      // 2. Send notification to the customer
      await Notifications.createNotification({
        user_id: customerUserId,
        message: `You paid a total of $${paymentData.amount} for Repair #${paymentData.repair_id}.`,
      });

      // prevent duplicate global notification
      const [existing] = await db.query(
        `SELECT id FROM notifications WHERE user_id IS NULL AND message = ? AND created_at >= NOW() - INTERVAL 1 MINUTE`,
        [message]
      );

      if (existing.length === 0) {
        await Notifications.createNotification({ user_id: null, message });
      }

      await conn.commit();
      return { success: true, message: "Payment successful." };
    } catch (error) {
      await conn.rollback();
      console.error("Payment Error:", error);
      throw error;
    } finally {
      conn.release();
    }
  },
};
