class StatsModel {
  final int totalClients;
  final int pendingRepairs;
  final int approvedRepairs;
  final int inProgressRepairs;
  final int doneRepairs;
  final int checkingRepairs;
  final int cancelledRepairs;
  final int totalServices;

  StatsModel({
    required this.totalClients,
    required this.pendingRepairs,
    required this.approvedRepairs,
    required this.inProgressRepairs,
    required this.doneRepairs,
    required this.checkingRepairs,
    required this.cancelledRepairs,
    required this.totalServices,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) {
    return StatsModel(
      totalClients: json['total_clients'],
      pendingRepairs: json['pending_repairs'],
      approvedRepairs: json['approved_repairs'],
      inProgressRepairs: json['in_progress_repairs'],
      doneRepairs: json['done_repairs'],
      checkingRepairs: json['checking_repairs'],
      cancelledRepairs: json['cancelled_repairs'],
      totalServices: json['total_services'],
    );
  }
}
