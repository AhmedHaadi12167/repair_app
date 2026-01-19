const mysql = require("mysql2/promise");

const db = mysql.createPool({
  host: "localhost", //192.168.11.155
  user: "appuser",
  password: "haadi34@",
  database: "rsms_db",
});

module.exports = db;
