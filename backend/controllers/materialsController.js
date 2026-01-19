const Material = require("../models/materialsModel");

exports.getAllMaterials = async (req, res) => {
  try {
    const materials = await Material.getAllMaterials();
    res.json(materials);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.getMaterialById = async (req, res) => {
  const { id } = req.params;
  try {
    const material = await Material.getMaterialById(id);
    if (!material) {
      return res.status(404).json({ error: "Material not found" });
    }
    res.json(material);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.createMaterial = async (req, res) => {
  const newMaterial = req.body;
  try {
    const createdMaterial = await Material.createMaterial(newMaterial);
    res.status(201).json(createdMaterial);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.updateMaterial = async (req, res) => {
  const { id } = req.params;
  const updatedMaterial = req.body;
  try {
    const material = await Material.updateMaterial(id, updatedMaterial);
    if (!material) {
      return res.status(404).json({ error: "Material not found" });
    }
    res.json(material);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.deleteMaterial = async (req, res) => {
  const { id } = req.params;
  try {
    const result = await Material.deleteMaterial(id);
    if (!result) {
      res.status(400).json({ success: false, message: "No material found" });
    }

    res.json(result);
    // res.json({ success: true, message: "Material deleted successfully" });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
};

exports.getAllMaterialVariants = async (req, res) => {
  try {
    const variants = await Material.getAllMaterialVariants();

    if (!variants || variants.length === 0) {
      return res.status(200).json({
        success: false,
        message: "No material variants found",
        data: [],
      });
    }
    res.json({ success: true, data: variants });
  } catch (err) {
    console.error(err.message);
    res.status(200).json({
      success: false,
      message: "Error fetching material variants",
      data: [],
    });
  }
};

exports.getMaterialVariantById = async (req, res) => {
  const { id } = req.params;
  try {
    const variant = await Material.getMaterialVariantById(id);
    if (!variant) {
      return res
        .status(200)
        .json({ success: false, error: "Material variant not found" });
    }

    //Check if the id exists in the variant
    if (variant.length === 0) {
      return res
        .status(200)
        .json({ success: false, error: "Material variant not found" });
    }
    res.json({ success: true, data: variant });
  } catch (err) {
    console.error(err);
    res.status(200).json({
      success: false,
      message: `Fetching error:${err.message}`,
      data: [],
    });
  }
};

exports.getMaterialVariantByVariantId = async (req, res) => {
  const { variantId } = req.params;
  try {
    const variant = await Material.getMaterialVariantByVariantId(variantId);
    if (!variant) {
      return res
        .status(200)
        .json({ success: false, error: "Material variant not found" });
    }
    res.json({ success: true, data: variant });
  } catch (err) {
    console.error(err);
    res.status(200).json({
      success: false,
      message: `Fetching error:${err.message}`,
      data: [],
    });
  }
};

exports.createMaterialVariant = async (req, res) => {
  const newVariant = req.body;
  try {
    const createdVariant = await Material.createMaterialVariant(newVariant);
    res.status(201).json(createdVariant);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.updateMaterialVariant = async (req, res) => {
  const { id } = req.params;
  const updatedVariant = req.body;
  try {
    const variant = await Material.updateMaterialVariant(id, updatedVariant);
    if (!variant) {
      return res.status(404).json({ error: "Material variant not found" });
    }
    res.json(variant);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
};

exports.deleteMaterialVariant = async (req, res) => {
  const { id } = req.params;
  try {
    const result = await Material.deleteMaterialVariant(id);
    if (!result) {
      return res
        .status(400)
        .json({ success: false, message: "Material variant not found" });
    }
    res.json({
      success: true,
      message: "Material variant deleted successfully",
    });
  } catch (err) {
    console.error(err);
    res.status(400).json({ success: false, message: err.message });
  }
};
