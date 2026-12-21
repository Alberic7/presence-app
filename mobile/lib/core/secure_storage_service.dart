import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String _pendingTokenKey = 'pending_otp_token';
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }
  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }
  Future<void> savePendingToken(String token) async {
    await _storage.write(key: _pendingTokenKey, value: token);
  }
  Future<String?> getPendingToken() async {
    return _storage.read(key: _pendingTokenKey);
  }
  Future<void> clearPendingToken() async {
    await _storage.delete(key: _pendingTokenKey);
  }
  Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}