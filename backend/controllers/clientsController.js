const Client = require("../models/clientsModel");

exports.getAllClients = async (req, res) => {
  try {
    const allClients = await Client.getAllClients();
    res.json(allClients);
  } catch (error) {
    console.error("Error fetching clients:", error);
    res.status(500).send("Internal Server Error");
  }
};

exports.getClientById = async (req, res) => {
  const clientId = req.params.id;
  try {
    const client = await Client.getClientById(clientId);
    if (client) {
      res.json(client);
    } else {
      res.status(404).json({ error: "Client not found" });
    }
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.updateClient = async (req, res) => {
  const clientId = req.params.id;
  const updatedData = req.body;

  try {
    const result = await Client.updateClient(clientId, updatedData);
    if (result.affectedRows > 0) {
      res.json({ message: "Client updated successfully" });
    } else {
      res.status(404).json({ error: "Client not found" });
    }
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.deleteClient = async (req, res) => {
  const clientId = req.params.id;

  try {
    const result = await Client.deleteClientById(clientId);
    if (result.affectedRows > 0) {
      res.json({ message: "Client deleted successfully" });
    } else {
      res.status(404).json({ error: "Client not found" });
    }
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.createClient = async (req, res) => {
  const newClientData = req.body;

  try {
    const result = await Client.createClient(newClientData);
    res.status(201).json({
      message: "Client created successfully",
      clientId: result.insertId,
    });
  } catch (err) {
    console.error("Error creating client:", err);
    res.status(500).json({ error: "Server error" });
  }
};
