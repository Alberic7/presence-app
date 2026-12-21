import '../core/api_client.dart';
import '../core/app_constants.dart';
import '../core/secure_storage_service.dart';

class AuthService {
  final ApiClient _apiClient;
  final SecureStorageService _storage;
  AuthService({
    ApiClient? apiClient,
    SecureStorageService? storage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _storage = storage ?? SecureStorageService();
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      AppConstants.loginEndpoint,
      body: {
        'email': email,
        'password': password,
      },
    );
    final token = response['token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('Le serveur n’a pas fourni de jeton de connexion.');
    }
    await _storage.savePendingToken(token);
    return response;
  }
  Future<void> sendOtp() async {
    final token = await _storage.getPendingToken();
    if (token == null) {
      throw Exception('Aucune connexion en attente.');
    }
    await _apiClient.post(
      AppConstants.otpSendEndpoint,
      token: token,
    );
  }
  Future<Map<String, dynamic>> verifyOtp(String code) async {
    final pendingToken = await _storage.getPendingToken();
    if (pendingToken == null) {
      throw Exception('La session de vérification a expiré.');
    }
    final response = await _apiClient.post(
      AppConstants.otpVerifyEndpoint,
      body: {'code': code},
      token: pendingToken,
    );
    final token = response['token']?.toString();
    if (token == null || token.isEmpty) {
      throw Exception('Le serveur n’a pas fourni le jeton final.');
    }
    await _storage.saveToken(token);
    await _storage.clearPendingToken();
    return response;
  }
  Future<void> logout() async {
    final token = await _storage.getToken();
    if (token != null) {
      try {
        await _apiClient.post(
          AppConstants.logoutEndpoint,
          token: token,
        );
      } finally {
        await _storage.clearAll();
      }
    } else {
      await _storage.clearAll();
    }
  }
  Future<bool> isAuthenticated() async {
    return await _storage.getToken() != null;
  }
}