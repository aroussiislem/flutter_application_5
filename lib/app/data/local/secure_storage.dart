import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

class SecureStorage {
  static final _storage = FlutterSecureStorage();
  static const _keyToken = 'jwt_token';
  static const _keyUser = 'current_user';

  static Future<void> saveToken(String? token) async {
    if (token == null) return;
    await _storage.write(key: _keyToken, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  static Future<void> saveUser(UserModel user) async {
    await _storage.write(key: _keyUser, value: jsonEncode(user.toJson()));
  }

  static Future<UserModel?> getUser() async {
    final jsonStr = await _storage.read(key: _keyUser);
    if (jsonStr == null) return null;
    try {
      final Map<String, dynamic> map = jsonDecode(jsonStr);
      return UserModel.fromJson(map);
    } catch (e) {
      return null;
    }
  }

  static Future<void> clearAll() async {
    try {
      // debug prints for troubleshooting
      debugPrint('SecureStorage: clearing keys');
      await _storage.delete(key: _keyToken);
      await _storage.delete(key: _keyUser);
      debugPrint('SecureStorage: cleared');
    } catch (e) {
      debugPrint('SecureStorage.clearAll error: $e');
      rethrow;
    }
  }
}