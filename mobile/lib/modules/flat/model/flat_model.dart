class FlatModel {
  final String? id;
  final String? societyId;
  final String? ownerId;
  final String? blockNumber;
  final String? flatNumber;
  final String? bhkType;
  final String? status;
  final String? ownerName;
  final String? ownerMobileNumber;

  FlatModel({
    this.id,
    this.societyId,
    this.ownerId,
    this.blockNumber,
    this.flatNumber,
    this.bhkType,
    this.status,
    this.ownerName,
    this.ownerMobileNumber,
  });

  factory FlatModel.fromJson(Map<String, dynamic> json) {
    return FlatModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      societyId: json['societyId']?.toString(),
      ownerId: json['ownerId'] is Map
          ? json['ownerId']['_id']?.toString()
          : json['ownerId']?.toString(),
      blockNumber: json['blockNumber']?.toString(),
      flatNumber: json['flatNumber']?.toString(),
      bhkType: json['bhkType']?.toString(),
      status: json['status']?.toString(),
      ownerName: json['ownerId'] is Map
          ? json['ownerId']['name']?.toString()
          : null,
      ownerMobileNumber: json['ownerId'] is Map
          ? json['ownerId']['mobileNumber']?.toString()
          : null,
    );
  }

  String get displayName =>
      'Block ${blockNumber ?? '-'} - Flat ${flatNumber ?? '-'}';
}
