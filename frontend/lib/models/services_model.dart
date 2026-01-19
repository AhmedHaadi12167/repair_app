class ServicesModel {
  final int id;
  final String service;
  final String? description;
  final double cost;
  final int? deleteFlag;
  final DateTime? dateCreated;
  final DateTime? dateUpdated;

  ServicesModel({
    required this.id,
    required this.service,
    this.description,
    required this.cost,
    this.deleteFlag,
    this.dateCreated,
    this.dateUpdated,
  });

  factory ServicesModel.fromJson(Map<String, dynamic> json) {
    return ServicesModel(
      id: json['id'],
      service: json['service'],
      description: json['description'],
      cost: double.tryParse(json['cost'].toString()) ?? 0.0,
      deleteFlag: json['delete_flag'] ?? 0,
      dateCreated: json['date_created'] != null
          ? DateTime.parse(json['date_created'])
          : null,
      dateUpdated: json['date_updated'] != null
          ? DateTime.parse(json['date_updated'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // Replace these with your actual fields
      'id': id,
      'service': service,
      'description': description,
      'cost': cost,
      'delete_flag': deleteFlag,
      'date_updated':
          dateUpdated?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}
