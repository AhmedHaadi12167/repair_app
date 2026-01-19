const express = require("express");
const statsController = require("../controllers/statsController");

const router = express.Router();

// Define the route for fetching stats
router.get("/", statsController.fetchStats);

module.exports = router;
