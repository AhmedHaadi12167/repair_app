const db = require("../config/db");

module.exports = {
  getSummary: async () => {
    // 1. Overdue Repairs: Pending in repair_requests older than 24 hours
    const [overdue] = await db.query(`
    SELECT COUNT(*) AS count
    FROM repair_list
    WHERE status = 'Pending'
      AND TIMESTAMPDIFF(HOUR, date_created, NOW()) > 24
  `);

    // 2. Repairs This Week: Count from repair_list by created date
    const [thisWeek] = await db.query(`
    SELECT COUNT(*) AS count
    FROM repair_list
    WHERE WEEK(date_created) = WEEK(NOW())
  `);

    // 3. Unread Notifications
    const [unread] = await db.query(`
    SELECT COUNT(*) AS count
    FROM notifications
    WHERE (is_read = 0 AND user_id is NULL)
  `);

    // 4. Action Required: Pending requests older than 12 hours
    const [actionRequired] = await db.query(`
    SELECT COUNT(*) AS count
    FROM repair_requests
    WHERE status = 'Pending'
      AND TIMESTAMPDIFF(HOUR, requested_at, NOW()) > 12
  `);

    const statusMap = {
      0: "Pending",
      1: "In Progress",
      2: "Approved",
      3: "Checking",
      4: "Done",
      5: "Cancelled",
    };

    // 5. Recent Activity: From repair_list (real repairs)
    const [recentRepairs] = await db.query(`
    SELECT id, code, status, date_created
    FROM repair_list
    ORDER BY date_created DESC
    LIMIT 5
  `);

    const activities = recentRepairs.map((row) => ({
      title: `${statusMap[row.status] || Unknown}  ${row.code}`,
      timestamp: row.date_created,
      type: row.status,
    }));

    return {
      overdueRepairs: overdue[0].count,
      repairsThisWeek: thisWeek[0].count,
      unreadNotifications: unread[0].count,
      actionRequired: actionRequired[0].count,
      recentActivities: activities,
    };
  },
};

const capitalize = (str) => {
  return str.charAt(0).toUpperCase() + str.slice(1);
};
