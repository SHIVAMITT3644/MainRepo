
class LoginResponse {
  final bool? success;
  final String? message;
  final LoginData? data;

  LoginResponse({
    this.success,
    this.message,
    this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? LoginData.fromJson(json['data'])
          : null,
    );
  }
}

class LoginData {
  final LoginUser? user;
  final String? accessToken;

  LoginData({
    this.user,
    this.accessToken,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      user: json['user'] != null
          ? LoginUser.fromJson(json['user'])
          : null,
      accessToken: json['accessToken'],
    );
  }
}

class LoginUser {
  final String? id;
  final String? name;
  final String? email;
  final String? mobileNumber;
  final String? role;
  final String? societyId;
  final String? employeeId;
  final String? shiftTime;
  final int? experienceYears;
  final String? address;
  final bool? isActive;
  final DateTime? joinedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LoginUser({
    this.id,
    this.name,
    this.email,
    this.mobileNumber,
    this.role,
    this.societyId,
    this.employeeId,
    this.shiftTime,
    this.experienceYears,
    this.address,
    this.isActive,
    this.joinedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory LoginUser.fromJson(Map<String, dynamic> json) {
    return LoginUser(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      mobileNumber: json['mobileNumber'],
      role: json['role'],
      societyId: json['societyId'],
      employeeId: json['employeeId'],
      shiftTime: json['shiftTime'],
      experienceYears: json['experienceYears'],
      address: json['address'],
      isActive: json['isActive'],
      joinedAt: json['joinedAt'] != null
          ? DateTime.tryParse(json['joinedAt'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }
}
