const { sendOTPEmail } = require("../utils/mailer");
const OTPModel = require("../models/otpModel");

exports.sendOTP = async (req, res) => {
  const { email } = req.body;

  if (!email)
    return res
      .status(400)
      .json({ success: false, message: "Email is required." });

  try {
    const code = Math.floor(100000 + Math.random() * 900000); // 6-digit
    await OTPModel.saveOTP(email, code);
    await sendOTPEmail(email, code);

    return res.json({ success: true, message: "OTP sent to email." });
  } catch (err) {
    console.error("OTP error:", err);
    return res
      .status(500)
      .json({ success: false, message: "Failed to send OTP." });
  }
};

exports.verifyOTP = async (req, res) => {
  const { email, code } = req.body;

  try {
    const valid = await OTPModel.verifyOTP(email, code);

    if (!valid)
      return res
        .status(400)
        .json({ success: false, message: "Invalid or expired OTP." });

    await OTPModel.invalidateOTP(email);

    console.log("Verifying OTP:", email, code);

    return res.json({ success: true, message: "OTP verified." });
  } catch (err) {
    console.error(err);
    return res
      .status(500)
      .json({ success: false, message: "Error verifying OTP." });
  }
};

exports.resetPassword = async (req, res) => {
  const { email, newPassword } = req.body;

  if (!email || !newPassword)
    return res.status(400).json({
      success: false,
      message: "Email and new password are required.",
    });
  try {
    await OTPModel.resetPassword(email, newPassword);
    return res.json({ success: true, message: "Password reset successfully." });
  } catch (err) {
    console.error("Reset password error:", err);
    return res
      .status(500)
      .json({
        success: false,
        message: "Reset password error: " + err.message,
      });
  }
};
