class ApiResponse {
  static success(res, message, data = null) {
    res.status(200).json({
      status: 'success',
      message,
      data
    });
  }

  static created(res, message, data = null) {
    res.status(201).json({
      status: 'success',
      message,
      data
    });
  }

  static badRequest(res, message, errors = null) {
    res.status(400).json({
      status: 'error',
      message,
      errors
    });
  }

  static notFound(res, message) {
    res.status(404).json({
      status: 'error',
      message
    });
  }

  static serverError(res, message) {
    res.status(500).json({
      status: 'error',
      message
    });
  }
}

module.exports = ApiResponse;