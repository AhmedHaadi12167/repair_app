class AnalyticsSummary {
  final int overdueRepairs;
  final int repairsThisWeek;
  final int unreadNotifications;
  final int actionRequired;
  final List<RecentActivity> recentActivities;

  AnalyticsSummary({
    required this.overdueRepairs,
    required this.repairsThisWeek,
    required this.unreadNotifications,
    required this.actionRequired,
    required this.recentActivities,
  });

  factory AnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummary(
      overdueRepairs: json['overdueRepairs'],
      repairsThisWeek: json['repairsThisWeek'],
      unreadNotifications: json['unreadNotifications'],
      actionRequired: json['actionRequired'],
      recentActivities: (json['recentActivities'] as List)
          .map((e) => RecentActivity.fromJson(e))
          .toList(),
    );
  }
}

class RecentActivity {
  final String title;
  final DateTime timestamp;
  final int type; // optional if you want to color/type activity

  RecentActivity({
    required this.title,
    required this.timestamp,
    required this.type,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      title: json['title'],
      timestamp: DateTime.parse(json['timestamp']).toLocal(),
      type: json['type'],
    );
  }
}
