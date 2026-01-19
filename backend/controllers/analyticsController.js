const AnalyticsModel = require("../models/analyticsModel");

exports.getAnalyticsSummary = async (req, res) => {
  try {
    const summary = await AnalyticsModel.getSummary();

    res.status(200).json({
      success: true,
      data: summary,
    });
  } catch (error) {
    console.error("❌ Error in getAnalyticsSummary:", error);
    res.status(500).json({
      success: false,
      message: "Failed to load analytics summary",
    });
  }
};
