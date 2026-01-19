import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:frontend/models/repair_request_model.dart';

import '../../config.dart';
import '../analytics_model.dart';
import '../material_model.dart';
import '../services_model.dart';
import '../variants_model.dart';
import '/auth/md5_helper.dart';
import '/models/clients_model.dart';
import '/models/repair_model.dart';
import '/models/repairs_model.dart';
import 'package:http/http.dart' as http;
import '../stats_model.dart';
import 'package:flutter/foundation.dart';
import 'package:bcrypt/bcrypt.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';
import '../users_model.dart';
import '../notificationsModel.dart';

Future<StatsModel> fetchStats() async {
  final response = await http.get(Uri.parse('${AppConfig.baseUrl}/stats/'));

  if (response.statusCode == 200) {
    return StatsModel.fromJson(json.decode(response.body));
  } else {
    throw Exception('Failed to load statistics');
  }
}

const baseUrl = '${AppConfig.baseUrl}/repairs';
Future<List<RepairModel>> fetchRepairs() async {
  final res = await http.get(Uri.parse(baseUrl));

  if (res.statusCode == 200) {
    final List jsonList = json.decode(res.body);
    return jsonList.map((e) => RepairModel.fromJson(e)).toList();
  } else {
    throw Exception('Failed to fetch repairs');
  }
}

// Repair details API

Future<Map<String, dynamic>> fetchRepairData(String id) async {
  final detailsRes = await http.get(Uri.parse('$baseUrl/details/$id'));
  final servicesRes = await http.get(Uri.parse('$baseUrl/services/$id'));
  final materialsRes = await http.get(Uri.parse('$baseUrl/materials/$id'));

  if (detailsRes.statusCode == 200 && servicesRes.statusCode == 200) {
    final detailsList = jsonDecode(detailsRes.body);
    final details =
        (detailsList is List && detailsList.isNotEmpty) ? detailsList[0] : {};

    final services =
        List<Map<String, dynamic>>.from(jsonDecode(servicesRes.body));
    final materials =
        List<Map<String, dynamic>>.from(jsonDecode(materialsRes.body));

    final statusMap = {
      0: 'Pending',
      1: 'Approved',
      2: 'In Progress',
      3: 'Checking',
      4: 'Done',
      5: 'Cancelled',
    };

    final statusText = statusMap[details['status']] ?? 'Unknown';

    return {
      'details': {
        'id': details['id'],
        'code': details['code'] ?? '',
        'client_id': details['client_id'],
        'client': details['client'] ?? '',
        'remarks': details['remarks'] ?? '',
        'amount': details['total_amount'] ?? 0.0,
        'payment_status': (details['payment_status'] == 1) ? 'Paid' : 'Unpaid',
        'status': statusText,
      },
      'services': services,
      'materials': materials,
    };
  } else {
    throw Exception('Failed to load repair data');
  }
}

Future<Map<String, dynamic>> fetchRepairServiceNames() async {
  try {
    final url = Uri.parse('http://10.0.2.2:3000/api/services');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      final List<Map<String, dynamic>> services = [];

      for (var item in data) {
        final id = item['id'];
        final name = item['service']?.toString() ?? '';
        final cost = item['cost']?.toDouble() ?? 0.0;

        if (id != null && name.isNotEmpty) {
          services.add({
            'id': id,
            'name': name,
            'cost': cost,
          });
        }
      }
      return {
        'services': services,
        'names': services.map((e) => e['name']).toList(),
      };
    }

    throw Exception('API returned ${response.statusCode}');
  } catch (e) {
    debugPrint('Error fetching services: $e');
    rethrow;
  }
}

// New Repair
class APIService {
  static const String baseUrl = AppConfig.baseUrl;

  static Future<List<MaterialModel>> fetchMaterials() async {
    final response = await http.get(Uri.parse('$baseUrl/materials'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) => MaterialModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load materials');
    }
  }

