const db = require("../config/db");

module.exports = {
  getAllClients: async () => {
    const sql = `SELECT *,CONCAT(firstname, ' ', middlename, ' ', lastname) AS name FROM client_list Order by name ASC`;
    const [results] = await db.query(sql);
    return results;
  },

  updateClient: async (id, updatedData) => {
    const fields = [];
    const values = [];

    for (const key in updatedData) {
      fields.push(`${key} = ?`);
      values.push(updatedData[key]);
    }

    if (fields.length === 0) {
      throw new Error("No fields to update");
    }

    // date_updated should be set to current date
    fields.push("date_updated = NOW()");

    const sql = `UPDATE client_list SET ${fields.join(", ")} WHERE id = ?`;
    values.push(id); // Add id at the end

    const [result] = await db.query(sql, values);
    return result;
  },
  getClientById: async (id) => {
    const sql = `SELECT *,CONCAT(firstname, ' ', middlename, ' ', lastname) AS name FROM client_list WHERE id = ?`;
    const [results] = await db.query(sql, [id]);
    return results[0]; // Return the first result
  },

  deleteClientById: async (id) => {
    const sql = `DELETE FROM client_list WHERE id = ?`;
    const [result] = await db.query(sql, [id]);
    return result;
  },

  createClient: async (clientData) => {
    const sql = `INSERT INTO client_list (firstname, middlename, lastname, email, contact, address, date_created) VALUES (?, ?, ?, ?, ?, ?, ?)`;
    const values = [
      clientData.firstname,
      clientData.middlename,
      clientData.lastname,
      clientData.email,
      clientData.contact,
      clientData.address,
      clientData.date_created || new Date(),
    ];
    return db.query(sql, values);
  },
};
