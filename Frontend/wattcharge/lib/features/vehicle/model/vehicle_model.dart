class VehicleModel {
  final String id;
  final String brand;
  final String modelName;
  final String imageUrl;
  final String type; // 'Sedan' or 'SUV'

  const VehicleModel({
    required this.id,
    required this.brand,
    required this.modelName,
    required this.imageUrl,
    required this.type,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      modelName: json['modelName'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      type: json['type'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brand': brand,
      'modelName': modelName,
      'imageUrl': imageUrl,
      'type': type,
    };
  }
}
