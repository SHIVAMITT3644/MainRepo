
class AnnouncementResponse {
  bool? success;
  int? count;
  List<Announcement>? data;

  AnnouncementResponse({
    this.success,
    this.count,
    this.data,
  });

  factory AnnouncementResponse.fromJson(Map<String, dynamic> json) {
    return AnnouncementResponse(
      success: json['success'],
      count: json['count'],
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (item) => Announcement.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }
}

class Announcement {
  String? id;
  String? societyId;
  String? title;
  String? content;
  String? status;
  String? priority;
  String? createdBy;
  DateTime? createdAt;
  DateTime? updatedAt;

  Announcement({
    this.id,
    this.societyId,
    this.title,
    this.content,
    this.status,
    this.priority,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['_id']?.toString(),
      societyId: json['societyId']?.toString(),
      title: json['title'],
      content: json['content'],
      status: json['status'],
      priority: json['priority'],
      createdBy: json['createdBy']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
    );
  }
}
