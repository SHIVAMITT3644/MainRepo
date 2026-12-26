class GatePassModel {
  final String? id;
  final String? gatePassId;
  final String? passcode;
  final String? flatId;
  final String? visitorType;
  final String? visitorName;
  final String? contactNumber;
  final String? visitDate;
  final String? startTime;
  final int? validFor;
  final DateTime? expiresAt;
  final String? accessLocation;
  final String? visitPurpose;
  final String? approvalStatus;
  final bool? checkedIn;
  final String? gatePassStatus;
  final DateTime? createdAt;

  GatePassModel({
    this.id,
    this.gatePassId,
    this.passcode,
    this.flatId,
    this.visitorType,
    this.visitorName,
    this.contactNumber,
    this.visitDate,
    this.startTime,
    this.validFor,
    this.expiresAt,
    this.accessLocation,
    this.visitPurpose,
    this.approvalStatus,
    this.checkedIn,
    this.gatePassStatus,
    this.createdAt,
  });

  factory GatePassModel.fromJson(Map<String, dynamic> json) {
    return GatePassModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      gatePassId: json['gatePassId']?.toString(),
      passcode: json['passcode']?.toString(),
      flatId: json['flatId'] is Map
          ? json['flatId']['_id']?.toString()
          : json['flatId']?.toString(),
      visitorType: json['visitorType']?.toString(),
      visitorName: json['visitorName']?.toString(),
      contactNumber: json['contactNumber']?.toString(),
      visitDate: json['visitDate']?.toString(),
      startTime: json['startTime']?.toString(),
      validFor: json['validFor'] is num
          ? (json['validFor'] as num).toInt()
          : null,
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString())
          : null,
      accessLocation: json['accessLocation']?.toString(),
      visitPurpose: json['visitPurpose']?.toString(),
      approvalStatus: json['approvalStatus']?.toString(),
      checkedIn: json['checkedIn'] as bool?,
      gatePassStatus: json['gatePassStatus']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
