class VariantsModel {
  final int id;
  final int materialId;
  final String variant;
  final String? variantType;
  final String? spec;
  final int quantity;
  final double cost;

  VariantsModel({
    required this.id,
    required this.materialId,
    required this.variant,
    this.variantType,
    this.spec,
    required this.quantity,
    required this.cost,
  });

  factory VariantsModel.fromJson(Map<String, dynamic> json) {
    return VariantsModel(
      id: json['id'],
      materialId: json['material_id'],
      variant: json['variant_name'] ?? '',
      variantType: json['variant_type'] ?? '',
      spec: json['spec'] ?? '',
      quantity: json['quantity'] ?? 0,
      cost: double.tryParse(json['cost'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'material_id': materialId,
      'variant_name': variant,
      'variant_type': variantType ?? '',
      'spec': spec ?? '',
      'quantity': quantity,
      'cost': cost,
    };
  }
}
