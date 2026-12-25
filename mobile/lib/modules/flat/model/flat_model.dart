
class FlatModel {
  final String? id;
  final String? societyId;
  final String? ownerId;
  final String? blockNumber;
  final String? flatNumber;
  final String? bhkType;
  final String? status;

  FlatModel({
    this.id,
    this.societyId,
    this.ownerId,
    this.blockNumber,
    this.flatNumber,
    this.bhkType,
    this.status,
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
    );
  }

  String get displayName =>
      'Block ${blockNumber ?? '-'} - Flat ${flatNumber ?? '-'}';
}
