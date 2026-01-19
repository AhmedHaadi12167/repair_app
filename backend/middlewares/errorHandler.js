function errorHandler(err, req, res, next) {
  console.error(err.stack);

  if (err.name === "ValidationError") {
    return res.status(400).json({
      status: "error",
      message: "Validation error",
      errors: err.errors,
    });
  }

  res.status(500).json({
    status: "error",
    message: "Internal server error",
  });
}

module.exports = errorHandler;
