import '../../../../modules/domestic_staff/model/domestic_staff_model.dart';
import '../../../../modules/flat/model/flat_model.dart';

class GuardAttendanceModel {
  final String? id;
  final FlatModel? flat;
  final DomesticStaffModel? staff;
  final DateTime? entryTime;
  final DateTime? exitTime;
  final bool? markedIn;
  final bool? markedOut;

  GuardAttendanceModel({
    this.id,
    this.flat,
    this.staff,
    this.entryTime,
    this.exitTime,
    this.markedIn,
    this.markedOut,
  });

  factory GuardAttendanceModel.fromJson(
    Map<String, dynamic> json, {
    FlatModel? fallbackFlat,
    DomesticStaffModel? fallbackStaff,
  }) {
    final flatData = json['flatId'];
    final staffData = json['staffId'];

    return GuardAttendanceModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      flat: flatData is Map
          ? FlatModel.fromJson(Map<String, dynamic>.from(flatData))
          : fallbackFlat,
      staff: staffData is Map
          ? DomesticStaffModel.fromJson(Map<String, dynamic>.from(staffData))
          : fallbackStaff,
      entryTime: json['entryTime'] != null
          ? DateTime.tryParse(json['entryTime'].toString())
          : null,
      exitTime: json['exitTime'] != null
          ? DateTime.tryParse(json['exitTime'].toString())
          : null,
      markedIn: json['markedIn'] as bool?,
      markedOut: json['markedOut'] as bool?,
    );
  }

  GuardAttendanceModel copyWith({DateTime? exitTime, bool? markedOut}) {
    return GuardAttendanceModel(
      id: id,
      flat: flat,
      staff: staff,
      entryTime: entryTime,
      exitTime: exitTime ?? this.exitTime,
      markedIn: markedIn,
      markedOut: markedOut ?? this.markedOut,
    );
  }
}
