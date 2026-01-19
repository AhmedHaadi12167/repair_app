const nodemailer = require("nodemailer");

const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "ahmedhaadi645@gmail.com", // your Gmail
    pass: "gwmrpcxlsbmtmnrf", // app password, not your regular Gmail password
  },
});

const sendOTPEmail = async (to, otpCode) => {
  const mailOptions = {
    from: '"Repair System" <ahmedhaadi645@gmail.com>',
    to,
    subject: "Password Reset OTP",
    html: `<h3>🔐 Your OTP Code: ${otpCode}</h3><p>This code will expire in 5 minutes.</p>`,
  };

  return transporter.sendMail(mailOptions);
};

module.exports = { sendOTPEmail };
