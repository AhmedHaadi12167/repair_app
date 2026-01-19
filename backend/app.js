const express = require("express");
const https = require("https");
const cors = require("cors");
const bodyParser = require("body-parser");

//Importing Routes
const repairRouter = require("./routes/repairsRouter");
const clientRouter = require("./routes/clientsRouter");
const serviceRouter = require("./routes/servicesRouter");
const statsRouter = require("./routes/statsRouter");
const materialRouter = require("./routes/materialsRouter");
const userRouter = require("./routes/usersRouter");
const paymentRouter = require("./routes/paymentsRouter");
const notificationRouter = require("./routes/notificationsRouter");
const requestRouter = require("./routes/repairRequestRouter");
const analyticsRouter = require("./routes/analyticsRouter");
const otpRouter = require("./routes/otpRouter");

const app = express();
app.use(cors());
app.use(bodyParser.json());

app.use("/api/repairs", repairRouter);
app.use("/api/clients", clientRouter);
app.use("/api/services", serviceRouter);
app.use("/api/stats", statsRouter);
app.use("/api/materials", materialRouter);
app.use("/api/users", userRouter);
app.use("/api/payments", paymentRouter);
app.use("/api/notifications", notificationRouter);
app.use("/api/request", requestRouter);
app.use("/api/analytics", analyticsRouter);
app.use("/api/otp", otpRouter);

app.use(bodyParser.urlencoded({ extended: true }));

app.get("/api/ping", (req, res) => {
  res.send("pong");
});

const PORT = 3000;
app.listen(PORT, "0.0.0.0", () => {
  console.log(`✅ Server running on http://0.0.0.0:${PORT}`);
});
