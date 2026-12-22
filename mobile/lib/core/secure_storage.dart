import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Garde les jetons et l'identifiant du téléphone dans le stockage chiffré.
class SecureStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String _pendingTokenKey = 'pending_otp_token';
  static const String _deviceKey = 'device_identifier';

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> savePendingToken(String token) =>
      _storage.write(key: _pendingTokenKey, value: token);

  Future<String?> getPendingToken() => _storage.read(key: _pendingTokenKey);

  Future<void> saveDeviceIdentifier(String identifier) =>
      _storage.write(key: _deviceKey, value: identifier);

  Future<String?> getDeviceIdentifier() => _storage.read(key: _deviceKey);

  /// Efface les jetons, mais jamais l'identifiant du téléphone : le téléphone
  /// reste lié au compte après une déconnexion.
  Future<void> clearTokens() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _pendingTokenKey);
  }
}
