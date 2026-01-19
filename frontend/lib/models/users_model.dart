class UserModel {
  final int id;
  final String firstname;
  final String? middlename;
  final String lastname;
  final String username;
  final String password;
  final String? fullName;
  final String email;
  final String? avatar;
  final String? lastLogin;
  final String type;
  final int status;
  final DateTime dateAdded;
  final DateTime? dateUpdated;

  UserModel({
    required this.id,
    required this.firstname,
    this.middlename,
    required this.lastname,
    required this.username,
    required this.password,
    required this.email,
    this.fullName,
    this.avatar,
    this.lastLogin,
    required this.type,
    required this.status,
    required this.dateAdded,
    this.dateUpdated,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      firstname: json['firstname'] ?? '',
      middlename: json['middlename'] ?? '',
      lastname: json['lastname'] ?? '',
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      email: json['email'] ?? '',
      fullName:
          '${json['firstname'] ?? ''} ${json['middlename'] ?? ''} ${json['lastname'] ?? ''}'
              .trim(),
      avatar: json['avatar'] ?? '',
      lastLogin: json['last_login'] ?? '',
      type: json['type'] ?? 'Customer',
      status: json['status'] ?? 0,
      dateAdded: DateTime.parse(json['date_added']),
      dateUpdated: json['date_updated'] != null &&
              json['date_updated'].toString().isNotEmpty
          ? DateTime.parse(json['date_updated'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstname': firstname,
      'middlename': middlename,
      'lastname': lastname,
      'username': username,
      'password': password,
      'email': email,
      'type': type,
      'status': status,
    };
  }
}
