const db = require("../config/db");
const { get } = require("../routes/repairsRouter");

module.exports = {
  getAllServices: async () => {
    const [rows] = await db.query("SELECT * FROM service_list");
    return rows;
  },
  getServiceByRepairId: async (id) => {
    const [rows] = await db.query(
      "SELECT * FROM service_list WHERE repair_id = ?",
      [id]
    );
    return rows[0];
  },

  createService: async (Newservice) => {
    const {
      id,
      service,
      description,
      cost,
      deleteFlag,
      dateCreated,
      dateUpdated,
    } = Newservice;
    const [result] = await db.query(
      "INSERT INTO service_list (id, service, description, cost, delete_flag, date_created, date_updated) VALUES (?, ?, ?, ?, ?, ?, ?)",
      [id, service, description, cost, deleteFlag, dateCreated, dateUpdated]
    );
    return result.insertId;
  },

  updateService: async (id, service) => {
    const fields = [];
    const values = [];
    try {
      for (const key in service) {
        if (service[key] !== undefined) {
          fields.push(`${key} = ?`);
          values.push(service[key]);
        }
      }

      fields.push(`date_updated = NOW()`);

      if (fields.length === 0) {
        throw new Error("No fields to update");
      }

      const sql = `UPDATE service_list SET ${fields.join(", ")} WHERE id = ?`;

      values.push(id);
      const [result] = await db.query(sql, values);
      if (result.affectedRows === 0) {
        throw new Error("Service not found or no changes made");
      }

      return result;
    } catch (error) {
      throw new Error(`Error updating service: ${error.message}`);
    }
  },

  deleteService: async (id) => {
    const [result] = await db.query("DELETE FROM service_list WHERE id = ?", [
      id,
    ]);
    return result;
  },

  getServiceById: async (id) => {
    const [rows] = await db.query("SELECT * FROM service_list WHERE id = ?", [
      id,
    ]);
    return rows[0];
  },
};
