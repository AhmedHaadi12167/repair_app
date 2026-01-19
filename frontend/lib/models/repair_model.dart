class Repair {
  final String id;
  final String clientId;
  final String code;
  final String remarks;
  final int status;
  final int paymentStatus;
  final double totalAmount;
  final String clientName;
  final List<RepairService> services;
  final List<RepairMaterial> materials;

  Repair({
    required this.id,
    required this.clientId,
    required this.code,
    required this.remarks,
    required this.status,
    required this.paymentStatus,
    required this.totalAmount,
    required this.clientName,
    required this.services,
    required this.materials,
  });

  factory Repair.fromJson(Map<String, dynamic> json) {
    return Repair(
      id: json['id']?.toString() ?? '',
      clientId: json['client_id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      remarks: json['remarks']?.toString() ?? '',
      status: (json['status'] as int?) ?? 0,
      paymentStatus: (json['payment_status'] as int?) ?? 0,
      totalAmount: json['total_amount'] is String
          ? double.tryParse(json['total_amount']) ?? 0.0
          : (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      clientName: json['client']?.toString() ?? '',
      services: List<Map<String, dynamic>>.from(json['services'] ?? [])
          .map((s) => RepairService.fromJson(s))
          .toList(),
      materials: List<Map<String, dynamic>>.from(json['materials'] ?? [])
          .map((m) => RepairMaterial.fromJson(m))
          .toList(),
    );
  }

  Repair copyWith({
    String? id,
    String? clientId,
    String? code,
    String? remarks,
    int? status,
    int? paymentStatus,
    double? totalAmount,
    String? clientName,
    List<RepairService>? services,
    List<RepairMaterial>? materials,
  }) {
    return Repair(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      code: code ?? this.code,
      remarks: remarks ?? this.remarks,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      totalAmount: totalAmount ?? this.totalAmount,
      clientName: clientName ?? this.clientName,
      services: services ?? List.from(this.services), // Creates new list
      materials: materials ?? List.from(this.materials), // Creates new list
    );
  }
}

class RepairMaterial {
  final String material;
  final double cost;
  final int usedQuantity;

  RepairMaterial({
    required this.material,
    required this.cost,
    required this.usedQuantity,
  });

  factory RepairMaterial.fromJson(Map<String, dynamic> json) {
    return RepairMaterial(
      material: json['material']?.toString() ?? '',
      cost: json['cost'] is String
          ? double.tryParse(json['cost']) ?? 0.0
          : (json['cost'] as num?)?.toDouble() ?? 0.0,
      usedQuantity: (json['used_quantity'] as int?) ?? 0,
    );
  }

  RepairMaterial copyWith({
    String? material,
    double? cost,
    int? usedQuantity,
  }) {
    return RepairMaterial(
      material: material ?? this.material,
      cost: cost ?? this.cost,
      usedQuantity: usedQuantity ?? this.usedQuantity,
    );
  }
}

class RepairService {
  final String? id;
  final String serviceId;
  final String serviceName;
  final double fee;

  RepairService({
    this.id,
    required this.serviceId,
    required this.serviceName,
    required this.fee,
  });

  // Add copyWith method
  RepairService copyWith({
    String? id,
    String? serviceId,
    String? serviceName,
    double? fee,
  }) {
    return RepairService(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      fee: fee ?? this.fee,
    );
  }

  factory RepairService.fromJson(Map<String, dynamic> json) {
    return RepairService(
      id: json['repair_id']?.toString(),
      serviceId: json['service_id'].toString(),
      serviceName: json['service'] ?? json['serviceName'] ?? '',
      fee: (json['fee'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'repair_id': id,
      'service_id': serviceId,
      'service': serviceName,
      'fee': fee,
    };
  }
}

class Client {
  final String id;
  final String name;

  Client({
    required this.id,
    required this.name,
  });

  // Add copyWith method
  Client copyWith({
    String? id,
    String? name,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'].toString(),
      name: json['name'] ??
          '${json['lastname']}, ${json['firstname']} ${json['middlename']}',
    );
  }
}

class Service {
  final String id;
  final String name;
  final double cost;

  Service({
    required this.id,
    required this.name,
    required this.cost,
  });

  // Add copyWith method
  Service copyWith({
    String? id,
    String? name,
    double? cost,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      cost: cost ?? this.cost,
    );
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'].toString(),
      name: json['service'] ?? json['name'],
      cost: (json['cost'] ?? 0).toDouble(),
    );
  }
}

class NewRepairModel {
  final String clientId;
  final String remarks;

  NewRepairModel({required this.clientId, required this.remarks});
  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      'remarks': remarks,
    };
  }
}
