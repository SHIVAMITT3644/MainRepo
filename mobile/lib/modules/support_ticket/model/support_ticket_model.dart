class SupportTicketResponse {
  bool? success;
  int? count;
  List<SupportTicket>? data;

  SupportTicketResponse({this.success, this.count, this.data});

  factory SupportTicketResponse.fromJson(Map<String, dynamic> json) {
    return SupportTicketResponse(
      success: json['success'],
      count: json['count'],
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (item) => SupportTicket.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

class SupportTicket {
  String? id;
  String? ticketId;
  String? societyId;
  String? userId;
  String? flatId;
  String? blockNumber;
  String? flatNumber;
  String? bhkType;
  String? title;
  String? description;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  SupportTicket({
    this.id,
    this.ticketId,
    this.societyId,
    this.userId,
    this.flatId,
    this.blockNumber,
    this.flatNumber,
    this.bhkType,
    this.title,
    this.description,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final flatData = json['flatId'] is Map
        ? Map<String, dynamic>.from(json['flatId'])
        : <String, dynamic>{};

    return SupportTicket(
      id: json['_id']?.toString(),
      ticketId: json['ticketId']?.toString(),
      societyId: json['societyId']?.toString(),
      userId: json['userId'] is Map
          ? json['userId']['_id']?.toString()
          : json['userId']?.toString(),
      flatId: json['flatId'] is Map
          ? json['flatId']['_id']?.toString()
          : json['flatId']?.toString(),
      blockNumber: flatData['blockNumber']?.toString(),
      flatNumber: flatData['flatNumber']?.toString(),
      bhkType: flatData['bhkType']?.toString(),
      title: json['title']?.toString(),
      description: json['description']?.toString(),
      status: json['status']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    );
  }

  String get flatDisplayName =>
      'Block ${blockNumber ?? '-'} - Flat ${flatNumber ?? '-'}';
}
