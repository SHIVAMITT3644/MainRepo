class DeliveryModel {
  final String? id;
  final String? societyId;
  final String? flatId;
  final String? flatBlockNumber;
  final String? flatNumber;
  final String? createdBy;
  final String? createdByRole;
  final String? companyName;
  final String? orderId;
  final String? deliveryPersonName;
  final String? otp;
  final String? deliveryStatus;
  final String? deliveredBy;
  final DateTime? deliveredAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DeliveryModel({
    this.id,
    this.societyId,
    this.flatId,
    this.flatBlockNumber,
    this.flatNumber,
    this.createdBy,
    this.createdByRole,
    this.companyName,
    this.orderId,
    this.deliveryPersonName,
    this.otp,
    this.deliveryStatus,
    this.deliveredBy,
    this.deliveredAt,
    this.createdAt,
    this.updatedAt,
  });

  factory DeliveryModel.fromJson(Map<String, dynamic> json) {
    return DeliveryModel(
      id: json['_id']?.toString(),
      societyId: json['societyId']?.toString(),
      flatId: json['flatId'] is Map
          ? json['flatId']['_id']?.toString()
          : json['flatId']?.toString(),
      flatBlockNumber: json['flatId'] is Map
          ? json['flatId']['blockNumber']?.toString()
          : null,
      flatNumber: json['flatId'] is Map
          ? json['flatId']['flatNumber']?.toString()
          : null,
      createdBy: json['createdBy'] is Map
          ? json['createdBy']['_id']?.toString()
          : json['createdBy']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      companyName: json['companyName']?.toString(),
      orderId: json['orderId']?.toString(),
      deliveryPersonName: json['deliveryPersonName']?.toString(),
      otp: json['otp']?.toString(),
      deliveryStatus: json['deliveryStatus']?.toString(),
      deliveredBy: json['deliveredBy'] is Map
          ? json['deliveredBy']['_id']?.toString()
          : json['deliveredBy']?.toString(),
      deliveredAt: json['deliveredAt'] == null
          ? null
          : DateTime.tryParse(json['deliveredAt'].toString()),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'].toString()),
    );
  }
}
