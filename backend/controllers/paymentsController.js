const PaymentModel = require("../models/paymentsModel");

module.exports = {
  createPayment: async (req, res) => {
    try {
      const { repair_id, amount, note, method, created_at } = req.body;

      if (!repair_id || !amount || !method) {
        return res
          .status(400)
          .json({ error: "repair_id, amount, and method are required." });
      }

      const result = await PaymentModel.createPayment({
        repair_id,
        amount,
        note,
        method,
        created_at,
      });

      res.status(200).json(result);
    } catch (error) {
      console.error("PaymentController Error:", error);
      res.status(500).json({ error: "Failed to process payment." });
    }
  },
};
