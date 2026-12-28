class FamilyMemberModel {
  final String? id;
  final String? societyId;
  final String? flatId;
  final String? name;
  final String? relationWithOwner;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? mobileNumber;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FamilyMemberModel({
    this.id,
    this.societyId,
    this.flatId,
    this.name,
    this.relationWithOwner,
    this.dateOfBirth,
    this.gender,
    this.mobileNumber,
    this.createdAt,
    this.updatedAt,
  });

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) {
    final flat = json['flatId'];

    return FamilyMemberModel(
      id: json['_id']?.toString(),
      societyId: json['societyId']?.toString(),
      flatId: flat is Map ? flat['_id']?.toString() : flat?.toString(),
      name: json['name']?.toString(),
      relationWithOwner: json['relationWithOwner']?.toString(),
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'].toString())
          : null,
      gender: json['gender']?.toString(),
      mobileNumber: json['mobileNumber']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}
