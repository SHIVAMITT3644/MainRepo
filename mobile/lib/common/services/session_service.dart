
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../modules/auth/model/login_model.dart';

class SessionService extends GetxService {
  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  static const String _tokenKey = 'access_token';
  static const String _userKey = 'current_user';

  final Rxn<LoginUser> currentUser = Rxn<LoginUser>();

  final RxnString accessToken = RxnString();

  bool get isLoggedIn =>
      accessToken.value != null &&
      accessToken.value!.isNotEmpty;

  String? get userId => currentUser.value?.id;

  String? get userRole => currentUser.value?.role;

  String? get societyId => currentUser.value?.societyId;

  // Save session securely
  Future<void> saveSession(LoginData data) async {
    final user = data.user;
    final token = data.accessToken;

    if (user == null || token == null || token.isEmpty) {
      throw Exception('Invalid session data.');
    }

    final userJson = {
      '_id': user.id,
      'name': user.name,
      'email': user.email,
      'mobileNumber': user.mobileNumber,
      'role': user.role,
      'societyId': user.societyId,
      'employeeId': user.employeeId,
      'shiftTime': user.shiftTime,
      'experienceYears': user.experienceYears,
      'address': user.address,
      'isActive': user.isActive,
      'joinedAt': user.joinedAt?.toIso8601String(),
      'createdAt': user.createdAt?.toIso8601String(),
      'updatedAt': user.updatedAt?.toIso8601String(),
    };

    await _storage.write(
      key: _tokenKey,
      value: token,
    );

    await _storage.write(
      key: _userKey,
      value: jsonEncode(userJson),
    );

    currentUser.value = user;
    accessToken.value = token;
  }

  // Restore session from secure storage
  Future<void> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);
    final userData = await _storage.read(key: _userKey);

    if (token == null || token.isEmpty ||
        userData == null || userData.isEmpty) {
      await clearSession();
      return;
    }

    try {
      final Map<String, dynamic> userJson =
          Map<String, dynamic>.from(jsonDecode(userData));

      currentUser.value = LoginUser.fromJson(userJson);
      accessToken.value = token;
    } catch (e) {
      await clearSession();
    }
  }

  // Clear session
  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);

    currentUser.value = null;
    accessToken.value = null;
  }
}
