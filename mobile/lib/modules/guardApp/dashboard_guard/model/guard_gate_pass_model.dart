class GuardGatePassModel {
  final String? id;
  final String? gatePassId;
  final String? passcode;
  final String? visitorType;
  final String? visitorName;
  final String? contactNumber;
  final String? visitDate;
  final String? startTime;
  final String? accessLocation;
  final String? visitPurpose;
  final String? approvalStatus;
  final String? gatePassStatus;
  final String? blockNumber;
  final String? flatNumber;
  final String? residentName;
  final String? residentPhoneNumber;
  final bool? checkedIn;
  final DateTime? expiresAt;

  GuardGatePassModel({
    this.id,
    this.gatePassId,
    this.passcode,
    this.visitorType,
    this.visitorName,
    this.contactNumber,
    this.visitDate,
    this.startTime,
    this.accessLocation,
    this.visitPurpose,
    this.approvalStatus,
    this.gatePassStatus,
    this.blockNumber,
    this.flatNumber,
    this.residentName,
    this.residentPhoneNumber,
    this.checkedIn,
    this.expiresAt,
  });

  factory GuardGatePassModel.fromJson(Map<String, dynamic> json) {
    final flat = json['flatId'] is Map
        ? Map<String, dynamic>.from(json['flatId'])
        : <String, dynamic>{};

    final owner = flat['ownerId'] is Map
        ? Map<String, dynamic>.from(flat['ownerId'])
        : <String, dynamic>{};

    return GuardGatePassModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      gatePassId: json['gatePassId']?.toString(),
      passcode: json['passcode']?.toString(),
      visitorType: json['visitorType']?.toString(),
      visitorName: json['visitorName']?.toString(),
      contactNumber: json['contactNumber']?.toString(),
      visitDate: json['visitDate']?.toString(),
      startTime: json['startTime']?.toString(),
      accessLocation: json['accessLocation']?.toString(),
      visitPurpose: json['visitPurpose']?.toString(),
      approvalStatus: json['approvalStatus']?.toString(),
      gatePassStatus: json['gatePassStatus']?.toString(),
      blockNumber: flat['blockNumber']?.toString(),
      flatNumber: flat['flatNumber']?.toString(),
      residentName: owner['name']?.toString(),
      residentPhoneNumber: owner['mobileNumber']?.toString(),
      checkedIn: json['checkedIn'] as bool?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString())
          : null,
    );
  }

  String get destination =>
      'Block ${blockNumber ?? '-'} · Flat ${flatNumber ?? '-'}';
}
