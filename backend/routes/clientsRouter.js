const express = require("express");
const router = express.Router();
const clientController = require("../controllers/clientsController");

router.get("/", clientController.getAllClients);
router.get("/:id", clientController.getClientById);
router.put("/:id", clientController.updateClient);
router.delete("/:id", clientController.deleteClient);
router.post("/", clientController.createClient);

module.exports = router;
