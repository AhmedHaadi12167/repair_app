const db = require("../config/db");
const bcryptjs = require("bcryptjs");

module.exports = {
  getAllUsers: async () => {
    try {
      const [rows] = await db.query("SELECT * FROM users");
      return rows;
    } catch (error) {
      throw new Error("Error fetching users: " + error.message);
    }
  },

  createUser: async (userData) => {
    try {
      const {
        firstname,
        middlename,
        lastname,
        email,
        username,
        password,
        type,
        avatar,
        last_login,
        status,
        date_added = new Date(),
        date_updated,
      } = userData;
      const hashedPassword = await bcryptjs.hash(password, 10);
      const [result] = await db.query(
        "INSERT INTO users (firstname, middlename, lastname, email, username, password, type, avatar, last_login, status, date_added, date_updated) VALUES (?, ?, ?, ?,?, ?, ?, ?, ?, ?, ?, ?)",
        [
          firstname,
          middlename,
          lastname,
          email,
          username,
          hashedPassword,
          type || "Customer",
          avatar || null,
          last_login,
          status || 1,
          date_added || new Date(),
          date_updated,
        ]
      );
      return { id: result.insertId, ...userData };
    } catch (error) {
      throw new Error("Error creating user: " + error.message);
    }
  },

  getUserById: async (id) => {
    try {
      const [rows] = await db.query("SELECT * FROM users WHERE id = ?", [id]);
      if (rows.length === 0) {
        throw new Error("User not found");
      }
      return rows[0];
    } catch (error) {
      throw new Error("Error fetching user: " + error.message);
    }
  },

  updateUser: async (id, userData) => {
    const fields = [];
    const values = [];

    // Fetch current user data (to compare password if needed)
    const [rows] = await db.query("SELECT password FROM users WHERE id = ?", [
      id,
    ]);
    if (rows.length === 0) throw new Error("User not found");

    const currentPasswordHash = rows[0].password;

    for (const [key, value] of Object.entries(userData)) {
      if (key !== "id" && value !== undefined && value !== "") {
        if (key === "password") {
          // Compare new password (plaintext) with existing hashed password
          const isSame = await bcryptjs.compare(
            String(value),
            currentPasswordHash
          );
          if (!isSame) {
            const hashedPassword = await bcryptjs.hash(String(value), 10);
            fields.push(`${key} = ?`);
            values.push(hashedPassword);
          }
          // If it's the same, skip updating password
        } else {
          fields.push(`${key} = ?`);
          values.push(value);
        }
      }
    }

    if (fields.length === 0) {
      throw new Error("No fields to update");
    }

    values.push(id);

    try {
      const query = `UPDATE users SET ${fields.join(", ")} WHERE id = ?`;
      const [result] = await db.query(query, values);

      if (result.affectedRows === 0) {
        throw new Error("User not found or no changes made");
      }

      const response = { id, ...userData };
      delete response.password;

      return response;
    } catch (error) {
      throw new Error("Error updating user: " + error.message);
    }
  },

  deleteUser: async (id) => {
    try {
      const [result] = await db.query("DELETE FROM users WHERE id = ?", [id]);
      if (result.affectedRows === 0) {
        throw new Error("User not found");
      }
      return { message: "User deleted successfully" };
    } catch (error) {
      throw new Error("Error deleting user: " + error.message);
    }
  },

  loginUser: async function (username, password) {
    try {
      const [rows] = await db.query("SELECT * FROM users WHERE username = ?", [
        username,
      ]);

      if (rows.length === 0) {
        throw new Error("Invalid username or password");
      }

      const user = rows[0];

      const isMatch = await bcryptjs.compare(password, user.password);
      if (!isMatch) {
        throw new Error("Invalid username or password");
      }

      // Optional: remove password before returning
      delete user.password;

      return user;
    } catch (error) {
      throw new Error("Login failed: " + error.message);
    }
  },
};
