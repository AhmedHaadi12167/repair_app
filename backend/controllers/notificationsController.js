const Notifications = require("../models/notificationsModel");

exports.getAllNotifications = async (req, res) => {
  try {
    const notifications = await Notifications.getAllNotifications();
    res.status(200).json({ success: true, data: notifications });
  } catch (error) {
    console.error("Error fetching notifications:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
};
exports.createNotification = async (req, res) => {
  const { user_id, message } = req.body;

  try {
    const result = await Notifications.createNotification({
      user_id,
      message,
    });
    res.status(201).json({ success: true, data: result });
  } catch (error) {
    console.error("Error creating notification:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
};

exports.getUserNotifications = async (req, res) => {
  const userId = req.params.userId;

  try {
    const notifications = await Notifications.getUserNotifications(userId);
    res.status(200).json({ success: true, data: notifications });
  } catch (error) {
    console.error("Error fetching user notifications:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
};

exports.markAsRead = async (req, res) => {
  const userId = req.params.userId;
  try {
    const result = await Notifications.markAsRead(userId);

    res.status(200).json({ success: true, data: result });
  } catch (error) {
    console.error("Error marking notification as read:", error.message);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
};

exports.getUnreadCount = async (req, res) => {
  const userId = req.params.user_id || null;

  if (!userId) {
    return res.status(400).json({
      success: false,
      message: "User ID is required",
    });
  }

  try {
    const count = await Notifications.getUnreadNotificationCount(userId);
    return res.status(200).json({
      success: true,
      unreadCount: count,
    });
  } catch (error) {
    console.error("❌ Error fetching unread count:", error);
    return res.status(500).json({
      success: false,
      message: "Failed to fetch unread count",
    });
  }
};

exports.markAllAsRead = async (req, res) => {
  const userId = req.params.user_id || null;

  try {
    await Notifications.markAllAsRead(userId);
    res.status(200).json({
      success: true,
      message: "All notifications marked as read",
    });
  } catch (error) {
    console.error("❌ Error marking notifications as read:", error);
    res.status(500).json({
      success: false,
      message: "Failed to mark notifications as read",
    });
  }
};
