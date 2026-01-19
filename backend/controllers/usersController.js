const Users = require("../models/usersModel");
const bcrypts = require("bcryptjs");

exports.getAllUsers = async (req, res) => {
  try {
    const users = await Users.getAllUsers();
    res.status(200).json(users);
  } catch (error) {
    res.status(500).json({ message: "Error fetching users: " + error.message });
  }
};

exports.createUser = async (req, res) => {
  try {
    const userData = req.body;
    const newUser = await Users.createUser(userData);
    res.status(201).json(newUser);
  } catch (error) {
    res.status(500).json({ message: "Error creating user: " + error.message });
  }
};

exports.getUserById = async (req, res) => {
  const userId = req.params.id;
  try {
    const user = await Users.getUserById(userId);
    res.status(200).json(user);
  } catch (error) {
    res.status(404).json({ message: "User not found: " + error.message });
  }
};

exports.updateUser = async (req, res) => {
  const userId = req.params.id;
  const userData = req.body;
  try {
    const updatedUser = await Users.updateUser(userId, userData);
    res.status(200).json(updatedUser);
  } catch (error) {
    res.status(500).json({ message: "Error updating user: " + error.message });
  }
};

exports.deleteUser = async (req, res) => {
  const userId = req.params.id;
  try {
    await Users.deleteUser(userId);
    res.status(204).send();
    res.status(200).json({ message: "User deleted successfully" });
  } catch (error) {
    res.status(500).json({ message: "Error deleting user: " + error.message });
  }
};

exports.loginUser = async (req, res) => {
  const { username, password } = req.body;

  try {
    const user = await Users.loginUser(username, password);

    const { password: _, ...userWithoutPassword } = user;

    res.status(200).json(userWithoutPassword);
  } catch (err) {
    res.status(401).json({ message: err.message });
  }
};
