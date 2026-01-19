const notificationsController = require("../controllers/notificationsController");
const express = require("express");
const router = express.Router();

router.post("/", notificationsController.createNotification);
router.get("/:userId", notificationsController.getUserNotifications);
router.get("/", notificationsController.getAllNotifications);
router.put("/mark-read/:userId", notificationsController.markAsRead);
router.get("/unread-count/:user_id", notificationsController.getUnreadCount);
router.put("/mark-all-read/:user_id", notificationsController.markAllAsRead);

module.exports = router;
