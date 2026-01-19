const db = require("../config/db");
const bcryptjs = require("bcryptjs");

module.exports = {
  saveOTP: async (email, code) => {
    await db.query(
      `INSERT INTO password_otps (email, otp_code, expires_at, created_at) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 5 MINUTE), NOW())`,
      [email, code]
    );
  },

  verifyOTP: async (email, code) => {
    const [rows] = await db.query(
      `SELECT * FROM password_otps WHERE email = ? AND otp_code = ? AND expires_at > NOW() ORDER BY id DESC LIMIT 1`,
      [email, code]
    );
    return rows.length > 0;
  },

  invalidateOTP: async (email) => {
    await db.query(`DELETE FROM password_otps WHERE email = ?`, [email]);
  },

  resetPassword: async (email, newPassword) => {
    const hashedPassword = await bcryptjs.hash(String(newPassword), 10);
    const query = `UPDATE users SET password = ? WHERE email = ?`;
    await db.query(query, [hashedPassword, email]);

    // check if the email exists in users table
    const [rows] = await db.query(`SELECT * FROM users WHERE email = ?`, [
      email,
    ]);
    if (rows.length === 0) {
      throw new Error("This email is not registered yet.");
    }
    // delete OTP record after successful password reset
    await db.query(`DELETE FROM password_otps WHERE email = ?`, [email]);
  },
};
