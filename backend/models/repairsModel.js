const db = require("../config/db");

module.exports = {
  getAllRepairs: async () => {
    const [rows] = await db.query(`SELECT 
  r.*,
  COALESCE(
    CONCAT(u.firstname, ' ', u.middlename, ' ', u.lastname),  -- user full name if exists
    CONCAT(c.lastname, ' ', c.firstname, ' ', c.middlename) -- else client full name
  ) AS client
  FROM repair_list r
  LEFT JOIN users u ON r.user_id = u.id
  LEFT JOIN client_list c ON r.client_id = c.id`);
    return rows;
  },
  getRepairsByStatus: async (status) => {
    const [rows] = await db.query(
      "SELECT * FROM repair_list WHERE status = ?",
      [status]
    );
    return rows;
  },
  getSomeRepairs: async () => {
    const [rows] = await db.query(
      `SELECT r.id, r.client_id,r.date_created, r.code,c.firstname,c.middlename,c.lastname,r.status FROM repair_list r INNER JOIN client_list c on r.client_id = c.id
      ORDER BY r.code DESC`
    );
    return rows;
  },

  findRepairByCode: async (code) => {
    const [rows] = await db.query("SELECT * FROM repair_list WHERE code = ?", [
      code,
    ]);
    return rows;
  },

  createRepair: async (repair) => {
    const [result] = await db.query(
      "INSERT INTO repair_list (code, client_id, user_id,  remarks, total_amount,payment_status, status, date_created, date_updated) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
      [
        repair.code,
        repair.client_id,
        repair.user_id,
        repair.remarks,
        repair.total_amount || 0,
        repair.payment_status || 0,
        repair.status || 0,
        repair.date_created ||
          new Date().toISOString().slice(0, 19).replace("T", " "),
        repair.date_updated ||
          new Date().toISOString().slice(0, 19).replace("T", " "),
      ]
    );

    return result;
  },

  getRepairsDetailsByRepairId: async (id) => {
    const [rows] = await db.query(
      `SELECT 
        r.*,
        COALESCE(
          CONCAT(u.firstname, ' ', u.middlename, ' ', u.lastname),  
          CONCAT(c.lastname, ' ', c.firstname, ' ', c.middlename) 
        ) AS client
      FROM repair_list r
      LEFT JOIN users u ON r.user_id = u.id
      LEFT JOIN client_list c ON r.client_id = c.id
    WHERE r.id = ?; `,
      [id]
    );
    return rows;
  },
  getRepairServicesById: async (id) => {
    const [rows] = await db.query(
      `SELECT rs.*, s.service 
    FROM repair_services rs 
    INNER JOIN service_list s ON rs.service_id = s.id 
    WHERE rs.repair_id = ?`,
      [id]
    );
    return rows;
  },

  getRepairMaterialById: async (id) => {
    const [rows] = await db.query(
      `SELECT 
      mv.id AS variant_id,
      m.material,
      rm.repair_id,
      rm.used_quantity,
      mv.material_id,
      mv.cost,
      mv.variant_name,
      mv.variant_type
    FROM repair_list r
    JOIN repair_materials rm ON r.id = rm.repair_id
    JOIN material_variants mv ON mv.id = rm.variant_id
    JOIN materials m ON m.id = mv.material_id
    WHERE r.id = ?;
    `,
      [id]
    );
    return rows;
  },

  updateRepair: async (id, updatedData) => {
    const fields = [];
    const values = [];

    for (const key in updatedData) {
      fields.push(`${key} = ?`);
      values.push(updatedData[key]);
    }

    if (fields.length === 0) {
      throw new Error("No fields to update");
    }

    const sql = `UPDATE repair_list SET ${fields.join(", ")} WHERE id = ?`;
    values.push(id); // Add id at the end

    const [result] = await db.query(sql, values);
    return result;
  },

  deleteRepair: async (id) => {
    const conn = await db.getConnection();
    try {
      await conn.beginTransaction();

      // Delete from child tables first
      await conn.query("DELETE FROM repair_services WHERE repair_id = ?", [id]);
      await conn.query("DELETE FROM repair_materials WHERE repair_id = ?", [
        id,
      ]);

      // Now delete from the parent table
      const [result] = await conn.query(
        "DELETE FROM repair_list WHERE id = ?",
        [id]
      );

      await conn.commit();
      return result.affectedRows > 0;
    } catch (err) {
      await conn.rollback();
      console.error(err);
      return false;
    } finally {
      conn.release();
    }
  },

  updateRepairServiceById: async (id, updatedData) => {
    const fields = [];
    const values = [];

    // Build the SET clause dynamically from the updatedData object
    for (const key in updatedData) {
      fields.push(`${key} = ?`);
      values.push(updatedData[key]);
    }

    // If no fields provided to update
    if (fields.length === 0) {
      throw new Error("No fields to update");
    }

    // Final SQL statement
    const sql = `UPDATE repair_services SET ${fields.join(
      ", "
    )} WHERE repair_id = ?`;
    values.push(id);

    // Execute the query
    const [result] = await db.query(sql, values);
    return result;
  },

  deleteServiceByRepairId: async (id) => {
    const [result] = await db.query(
      "DELETE FROM repair_services WHERE repair_id = ?",
      [id]
    );
    return result.affectedRows > 0;
  },

  updateRepairMaterialById: async (id, updatedData) => {
    const fields = [];
    const values = [];

    // Build the SET clause dynamically from the updatedData object
    for (const key in updatedData) {
      fields.push(`${key} = ?`);
      values.push(updatedData[key]);
    }

    // If no fields provided to update
    if (fields.length === 0) {
      throw new Error("No fields to update");
    }

    // Final SQL statement
    const sql = `UPDATE repair_materials SET ${fields.join(
      ", "
    )} WHERE repair_id = ?`;
    values.push(id);

    // Execute the query
    const [result] = await db.query(sql, values);
    return result;
  },

  deleteMaterialByRepairId: async (id) => {
    const [result] = await db.query(
      "DELETE FROM repair_materials WHERE repair_id = ?",
      [id]
    );
    return result.affectedRows > 0;
  },

  createRepairService: async (service) => {
    const [result] = await db.query(
      "INSERT INTO repair_services (repair_id, service_id, fee, status) VALUES (?, ?, ?, ?)",
      [service.repair_id, service.service_id, service.fee, service.status]
    );
    return result;
  },
  updateRepairDetails: async (
    id,
    {
      remarks,
      payment_status,
      status,
      date_updated = new Date(),
      services,
      materials,
    }
  ) => {
    const conn = await db.getConnection();
    try {
      await conn.beginTransaction();

      // Optional updates for services
      if (services) {
        await conn.query("DELETE FROM repair_services WHERE repair_id = ?", [
          id,
        ]);
        for (const s of services) {
          // Select fee from the service_list table
          const [serviceRows] = await conn.query(
            "SELECT cost FROM service_list WHERE id = ?",
            [s.service_id]
          );
          if (serviceRows.length === 0) {
            throw new Error(`Service not found: ${s.service_id}`);
          }
          await conn.query(
            "INSERT INTO repair_services (repair_id, service_id, fee) VALUES (?, ?, ?)",
            [id, s.service_id, serviceRows[0].cost]
          );
        }
      }

      // Optional updates for materials
      if (materials) {
        await conn.query("DELETE FROM repair_materials WHERE repair_id = ?", [
          id,
        ]);
        for (const m of materials) {
          //Check if material quantity is sufficient
          const [materialRows] = await conn.query(
            "SELECT quantity FROM material_variants WHERE material_id = ?",
            [m.material_id]
          );

          if (materialRows.length === 0) {
            throw new Error(`Material not found: ${m.material_id}`);
          }

          const availableQuantity = materialRows[0].quantity;
          const usedQuantity = m.used_quantity || 1;

          if (usedQuantity > availableQuantity) {
            throw new Error(
              `The requested material quantity Isn't available❌`
            );
          }

          await conn.query(
            "INSERT INTO repair_materials (repair_id, material_id, variant_id, used_quantity) VALUES (?, ?, ?, ?)",
            [id, m.material_id, m.variant_id, m.used_quantity || 1]
          );
          await conn.query(
            "UPDATE material_variants SET quantity = quantity - ? WHERE material_id = ?",
            [m.used_quantity || 1, m.material_id]
          );
        }
      }

      let totalAmount = 0;

      // Recalculate total if services or materials were updated
      if (services || materials) {
        const [serviceSumRows] = await conn.query(
          "SELECT SUM(fee) AS total_services FROM repair_services WHERE repair_id = ?",
          [id]
        );
        const totalServices = parseFloat(serviceSumRows[0].total_services) || 0;

        const [materialSumRows] = await conn.query(
          `SELECT SUM(rm.used_quantity * mv.cost) AS total_materials
           FROM repair_materials rm
           JOIN material_variants mv ON rm.material_id = mv.material_id
           WHERE rm.repair_id = ?`,
          [id]
        );
        const totalMaterials =
          parseFloat(materialSumRows[0].total_materials) || 0;

        totalAmount = totalServices + totalMaterials;
      }

      // Convert status string to numeric if necessary
      const statusMap = {
        Pending: 0,
        Approved: 1,
        "In-Progress": 2,
        Checking: 3,
        Done: 4,
        Cancelled: 5,
      };

      // Normalize input to match expected keys
      let statusValue = status;

      // If string, standardize it (first-letter uppercased, dash-preserved)
      if (typeof status === "string") {
        const normalized = status
          .trim()
          .toLowerCase()
          .replace(/\b\w/g, (char) => char.toUpperCase()); // capitalizes words

        // Convert back to valid key with dashes
        const mappedStatus = normalized.replace("In Progress", "In-Progress"); // special case

        statusValue = statusMap[mappedStatus];

        if (statusValue === undefined) {
          throw new Error(`❌ Invalid status value: "${status}"`);
        }
      }
      const paymentStatusValue = payment_status === "Paid" ? 1 : 0;

      // Build dynamic update query
      const updateFields = [];
      const updateValues = [];

      if (remarks !== undefined) {
        updateFields.push("remarks = ?");
        updateValues.push(remarks);
      }

      if (date_updated !== undefined) {
        updateFields.push("date_updated = ?");
        updateValues.push(date_updated);
      }

      if (payment_status !== undefined) {
        updateFields.push("payment_status = ?");
        updateValues.push(paymentStatusValue);
      }

      if (status !== undefined) {
        updateFields.push("status = ?");
        updateValues.push(statusValue);
      }

      if (services || materials) {
        updateFields.push("total_amount = ?");
        updateValues.push(totalAmount);
      }

      if (updateFields.length > 0) {
        updateValues.push(id);
        const updateQuery = `UPDATE repair_list SET ${updateFields.join(
          ", "
        )} WHERE id = ?`;
        await conn.query(updateQuery, updateValues);
      }

      if (statusValue === 4) {
        // Get the customer's user_id
        const [rows] = await conn.query(
          "SELECT user_id FROM repair_list WHERE id = ?",
          [id]
        );
        const userId = rows[0]?.user_id;

        if (userId) {
          await conn.query(
            "INSERT INTO notifications (user_id, message, created_at) VALUES (?, ?, NOW())",
            [
              userId,
              `✅ Your Repair #${id} has been completed. And ready for payment.`,
            ]
          );
        }
      }

      await conn.commit();
    } catch (err) {
      await conn.rollback();
      throw err;
    } finally {
      conn.release();
    }
  },

  // Delete a specific service from a repair
  deleteRepairService: async (repairId, serviceId) => {
    const [result] = await db.query(
      `DELETE FROM repair_services WHERE repair_id = ? AND service_id = ?`,
      [repairId, serviceId]
    );
    return result;
  },

  // Delete a specific material from a repair
  deleteRepairMaterial: async (repairId, materialId) => {
    const [result] = await db.query(
      `DELETE FROM repair_materials WHERE repair_id = ? AND material_id = ?`,
      [repairId, materialId]
    );
    return result;
  },

  getRepairByUserId: async (userId) => {
    const [rows] = await db.query(
      `SELECT r.*, CONCAT(u.firstname, ' ', u.middlename, ' ', u.lastname) AS client
       FROM repair_list r 
       INNER JOIN users u ON r.user_id = u.id 
       WHERE r.user_id = ? 
       ORDER BY r.date_created DESC`,
      [userId]
    );
    return rows;
  },
};
