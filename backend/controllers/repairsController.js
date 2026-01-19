const Repair = require("../models/repairsModel");

exports.getAllRepairs = async (req, res) => {
  try {
    const repairs = await Repair.getAllRepairs();
    res.json(repairs);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.getRepairsByStatus = async (req, res) => {
  try {
    const status = req.params.status;
    const repairs = await Repair.getRepairsByStatus(status);
    res.json(repairs);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.getSomeRepairs = async (req, res) => {
  try {
    const repairs = await Repair.getSomeRepairs();
    res.json(repairs);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.generateCode = async () => {
  const prefix =
    "RSMS-" + new Date().toISOString().slice(0, 7).replace("-", "");
  let codeNum = 1;

  while (true) {
    const padded = codeNum.toString().padStart(4, "0");
    const code = prefix + padded;
    const existing = await Repair.findRepairByCode(code);

    if (existing.length === 0) return code;
    codeNum++;
  }
};

exports.createRepair = async (req, res) => {
  try {
    // Generate a unique code for the repair
    const code = await exports.generateCode();
    const repair = req.body;
    repair.code = code;
    const result = await Repair.createRepair(repair);

    console.log("Generated code:", code);

    if (!result || result.affectedRows === 0) {
      return res.status(400).json({ error: "Failed to create repair" });
    }
    res.status(201).json({ id: result.insertId });
    res.status(201).json({
      message: "Repair created successfully",
      id: result.insertId,
      code: code, // Return the generated code
    });
  } catch (err) {
    console.error("Error creating repair:", err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.getRepairsDetailsById = async (req, res) => {
  try {
    const id = req.params.id;

    // Get flat joined data from the model
    const rawRepairs = await Repair.getRepairsDetailsByRepairId(id);

    // Group materials under a single repair object
    if (!rawRepairs.length) {
      return res.status(404).json({ message: "Repair not found" });
    }

    res.json(rawRepairs);
  } catch (err) {
    console.error("Error fetching repair details:", err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.getRepairServicesById = async (req, res) => {
  try {
    const id = req.params.id;
    const repairs = await Repair.getRepairServicesById(id);
    res.json(repairs);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.getRepairMaterialById = async (req, res) => {
  try {
    const id = req.params.id;
    const repairs = await Repair.getRepairMaterialById(id);
    res.json(repairs);
  } catch (err) {
    console.error("Error fetching repair materials:", err.message);
    res.status(500).json({ error: "Server error" });
  }
};

exports.updateRepair = async (req, res) => {
  try {
    const id = req.params.id;
    const repair = req.body;
    const result = await Repair.updateRepair(id, repair);
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: "Repair not found" });
    }
    res.json({ message: "Repair updated successfully" });
  } catch (err) {
    console.error("update error", err.message);
    res.status(500).json({ error: "Server error" });
  }
};

exports.deleteRepair = async (req, res) => {
  try {
    const id = parseInt(req.params.id, 10);

    if (isNaN(id)) {
      return res.status(400).json({ error: "Invalid repair ID" });
    }

    const result = await Repair.deleteRepair(id);

    if (!result || result.affectedRows === 0) {
      return res.status(404).json({ error: "Repair not found" });
    }

    res.json({ message: "Repair deleted successfully" });
  } catch (err) {
    console.error("delete error", err.message);
    res.status(500).json({ error: "Server error" });
  }
};

exports.updateServiceById = async (req, res) => {
  const { id } = req.params;
  const serviceData = req.body;
  try {
    const updated = await Repair.updateRepairServiceById(id, serviceData);
    if (!updated) {
      return res
        .status(404)
        .json({ error: "Service not found or not updated" });
    }
    res.json({ message: "Service updated successfully" });
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.deleteServiceById = async (req, res) => {
  const { id } = req.params;
  try {
    const deleted = await Repair.deleteServiceByRepairId(id);
    if (!deleted) {
      return res.status(404).json({ error: "Service not found" });
    }
    res.json({ message: "Service deleted successfully" });
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.updateMaterialById = async (req, res) => {
  const { id } = req.params;
  const materialData = req.body;
  try {
    const updated = await Repair.updateRepairMaterialById(id, materialData);
    if (!updated) {
      return res
        .status(404)
        .json({ error: "Material not found or not updated" });
    }
    res.json({ message: "Material updated successfully" });
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.deleteRepairMaterialById = async (req, res) => {
  const { id } = req.params;
  try {
    const deleted = await Repair.deleteMaterialByRepairId(id);
    if (!deleted) {
      return res.status(404).json({ error: "Material not found" });
    }
    res.json({ message: "Material deleted successfully" });
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.createRepairService = async (req, res) => {
  try {
    const service = req.body;
    const result = await Repair.createRepairService(service);
    const repair_id = req.body.repair_id;
    //Ensure if the repair_id exists in the repairs table
    const repairExists = await Repair.getRepairsDetailsByRepairId(repair_id);
    // If the repair_id exists, proceed to create the service
    if (!repairExists || repairExists.length === 0) {
      return res.status(404).json({ error: "Repair_id not found" });
    }

    // If the repair_id exists, create the service
    if (!result || result.affectedRows === 0) {
      return res.status(400).json({ error: "Failed to create service" });
    }
    res.status(201).json({
      message: "Repair service created successfully",
      id: result.insertId,
    });
  } catch (err) {
    console.error("Error creating repair service:", err.message);
    res.status(500).json({ error: "Server error" });
  }
};

exports.updateRepairDetails = async (req, res) => {
  const { id } = req.params;
  const { remarks, payment_status, status, services, materials } = req.body;

  try {
    await Repair.updateRepairDetails(id, {
      remarks,
      payment_status,
      status,
      date_updated: new Date(),
      services,
      materials,
    });
    res.json({
      success: true,
      message: "Repair updated successfully",
    });
  } catch (err) {
    console.error(err);
    res.status(200).json({ success: false, message: err.message });
  }
};

exports.deleteRepairService = async (req, res) => {
  const repairId = parseInt(req.params.repairId, 10);
  const serviceId = parseInt(req.params.serviceId, 10);

  if (isNaN(repairId) || isNaN(serviceId)) {
    return res.status(400).json({ error: "Invalid ID(s): must be integers" });
  }

  try {
    const result = await Repair.deleteRepairService(repairId, serviceId);

    if (!result) {
      return res
        .status(404)
        .json({ error: "Service not found or not associated with repair" });
    }

    res.json({ message: "Repair service deleted successfully" });
  } catch (err) {
    console.error("Error deleting repair service:", err);
    res
      .status(500)
      .json({ error: "Failed to delete repair service", details: err.message });
  }
};

exports.deleteRepairMaterial = async (req, res) => {
  const { repairId, materialId } = req.params;

  try {
    await Repair.deleteRepairMaterial(repairId, materialId);
    res.json({ message: "Repair material deleted successfully" });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to delete repair material" });
  }
};

exports.getRepairsByUserId = async (req, res) => {
  const userId = req.params.userId;

  try {
    const repairs = await Repair.getRepairByUserId(userId);
    if (!repairs || repairs.length === 0) {
      return res.status(200).json({ success: true, data: [] });
    }
    res.json({ success: true, data: repairs });
  } catch (err) {
    console.error("Error fetching repairs by user ID:", err.message);
    res.status(500).json({ error: "Server error" });
  }
};
