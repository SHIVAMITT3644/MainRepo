class VehicleModel {
  final String? id;
  final String? societyId;
  final String? flatId;
  final String? blockNumber;
  final String? flatNumber;
  final String? ownerName;
  final String? ownerMobileNumber;
  final String? vehicleType;
  final String? vehicleNumber;
  final String? brand;
  final String? model;
  final String? colour;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  VehicleModel({
    this.id,
    this.societyId,
    this.flatId,
    this.blockNumber,
    this.flatNumber,
    this.ownerName,
    this.ownerMobileNumber,
    this.vehicleType,
    this.vehicleNumber,
    this.brand,
    this.model,
    this.colour,
    this.createdAt,
    this.updatedAt,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    final flat = json['flatId'];

    return VehicleModel(
      id: json['_id']?.toString(),
      societyId: json['societyId']?.toString(),
      flatId: flat is Map ? flat['_id']?.toString() : flat?.toString(),
      blockNumber: flat is Map ? flat['blockNumber']?.toString() : null,
      flatNumber: flat is Map ? flat['flatNumber']?.toString() : null,
      ownerName: flat is Map && flat['ownerId'] is Map
          ? flat['ownerId']['name']?.toString()
          : null,
      ownerMobileNumber: flat is Map && flat['ownerId'] is Map
          ? flat['ownerId']['mobileNumber']?.toString()
          : null,
      vehicleType: json['vehicleType']?.toString(),
      vehicleNumber: json['vehicleNumber']?.toString(),
      brand: json['brand']?.toString(),
      model: json['model']?.toString(),
      colour: json['colour']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}
