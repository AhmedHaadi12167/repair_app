// controllers/statsController.js
const statsModel = require("../models/statsModel");

exports.fetchStats = async (req, res) => {
  try {
    const stats = await statsModel.getStats();
    res.json(stats);
  } catch (err) {
    console.error("Error fetching stats:", err.message);
    res
      .status(500)
      .json({ error: "Failed to fetch data", details: err.message });
  }
};
