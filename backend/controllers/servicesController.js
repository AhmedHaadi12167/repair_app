const Service = require("../models/servicesModel");

exports.getAllServices = async (req, res) => {
  try {
    const services = await Service.getAllServices();
    res.json(services);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};
exports.getServiceById = async (req, res) => {
  const { id } = req.params;
  try {
    const service = await Service.getServiceById(id);
    if (!service) {
      return res.status(404).json({ error: "Service not found" });
    }
    res.json(service);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.createService = async (req, res) => {
  try {
    const newService = {
      service: req.body.service,
      description: req.body.description,
      cost: req.body.cost || 0,
      deleteFlag: 0,
      dateCreated: new Date(),
      dateUpdated: null,
    };

    const serviceId = await Service.createService(newService);
    const createdService = await Service.getServiceById(serviceId); // Fetch full object

    res.status(201).json(createdService); // Return full object
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.updateService = async (req, res) => {
  const { id } = req.params;
  const updatedData = req.body;
  try {
    const existingService = await Service.getServiceById(id);
    if (!existingService) {
      return res.status(404).json({ error: "Service not found" });
    }
    await Service.updateService(id, updatedData);
    res.status(200).json({ message: "Service updated successfully" });
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ error: "Server error" });
  }
};

exports.deleteService = async (req, res) => {
  const { id } = req.params;
  try {
    const result = await Service.deleteService(id);
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: "Service not found" });
    }
    res.status(200).json({ message: "Service deleted successfully" });
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.getServiceById = async (req, res) => {
  const { id } = req.params;
  try {
    const service = await Service.getServiceById(id);
    if (!service) {
      return res.status(404).json({ error: "Service not found" });
    }
    res.json(service);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};