  static Future<MaterialModel> getMaterialById(MaterialModel material) async {
    final response =
        await http.get(Uri.parse('$baseUrl/materials/${material.id}'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return MaterialModel.fromJson(data);
    } else {
      throw Exception('Failed to load material');
    }
  }

  static Future<MaterialModel?> addMaterial({
    required int id,
    required String material,
  }) async {
    final url = Uri.parse('$baseUrl/materials');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'material': material,
      }),
    );

    if (response.statusCode == 201) {
      return MaterialModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
          'Failed to add material. Status Code: ${response.statusCode}');
    }
  }

  static Future<bool> updateMaterial(MaterialModel material) async {
    final url = Uri.parse('$baseUrl/materials/${material.id}');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(material.toJson()),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception(
          'Failed to update material. Status Code: ${response.statusCode}');
    }
  }

  static Future<void> deleteMaterial(MaterialModel material) async {
    final url = Uri.parse('$baseUrl/materials/${material.id}');
    final response = await http.delete(url);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
          'Failed to delete material. Status: ${response.statusCode}');
    }
  }

  static Future<void> addRepair(NewRepairModel repair) async {
    final url = Uri.parse('$baseUrl/repairs');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(repair.toJson()),
    );

    if (response.statusCode == 201) {
      return;
    } else if (response.statusCode == 404) {
      throw Exception("Client ID not recognized.");
    } else {
      throw Exception(
          "Failed to add repair. Status Code: ${response.statusCode}");
    }
  }

  Future<List<RepairModel>> getRepairByUserId(UserModel? user) async {
    if (user == null) {
      throw Exception('User is not logged in');
    }

    final response =
        await http.get(Uri.parse('$baseUrl/repairs/user/${user.id}'));

    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);

      if (body['success'] == true && body['data'] is List) {
        final List<dynamic> data = body['data'];
        return data.map((item) => RepairModel.fromJson(item)).toList();
      } else {
        // In case "success" is false or data is not a list
        return [];
      }
    } else {
      throw Exception('Failed to load repairs for user ${user.id}');
    }
  }

  static Future<void> deleteRepair(String repairId) async {
    final url = Uri.parse('$baseUrl/repairs/$repairId');

    final response = await http.delete(url);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
          'Failed to delete repair. Status: ${response.statusCode}');
    }
  }

  static Future<List<UserModel>> fetchUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);

      return data.map((json) => UserModel.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load users");
    }
  }

  static Future<UserModel?> login(
      String email, String username, String password) async {
    List<UserModel> users = await fetchUsers();

    for (var user in users) {
      if (user.email == email ||
          user.username == username &&
              BCrypt.checkpw(password.trim(), user.password)) {
        return user;
      }
    }
    return null;
  }

  Future<UserModel?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');

    if (userId == null) return null;

    // Assuming you have a method like this to fetch user by ID
    return await getUserById(userId);
  }

  Future<UserModel> getUserById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$id'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data);
    } else {
      print('Failed to load user data');
      throw Exception('Failed to load user data');
    }
  }

  Future<bool> updateUser(UserModel user) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/${user.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  Future<void> updateUserLastLogin(int? userId) async {
    final url = Uri.parse('$baseUrl/users/$userId');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'last_login': DateTime.now().toIso8601String()}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update last login');
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/users/$id'));

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        print("❌ Failed to delete user: ${response.body}");
        return false;
      }
    } catch (e) {
      print("❌ Exception while deleting user: $e");
      return false;
    }
  }

  Future<UserModel> createUser(UserModel user) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstname': user.firstname,
        'middlename': user.middlename,
        'lastname': user.lastname,
        'email': user.email,
        'username': user.username,
        'password': user.password,
        'type': user.type,
        'status': user.status,
        'date_added': user.dateAdded.toIso8601String(),
      }),
    );
    user.toJson().forEach((key, value) {
      if (value == null) {
        print("⚠️ NULL FIELD DETECTED: $key is null");
      }
    });

    if (response.statusCode == 201) {
      // Parse the JSON string into a Map
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      print('✅ User created successfully: ${responseData}');
      return UserModel.fromJson(responseData);
    } else {
      final Map<String, dynamic> errorData = jsonDecode(response.body);
      final String errorMessage = errorData['message'] ?? 'Unknown error';

      // Optionally log it
      print('❌ Failed to create user: $errorMessage');

      // Throw the real backend message
      throw Exception(errorMessage);
    }
  }

  static String md5(String input) {
    return md5Convert(input);
  }

  Future<List<ClientModel>> fetchClients() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/clients'));

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);

        return data.map((json) => ClientModel.fromJson(json)).toList();
      } else {
        throw Exception("Failed to load users");
      }
    } catch (err) {
      print("Failed to fetch clients $err");
      return [];
    }
  }

  Future<ClientModel?> addClient({
    required String fullName,
    required String contact,
    required String email,
    required String address,
  }) async {
    try {
      List<String> parts = fullName.trim().split(RegExp(r'\s+'));
      String firstName = parts.isNotEmpty ? parts[0] : '';
      String middleName = parts.length > 2 ? parts[1] : '';
      String lastName = parts.length > 1 ? parts.last : '';

      final response = await http.post(
        Uri.parse('$baseUrl/clients'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "firstname": firstName,
          "middlename": middleName,
          "lastname": lastName,
          "contact": contact.toString(),
          "email": email,
          "address": address,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return ClientModel.fromJson(json);
      } else {
        print("❌ Failed to add client: ${response.body}");
      }
    } catch (e) {
      print("❌ Exception while adding client: $e");
    }
    return null;
  }

  Future<bool> updateClient({
    required int id,
    required String firstname,
    required String lastname,
    String? middlename,
    required String contact,
    required String email,
    required String address,
  }) async {
    try {
      // Prepare the payload with separate name fields
      final payload = {
        'firstname': firstname,
        if (middlename != null) 'middlename': middlename,
        'lastname': lastname,
        'contact': contact,
        'email': email,
        'address': address,
      };

      final response = await http.put(
        Uri.parse('$baseUrl/clients/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print('❌ Update failed with status: ${response.statusCode}');
        print('❌ Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('💥 Error updating client: $e');
      return false;
    }
  }

  Future<bool> deleteClient(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/clients/$id'),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print("❌ Failed to delete client: ${response.body}");
        return false;
      }
    } catch (e) {
      print("❌ Exception while deleting client: $e");
      return false;
    }
  }

  Future<ClientModel?> getClientById(int clientId) async {
    try {
      final url = Uri.parse('$baseUrl/clients/$clientId');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return ClientModel.fromJson(jsonData);
      } else {
        print('❌ Server responded with error: ${response.statusCode}');
        return null;
      }
    } on SocketException catch (e) {
      print('📡 Network error: $e');
      return null;
    } on FormatException catch (e) {
      print('🔤 JSON parsing error: $e');
      return null;
    } catch (e) {
      print('💥 Unexpected error: $e');
      return null;
    }
  }

  Future<List<ServicesModel>> getServices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/services'));

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        print('🔥fetched services: $data');
        return data.map((json) => ServicesModel.fromJson(json)).toList();
      } else {
        throw Exception("Failed to load services");
      }
    } catch (err) {
      print("Failed to fetch services $err");
      return [];
    }
  }

  Future<ServicesModel?> addService({
    required int id,
    required String service,
    required String? description,
    required double cost,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/services'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "service": service,
          "description": description ?? '',
          "cost": cost,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return ServicesModel.fromJson(json);
      } else {
        print("❌ Failed to add service: ${response.body}");
      }
    } catch (e) {
      print("❌ Exception while adding service: $e");
    }
    return null;
  }

  Future<bool> updateService(ServicesModel service) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/services/${service.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(service.toJson()),
      );

      print('Service update response: ${response.statusCode}');
      print('Response body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating service: $e');
      return false;
    }
  }

  Future<bool> deleteService(int serviceId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/services/$serviceId'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('💥 Error deleting service: $e');
      return false;
    }
  }

  Future<ServicesModel?> getServiceById(ServicesModel service) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/services/${service.id}'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // ignore: unnecessary_null_comparison
        return ServicesModel.fromJson(data);
      } else {
        print("❌ Failed to fetch service by ID: ${response.body}");
        return null;
      }
    } catch (e) {
      print("❌ Exception while fetching service: $e");
      return null;
    }
  }

  Future<bool> makePayment({
    required String repairId,
    required double amount,
    required String note,
    required String method, // "Cash" or "EVC"
    DateTime? createdAt,
  }) async {
    final url = Uri.parse('$baseUrl/payments');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'repair_id': repairId,
        'amount': amount,
        'note': note,
        'method': method,
        'created_at': createdAt?.toIso8601String(),
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Payment failed: ${response.body}');
      return false;
    }
  }

  Future<List<NotificationsModel>> fetchNotifications() async {
    final response = await http.get(Uri.parse('$baseUrl/notifications'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      // 👇 Make sure your backend uses this "data" key
      final List<dynamic> notificationsJson = jsonResponse['data'];

      return notificationsJson
          .map((item) => NotificationsModel.fromJson(item))
          .toList();
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  Future<bool> deleteNotification(int notificationId) async {
    final url = Uri.parse('$baseUrl/notifications/$notificationId');

    final response = await http.delete(url);

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      print('Failed to delete notification: ${response.body}');
      return false;
    }
  }

  Future<List<NotificationsModel>> getNotificationByUserId(int userId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/notifications/$userId'));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List<dynamic> list = json['data'];
      return list.map((e) => NotificationsModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch notifications');
    }
  }

  Future<void> markNotificationsAsRead(int userId) async {
    final response =
        await http.put(Uri.parse('$baseUrl/notifications/mark-read/$userId'));

    if (response.statusCode != 200) {
      throw Exception('Failed to mark notifications as read');
    }
  }

  Future<bool> sendRepairRequest(RepairRequestModel request) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/request'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      print('Sending request... ${request.toJson()}');
      if (response.statusCode == 201) {
        debugPrint('✅ Repair request sent successfully');
        return true;
      } else {
        debugPrint(
            '❌ Failed to send repair request: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
      return false;
    }
  }

  /// Fetch all repair requests
  static Future<List<RepairRequestModel>> fetchRepairRequests() async {
    final url = Uri.parse('$baseUrl/request');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List<dynamic> data = decoded['data'];

      return data.map((item) => RepairRequestModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load repair requests');
    }
  }

  /// 🔄 Update the status of a repair request
  static Future<bool> updateStatus(int id, String status) async {
    final url = Uri.parse('$baseUrl/request/update-status/$id');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'status': status,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error updating status: $e');
      return false;
    }
  }

  static Future<int> fetchUnreadNotificationCount(String? userId) async {
    if (userId == null) {
      debugPrint("❌ User ID is null. Cannot fetch notifications.");
      return 0;
    }

    try {
      final url = Uri.parse('$baseUrl/notifications/unread-count/$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['unreadCount'] ?? 0;
      } else {
        debugPrint(
            "❌ Failed to fetch unread count. Code: ${response.statusCode}");
        return 0;
      }
    } catch (e) {
      debugPrint("❌ Exception fetching unread count: $e");
      return 0;
    }
  }

  static Future<void> markAllNotificationsAsRead(String? userId) async {
    try {
      final url = Uri.parse('$baseUrl/notifications/mark-all-read/$userId');
      final response = await http.put(url);

      if (response.statusCode == 200) {
        debugPrint("✅ Notifications marked as read.");
      } else {
        debugPrint(
            "❌ Failed to mark notifications. Code: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Error marking notifications as read: $e");
    }
  }

  static Future<AnalyticsSummary> getAnalyticsSummary() async {
    final response = await http.get(Uri.parse('$baseUrl/analytics/summary'));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return AnalyticsSummary.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load analytics summary');
    }
  }

  static Future<Map<String, dynamic>> resetPassword(
      String email, String newPassword) async {
    final url = Uri.parse('$baseUrl/otp/reset-password');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'newPassword': newPassword.trim(),
      }),
    );

    print('email: $email, and newPassword: $newPassword');

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> sendOtp(String email) async {
    final url = Uri.parse('$baseUrl/otp/send-otp');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> verifyOtp(
      String email, String otp) async {
    final url = Uri.parse('$baseUrl/otp/verify-otp');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email.trim(), 'code': otp.trim()}),
    );

    print("✅ Response body: ${response.body}");
    if (response.statusCode != 200) {
      print('Failed to verify OTP. Status code: ${response.statusCode}');
    }

    return jsonDecode(response.body);
  }

  // fetch material variants
  static Future<List<VariantsModel>> fetchMaterialVariants() async {
    final response = await http.get(Uri.parse('$baseUrl/materials/variants'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body)['data'];
      return data.map((item) => VariantsModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load material variants');
    }
  }

  //fetch variant by material id
  static Future<List<VariantsModel>> fetchVariantsByMaterialId(
      int materialId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/materials/$materialId/variants'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      if (jsonData['success'] == true && jsonData['data'] != null) {
        return (jsonData['data'] as List)
            .map((item) => VariantsModel.fromJson(item))
            .toList();
      } else {
        throw Exception('No variants found for material ID: $materialId');
      }
    } else {
      throw Exception('Failed to load variants: ${response.statusCode}');
    }
  }

  //Fetch variant by variant id
  static Future<VariantsModel?> fetchVariantById(int variantId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/materials/variants/$variantId'));

    if (response.statusCode == 200) {
      //take it from data:
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return VariantsModel.fromJson(jsonData['data']);
    } else {
      print('❌ Failed to load variant: ${response.statusCode}');
      throw Exception('Failed to load variant: ${response.statusCode}');
    }
  }

