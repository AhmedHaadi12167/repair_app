const db = require("../config/db");
const Notifications = require("../models/notificationsModel");
const repairContoller = require("../controllers/repairsController");
const { updateRepair } = require("./repairsModel");

module.exports = {
  createRepairRequest: async (repairRequest) => {
    const [result] = await db.query(
      "INSERT INTO repair_requests (user_id, device_brand, issue_type, details, requested_at, updated_at) VALUES (?, ?, ?, ?, NOW(), null)",
      [
        repairRequest.user_id,
        repairRequest.device_brand,
        repairRequest.issue_type,
        repairRequest.details,
      ]
    );
    return result;
  },

  getAllRequests: async () => {
    const [result] =
      await db.query(`SELECT rq.*, CONCAT(u.firstname, ' ', u.middlename, ' ', u.lastname) as user
       FROM repair_requests rq JOIN users u ON u.id = rq.user_id
       ORDER BY rq.requested_at DESC`);

    return result;
  },

  updateRequestStatus: async (requestId, newStatus) => {
    const conn = await db.getConnection();
    try {
      await conn.beginTransaction();

      // Get request data
      const [rows] = await conn.query(
        `SELECT * FROM repair_requests WHERE id = ?`,
        [requestId]
      );
      const request = rows[0];
      if (!request) throw new Error("Request not found");

      let message = "";

      if (newStatus.toLowerCase() === "approved") {
        // Generate repair code
        const code = await repairContoller.generateCode();

        // Insert into repair_list
        const [result] = await conn.query(
          `
        INSERT INTO repair_list (code, client_id, user_id, remarks, status, date_created)
        VALUES (?, ?, ?, ?, ?, NOW())
        `,
          [code, null, request.user_id, request.details, 0]
        );

        message = `✅ Your request has been approved. Check your repair status under 'Repairs'.`;
      } else if (
        newStatus.toLowerCase() === "reject" ||
        newStatus.toLowerCase() === "rejected"
      ) {
        //Delete the request from repair_requests
        await conn.query(`DELETE FROM repair_requests WHERE id = ?`, [
          requestId,
        ]);

        message = `❌ Your repair request was rejected. Please contact support for more info.`;
      } else {
        throw new Error("Invalid status provided");
      }

      // Update request status
      await conn.query(
        `UPDATE repair_requests SET status = ?, updated_at = NOW() WHERE id = ?`,
        [newStatus, requestId]
      );

      // Send notification
      await Notifications.createNotification({
        user_id: request.user_id,
        message: message,
      });

      await conn.commit();
      return { success: true };
    } catch (err) {
      await conn.rollback();
      throw err;
    } finally {
      conn.release();
    }
  },

  updateRepairRequest: async (repairId) => {
    const values = [];
    const updates = [];

    if (repairId) {
      updates.push(`id = ?`);
      values.push(repairId);
    }

    if (updates.length === 0) {
      throw new Error("No valid fields provided for update");
    }

    const query = `UPDATE repair_requests SET ${updates.join(
      ", "
    )} WHERE id = ?`;
    await db.query(query, [...values, repairId]);
  },
};
