const paymentsController = require("../controllers/paymentsController");
const Router = require("express").Router();

Router.post("/", paymentsController.createPayment);

module.exports = Router;