// Update variant
  static Future<VariantsModel> updateVariant({
    required int variantId,
    required String variant,
    required int materialId,
    required String variantType,
    required String spec,
    required int quantity,
    required double cost,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/materials/variants/$variantId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': variantId,
        'variant_name': variant,
        'material_id': materialId,
        'variant_type': variantType,
        'spec': spec,
        'quantity': quantity,
        'cost': cost,
      }),
    );

    if (response.statusCode == 200) {
      return VariantsModel.fromJson(jsonDecode(response.body));
    } else {
      print('❌ Failed to update variant: ${response.body}');
      throw Exception('Failed to update variant: ${response.statusCode}');
    }
  }

  // Add new variant
  static Future<VariantsModel?> addVariant({
    required String variant,
    required int materialId,
    required variantType,
    required String spec,
    required int quantity,
    required double cost,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/materials/variants'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "variant_name": variant,
        "material_id": materialId,
        "variant_type": variantType,
        "spec": spec,
        "quantity": quantity,
        "cost": cost,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return VariantsModel.fromJson(jsonDecode(response.body));
    } else {
      print('❌ Failed to add variant: ${response.body}');
      return null;
    }
  }

  // Delete variant
  static Future<bool> deleteVariant(int variantId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/materials/variants/$variantId'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('❌ Failed to delete variant: ${response.body}');
      return false;
    }
  }
}

