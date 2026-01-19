const express = require("express");
const router = express.Router();
const repairController = require("../controllers/repairsController");

router.get("/", repairController.getAllRepairs);
router.post("/", repairController.createRepair);
router.get("/status/:status", repairController.getRepairsByStatus);
router.get("/some", repairController.getSomeRepairs);
router.get("/details/:id", repairController.getRepairsDetailsById);
router.put("/details/:id", repairController.updateRepairDetails);
router.get("/services/:id", repairController.getRepairServicesById);
router.put("/services/:id", repairController.updateServiceById);
router.delete("/services/:id", repairController.deleteServiceById);
router.get("/materials/:id", repairController.getRepairMaterialById);
router.put("/:id", repairController.updateRepair);
router.delete("/:id", repairController.deleteRepair);
router.put("/materials/:id", repairController.updateMaterialById);
router.delete("/materials/:id", repairController.deleteRepairMaterialById);
router.post("/services", repairController.createRepairService);
router.delete(
  "/:repairId/services/:serviceId",
  repairController.deleteRepairService
);
router.delete(
  "/:repairId/materials/:materialId",
  repairController.deleteRepairMaterial
);
router.get("/user/:userId", repairController.getRepairsByUserId);
module.exports = router;
