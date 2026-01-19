// ignore_for_file: file_names

class NotificationsModel {
  int? id;
  int? userId;
  String? message;
  int? isRead;
  String? createdAt;

  NotificationsModel(
      {this.id, this.userId, this.message, this.isRead, this.createdAt});

  NotificationsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    message = json['message'];
    isRead = json['is_read'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['message'] = message;
    data['is_read'] = isRead;
    data['created_at'] = createdAt;
    return data;
  }
}
