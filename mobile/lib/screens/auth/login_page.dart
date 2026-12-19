
import '../core/api_client.dart';
import '../core/api_constants.dart';
import '../core/secure_storage_service.dart';

class AuthService {
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  AuthService({
    required ApiClient apiClient,
    SecureStorageService? storage,
  }) : _apiClient = apiClient,
       _storage = storage ?? SecureStorageService();

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      body: {
        'email': email,
        'password': password,
      },
    );

    final token = response['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Le serveur n’a pas fourni de token.');
    }

    await _storage.saveToken(token);

    return response;
  }

  Future<Map<String, dynamic>> verifyOtp(String code) async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Aucun token de connexion disponible.');
    }

    final response = await _apiClient.post(
      ApiConstants.otpVerify,
      body: {'code': code},
      token: token,
    );

    final newToken = response['token']?.toString();

    if (newToken == null || newToken.isEmpty) {
      throw Exception('Le serveur n’a pas fourni le nouveau token.');
    }

    await _storage.saveToken(newToken);

    return response;
  }

  Future<Map<String, dynamic>> sendOtp() async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Aucun token de connexion disponible.');
    }

    return await _apiClient.post(
      ApiConstants.otpSend,
      token: token,
    );
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Utilisateur non connecté.');
    }

    return await _apiClient.get(
      ApiConstants.me,
      token: token,
    );
  }

  Future<void> logout() async {
    final token = await _storage.getToken();

    if (token != null && token.isNotEmpty) {
      await _apiClient.post(
        ApiConstants.logout,
        token: token,
      );
    }

    await _storage.deleteToken();
  }

  Future<bool> isAuthenticated() async {
    return await _storage.hasToken();
  }
}
