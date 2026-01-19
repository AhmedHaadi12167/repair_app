class MaterialModel {
  final int id;
  final String material;
  final int? isDeleted;
  final int quantity;
  final double cost;

  MaterialModel({
    required this.id,
    required this.material,
    this.isDeleted,
    required this.quantity,
    required this.cost,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    final double cost = json['cost'] is String
        ? double.tryParse(json['cost']) ?? 0.0
        : (json['cost'] as int).toDouble();

    final int quantity = json['quantity'] is String
        ? int.tryParse(json['quantity']) ?? 0
        : json['quantity'] ?? 0;

    return MaterialModel(
      id: json['id'],
      material: json['material'],
      isDeleted: json['is_deleted'] ?? 0,
      quantity: quantity,
      cost: cost,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'material': material,
      'is_deleted': isDeleted ?? 0,
      'quantity': quantity,
      'cost': cost,
    };
  }
}
