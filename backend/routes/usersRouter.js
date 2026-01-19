const userController = require("../controllers/usersController");
const Router = require("express").Router();

Router.get("/", userController.getAllUsers);
Router.post("/", userController.createUser);
Router.get("/:id", userController.getUserById);
Router.put("/:id", userController.updateUser);
Router.delete("/:id", userController.deleteUser);
Router.post("/login", userController.loginUser);

module.exports = Router;
