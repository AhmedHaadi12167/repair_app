// import 'package:flutter/material.dart';

class RepairRequestModel {
  final int id;
  final int userId;
  final String deviceBrand;
  final String issueType;
  final String details;
  final String status;
  final DateTime requestedAt;
  final DateTime? updatedAt;
  final String? user;

  RepairRequestModel({
    required this.id,
    required this.userId,
    required this.deviceBrand,
    required this.issueType,
    required this.details,
    required this.status,
    required this.requestedAt,
    this.updatedAt,
    this.user,
  });

  factory RepairRequestModel.fromJson(Map<String, dynamic> json) {
    // final statusMap = {
    //   ['Pending', Colors.grey],
    //   ['Approved', Colors.blue],
    //   ['Rejected', Colors.red]
    // };
    return RepairRequestModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      deviceBrand: json['device_brand'] ?? 'Unknown',
      issueType: json['issue_type'] ?? 'Unknown',
      details: json['details'] ?? '',
      status: json['status'] ?? "Pending",
      user: json['user'] ?? 'Unkown user',
      requestedAt: DateTime.parse(json['requested_at']),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'device_brand': deviceBrand,
      'issue_type': issueType,
      'details': details,
      'status': status,
      'requested_at': requestedAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}
