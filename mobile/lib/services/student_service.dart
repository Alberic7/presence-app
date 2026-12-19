
import '../core/api_client.dart';
import '../core/api_constants.dart';
import '../core/secure_storage_service.dart';

class StudentService {
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  StudentService({
    required ApiClient apiClient,
    SecureStorageService? storage,
  }) : _apiClient = apiClient,
       _storage = storage ?? SecureStorageService();

  Future<Map<String, dynamic>> getProfile() async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Aucun utilisateur connecté.');
    }

    return await _apiClient.get(
      ApiConstants.me,
      token: token,
    );
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final token = await _storage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Aucun utilisateur connecté.');
    }

    return await _apiClient.get(
      ApiConstants.dashboardEtudiant,
      token: token,
    );
  }
}
