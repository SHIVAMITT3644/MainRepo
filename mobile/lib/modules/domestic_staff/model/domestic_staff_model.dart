class DomesticStaffModel {
  final String? id;
  final String? societyId;
  final String? flatId;
  final String? name;
  final String? mobileNumber;
  final String? workType;
  final DateTime? joinedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DomesticStaffModel({
    this.id,
    this.societyId,
    this.flatId,
    this.name,
    this.mobileNumber,
    this.workType,
    this.joinedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory DomesticStaffModel.fromJson(Map<String, dynamic> json) {
    final flat = json['flatId'];

    return DomesticStaffModel(
      id: json['_id']?.toString(),
      societyId: json['societyId']?.toString(),
      flatId: flat is Map ? flat['_id']?.toString() : flat?.toString(),
      name: json['name']?.toString(),
      mobileNumber: json['mobileNumber']?.toString(),
      workType: json['workType']?.toString(),
      joinedAt: json['joinedAt'] != null
          ? DateTime.tryParse(json['joinedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}
