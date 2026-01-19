const RequestModel = require("../models/repairRequestsModel");
const Notification = require("../models/notificationsModel");

exports.updateRequestStatus = async (req, res) => {
  const requestId = req.params.id;
  const { status } = req.body;

  if (!requestId || !status) {
    return res.status(400).json({
      success: false,
      message: "Both request ID and status are required",
    });
  }

  try {
    await RequestModel.updateRequestStatus(requestId, status);

    let message = "";
    if (status.toLowerCase() === "approved") {
      message = "✅ Repair request approved successfully";
    } else if (
      status.toLowerCase() === "reject" ||
      status.toLowerCase() === "rejected"
    ) {
      message = "❌ Repair request rejected successfully";
    } else {
      message = "✅ Repair request status updated";
    }

    res.status(200).json({
      success: true,
      message: message,
    });
  } catch (error) {
    console.error("❌ Error updating repair request status:", error);
    res.status(500).json({
      success: false,
      message: "Failed to update repair request status",
    });
  }
};

exports.createRepairRequest = async (req, res) => {
  try {
    const repairRequest = req.body;
    const result = await RequestModel.createRepairRequest(repairRequest);

    if (!result || result.affectedRows === 0) {
      return res.status(400).json({ error: "Failed to create repair request" });
    }

    const message = `New repair request created by user ID ${repairRequest.user_id}.`;
    await Notification.createNotification({
      user_id: null, // Notify all admins
      message: message,
    });

    res.status(201).json({
      message: "Repair request created successfully",
      id: result.insertId,
    });
  } catch (err) {
    console.error("Error creating repair request:", err.message);
    res.status(500).json({ error: "Server error" });
  }
};

exports.getAllRequests = async (req, res) => {
  try {
    const result = await RequestModel.getAllRequests();

    if (!result || result.length === 0) {
      return res.status(200).json({ success: true, data: [] });
    }
    res.status(200).json({ success: true, data: result });
  } catch (err) {
    console.error("Error fetching repairs by user ID:", err.message);
    res.status(500).json({ error: "Server error" });
  }
};
