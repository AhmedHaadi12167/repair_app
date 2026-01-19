const express = require("express");
const router = express.Router();
const materialsController = require("../controllers/materialsController");

//Material variants Routes
router.get("/variants", materialsController.getAllMaterialVariants);
router.get(
  "/variants/:variantId",
  materialsController.getMaterialVariantByVariantId
);
router.get("/:id/variants/", materialsController.getMaterialVariantById);
router.post("/variants", materialsController.createMaterialVariant);
router.put("/variants/:variantId", materialsController.updateMaterialVariant);
router.delete(
  "/variants/:variantId",
  materialsController.deleteMaterialVariant
);
//Material Routes
router.get("/", materialsController.getAllMaterials);
router.get("/:id", materialsController.getMaterialById);
router.post("/", materialsController.createMaterial);
router.put("/:id", materialsController.updateMaterial);
router.delete("/:id", materialsController.deleteMaterial);

module.exports = router;
