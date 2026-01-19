const db = require("../config/db");

module.exports = {
  getAllMaterials: async () => {
    const [rows] = await db.query(
      `SELECT 
      m.*, 
    COALESCE(SUM(mv.quantity),0) AS quantity, 
    COALESCE(ROUND(AVG(mv.cost),2),0) AS cost 
    FROM materials m
    LEFT JOIN material_variants mv ON m.id = mv.material_id
    WHERE m.is_deleted = 0
    GROUP BY m.id`
    );

    if (rows.length === 0) {
      return [];
    }
    return rows;
  },
  getMaterialById: async (id) => {
    const [rows] = await db.query(
      `SELECT m.*, mv.quantity, mv.cost FROM materials m LEFT JOIN
        material_variants mv ON m.id = mv.material_id
        WHERE m.id =? AND m.is_deleted =0`,
      [id]
    );
    return rows[0];
  },

  createMaterial: async (newMaterial) => {
    const { material } = newMaterial;
    const [result] = await db.query(
      "INSERT INTO materials (material) VALUES (?)",
      [material]
    );
    return { id: result.insertId, ...newMaterial };
  },

  updateMaterial: async (id, updatedMaterial) => {
    const fields = [];
    const values = [];

    if (updatedMaterial.material) {
      fields.push("material = ?");
      values.push(updatedMaterial.material);
    }
    if (updatedMaterial.quantity) {
      fields.push("quantity = ?");
      values.push(updatedMaterial.quantity);
    }
    if (updatedMaterial.cost) {
      fields.push("cost = ?");
      values.push(updatedMaterial.cost);
    }
    values.push(id);
    const material = fields.join(", ");
    await db.query(`UPDATE materials SET ${material} WHERE id = ?`, values);
    return { id, ...updatedMaterial };
  },

  deleteMaterial: async (id) => {
    //delete repair_materials for this material
    const [result] = await db.query(
      "update materials set is_deleted = 1 WHERE id = ?",
      [id]
    );
    if (result.affectedRows === 0) {
      return false; // No rows deleted, material not found
    }

    if (!id) {
      throw new Error("Material not found");
    }
    return true; // Material successfully deleted
  },

  getAllMaterialVariants: async () => {
    const [rows] = await db.query("SELECT * FROM material_variants");
    return rows;
  },

  getMaterialVariantById: async (id) => {
    const [rows] = await db.query(
      "SELECT * FROM material_variants WHERE material_id = ?",
      [id]
    );
    return rows;
  },

  getMaterialVariantByVariantId: async (variantId) => {
    const [rows] = await db.query(
      "SELECT * FROM material_variants WHERE id = ?",
      [variantId]
    );
    return rows[0];
  },

  createMaterialVariant: async (newVariant) => {
    const {
      material_id,
      variant_name,
      variant_type = null,
      spec = null,
      quantity,
      cost,
    } = newVariant;

    const [result] = await db.query(
      `INSERT INTO material_variants 
        (material_id, variant_name, variant_type, spec, quantity, cost)
      VALUES (?, ?, ?, ?, ?, ?)`,
      [material_id, variant_name, variant_type, spec, quantity, cost]
    );

    return { id: result.insertId, ...newVariant };
  },

  updateMaterialVariant: async (id, updatedVariant) => {
    const fields = [];
    const values = [];

    if (updatedVariant.material_id) {
      fields.push("material_id = ?");
      values.push(updatedVariant.material_id);
    }
    if (updatedVariant.variant_name) {
      fields.push("variant_name = ?");
      values.push(updatedVariant.variant_name);
    }
    if (updatedVariant.variant_type) {
      fields.push("variant_type = ?");
      values.push(updatedVariant.variant_type);
    }
    if (updatedVariant.spec) {
      fields.push("spec = ?");
      values.push(updatedVariant.spec);
    }
    if (updatedVariant.quantity !== undefined) {
      fields.push("quantity = ?");
      values.push(updatedVariant.quantity);
    }
    if (updatedVariant.cost !== undefined) {
      fields.push("cost = ?");
      values.push(updatedVariant.cost);
    }

    if (fields.length === 0) {
      throw new Error("No fields to update");
    }

    values.push(id);
    const sql = `UPDATE material_variants SET ${fields.join(
      ", "
    )} WHERE id = ?`;
    await db.query(sql, values);

    return { id, ...updatedVariant };
  },

  deleteMaterialVariant: async (id) => {
    const [result] = await db.query(
      "DELETE FROM material_variants WHERE id = ?",
      [id]
    );

    //Delete all repair_materials for this variant
    await db.query("DELETE FROM repair_materials WHERE variant_id = ?", [id]);

    return result;
  },
};
