class ClientModel {
  final int id;
  final String firstname;
  final String? middlename;
  final String lastname;
  final String name;
  final String contact;
  final String email;
  final String address;
  final int deleteFlag;
  final DateTime dateCreated;
  final DateTime? dateUpdated;

  ClientModel({
    required this.id,
    required this.firstname,
    this.middlename,
    required this.lastname,
    required this.name,
    required this.contact,
    required this.email,
    required this.address,
    required this.deleteFlag,
    required this.dateCreated,
    this.dateUpdated,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    final firstname = json['firstname'] ?? '';
    final middlename = json['middlename'];
    final lastname = json['lastname'] ?? '';

    final name = [
      firstname,
      if (middlename != null && middlename.isNotEmpty) middlename,
      lastname
    ].join(' ');
    return ClientModel(
      id: json['id'] ?? 0,
      firstname: json['firstname'] ?? '',
      middlename: json['middlename'] ?? '',
      lastname: json['lastname'] ?? '',
      name: name,
      contact: json['contact'].toString(),
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      deleteFlag: json['delete_flag'] != null
          ? int.tryParse(json['delete_flag'].toString()) ?? 0
          : 0,
      dateCreated: (json['date_created'] != null &&
              json['date_created'].toString().isNotEmpty)
          ? DateTime.tryParse(json['date_created'].toString()) ?? DateTime.now()
          : DateTime.now(),
      dateUpdated: json['date_updated'] != null &&
              json['date_updated'].toString().isNotEmpty
          ? DateTime.parse(json['date_updated'].toString())
          : null,
    );
  }
}
