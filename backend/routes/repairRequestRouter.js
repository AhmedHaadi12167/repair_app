const express = require("express");
const router = express.Router();
const requestController = require("../controllers/repairRequestController");

router.post("/", requestController.createRepairRequest);
router.post("/update-status/:id", requestController.updateRequestStatus);
router.get("/", requestController.getAllRequests);

module.exports = router;
