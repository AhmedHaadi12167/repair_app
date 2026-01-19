const db = require("../config/db");

exports.getStats = async () => {
  try {
    const query = `
  SELECT
    (SELECT COUNT(*) FROM client_list) AS total_clients,
    (SELECT COUNT(*) FROM repair_list WHERE status = 0) AS pending_repairs,
    (SELECT COUNT(*) FROM repair_list WHERE status = 1) AS approved_repairs,
    (SELECT COUNT(*) FROM repair_list WHERE status = 2) AS in_progress_repairs,
    (SELECT COUNT(*) FROM repair_list WHERE status = 3) AS checking_repairs,
    (SELECT COUNT(*) FROM repair_list WHERE status = 4) AS done_repairs,
    (SELECT COUNT(*) FROM repair_list WHERE status = 5) AS cancelled_repairs,
    (SELECT COUNT(*) FROM service_list) AS total_services
`;

    const [results] = await db.query(query);
    return results[0];
  } catch (err) {
    throw new Error("Database query failed: " + err.message);
  }
};