///END OF THE CLASS APISERVICE

// Fetching Services
Future<List<ServiceModel>> fetchServices() async {
  final response = await http.get(Uri.parse('${AppConfig.baseUrl}/services'));

  if (response.statusCode == 200) {
    final List<dynamic> jsonData = jsonDecode(response.body);
    return jsonData.map((e) => ServiceModel.fromJson(e)).toList();
  } else {
    throw Exception('Failed to load services');
  }
}

// Updating Repair
Future<Map<String, dynamic>> updateRepair({
  required int repairId,
  required List<ServiceItem> selectedServices,
  required List<MaterialItem> selectedMaterials,
  required String paymentStatus,
  required String repairStatus,
  required String remarks,
}) async {
  final url = Uri.parse('$baseUrl/details/$repairId');

  try {
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "remarks": remarks,
        "payment_status": paymentStatus,
        "status": repairStatus,
        "services":
            selectedServices.map((s) => {"service_id": s.serviceId}).toList(),
        "materials": selectedMaterials
            .map((m) => {
                  "material_id": m.materialId,
                  "variant_id": m.variantId,
                  "used_quantity": 1 // Or use actual value
                })
            .toList(),
      }),
    );

    print('✅materials are: ${selectedMaterials.map((m) => {
          "id": m.materialId,
          "variant_id": m.variantId,
        }).toList()}');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return {
        "success": json['success'] ?? false,
        "message": json['message'] ?? "No message from server."
      };
    } else {
      return {
        "success": false,
        "message": "Server error: ${response.statusCode}"
      };
    }
  } catch (e) {
    return {"success": false, "message": "Error: $e"};
  }
}

// Delete Repair Service
Future<bool> deleteRepairService(int? repairId, int serviceId) async {
  try {
    // const baseUrl = 'http://10.0.2.2:3000/api/repairs';
    final url = Uri.parse('$baseUrl/$repairId/services/$serviceId');
    final response = await http.delete(url);

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Failed to delete service: ${response.body}');
      return false;
    }
  } catch (e) {
    print('Error deleting repair service: $e');
    return false;
  }
}

Future<bool> deleteRepairMaterial(int? repairId, int? materialId) async {
  try {
    final url = Uri.parse('$baseUrl/$repairId/materials/$materialId');
    final response = await http.delete(url);

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Failed to delete material: ${response.body}');
      return false;
    }
  } catch (e) {
    print('Error deleting repair material: $e');
    return false;
  }
}
