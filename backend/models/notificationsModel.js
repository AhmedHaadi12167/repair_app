const db = require("../config/db");

module.exports = {
  getAllNotifications: async () => {
    const sql = `SELECT * FROM notifications where user_id is null ORDER BY created_at DESC`;
    const [results] = await db.query(sql);
    return results;
  },

  createNotification: async ({ user_id, message }) => {
    const sql = `
      INSERT INTO notifications (user_id, message, created_at)
      VALUES (?, ?, NOW())
    `;
    const [result] = await db.query(sql, [user_id, message]);
    return result;
  },

  getUserNotifications: async (userId) => {
    const sql = `
      SELECT * FROM notifications
      WHERE user_id = ?
      ORDER BY created_at DESC
    `;
    const [results] = await db.query(sql, [userId]);
    return results;
  },

  markAsRead: async (userId) => {
    const sql = `UPDATE notifications SET is_read = 1 WHERE user_id = ?`;
    const [result] = await db.query(sql, [userId]);
    return result;
  },

  getUnreadNotificationCount: async (userId) => {
    const [rows] = await db.query(
      `SELECT COUNT(*) AS unreadCount FROM notifications WHERE (user_id = ? OR user_id is NULL) AND is_read = 0`,
      [userId]
    );
    return rows[0].unreadCount || 0;
  },

  markAllAsRead: async (userId) => {
    await db.query(
      `UPDATE notifications SET is_read = 1 WHERE (user_id = ? OR user_id IS NULL) AND is_read = 0`,
      [userId]
    );
  },
};
