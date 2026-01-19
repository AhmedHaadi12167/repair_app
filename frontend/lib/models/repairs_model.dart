//Repair list
import 'package:flutter/material.dart';

class RepairModel {
  final String repairId;
  final String code;
  final String? clientId;
  final int? userId;
  final String date;
  final String? client;
  final String remarks;
  final String status;
  final Color statusColor;

  RepairModel({
    required this.repairId,
    required this.code,
    this.clientId,
    this.userId,
    required this.date,
    required this.client,
    required this.remarks,
    required this.status,
    required this.statusColor,
  });

  factory RepairModel.fromJson(Map<String, dynamic> json) {
    final statusMap = {
      0: ['Pending', Colors.grey],
      1: ['Approved', Colors.blue],
      2: ['In Progress', Colors.orange],
      3: ['Checking', Colors.purple],
      4: ['Done', Colors.green],
      5: ['Cancelled', Colors.red],
    };

    final int rawStatus = int.tryParse(json['status'].toString()) ?? 0;
    final statusData = statusMap[rawStatus] ?? ['Unknown', Colors.black];

    return RepairModel(
      repairId: json['id']?.toString() ?? 'N/A',
      code: json['code'] ?? 'N/A',
      clientId: json['client_id']?.toString() ?? 'N/A',
      userId: json['user_id'] ?? 0,
      date: json['date_created'] ?? 'N/A',
      client: json['client'] ?? 'N/A',
      remarks: json['remarks'] ?? 'N/A',
      status: statusData[0] as String,
      statusColor: statusData[1] as Color,
    );
  }
}

//Repair service
class RepairService {
  final String id;
  final String name;
  final double fee;

  RepairService({required this.id, required this.name, required this.fee});

  factory RepairService.fromJson(Map<String, dynamic> json) {
    return RepairService(
      id: json['id'],
      name: json['name'],
      fee: double.parse(json['cost'].toString()),
    );
  }
}

class RepairMaterial {
  final String materialId;
  final String repairId;
  final String name;
  final double cost;

  RepairMaterial(
      {required this.materialId,
      required this.repairId,
      required this.name,
      required this.cost});

  factory RepairMaterial.fromJson(Map<String, dynamic> json) {
    return RepairMaterial(
      materialId: json['id'],
      repairId: json['repair_id'],
      name: json['name'] ?? 'N/A',
      cost: double.parse(json['cost'].toString()),
    );
  }
}

class Client {
  final String id;
  final String name;

  Client({required this.id, required this.name});

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(id: json['id'], name: json['name']);
  }
}

class ServiceModel {
  final int id;
  final String service;
  final double cost;

  ServiceModel({
    required this.id,
    required this.service,
    required this.cost,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'],
      service: json['service'], // assuming the JSON key is "name"
      cost: double.tryParse(json['cost'].toString()) ?? 0.0,
    );
  }
}

//Update Class
class UpdateRepairRequest {
  final List<ServiceItem> services;
  final List<MaterialItem> materials;
  final String paymentStatus;
  final String status;
  final String remarks;

  UpdateRepairRequest({
    required this.services,
    required this.materials,
    required this.paymentStatus,
    required this.status,
    required this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      'services': services.map((s) => s.toJson()).toList(),
      'materials': materials.map((m) => m.toJson()).toList(),
      'payment_status': paymentStatus,
      'status': status,
      'remarks': remarks,
    };
  }
}

class ServiceItem {
  final int serviceId;
  final double fee;

  ServiceItem({
    required this.serviceId,
    required this.fee,
  });

  Map<String, dynamic> toJson() {
    return {
      'service_id': serviceId,
      'fee': fee,
    };
  }
}

class MaterialItem {
  final int materialId;
  final int variantId;
  final double cost;

  MaterialItem({
    required this.materialId,
    required this.variantId,
    required this.cost,
  });

  Map<String, dynamic> toJson() {
    return {
      'material_id': materialId,
      'variant_id': variantId,
      'cost': cost,
    };
  }
}
