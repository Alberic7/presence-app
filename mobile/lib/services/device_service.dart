import 'dart:math';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../core/secure_storage.dart';

class DeviceService {
  final ApiClient _apiClient;
  final SecureStorage _storage;

  DeviceService({ApiClient? apiClient, SecureStorage? storage})
      : _apiClient = apiClient ?? ApiClient(),
        _storage = storage ?? SecureStorage();

  /// Identifiant aléatoire créé au premier lancement, puis gardé dans le
  /// stockage chiffré, même après une déconnexion.
  Future<String> getDeviceIdentifier() async {
    final existant = await _storage.getDeviceIdentifier();
    if (existant != null && existant.isNotEmpty) return existant;

    final random = Random.secure();
    final identifiant = List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();

    await _storage.saveDeviceIdentifier(identifiant);
    return identifiant;
  }

  /// Lie le téléphone au compte. Peut être refait sans effet ; un 403 signifie
  /// que le compte ou le téléphone est déjà lié ailleurs.
  Future<void> registerDevice() async {
    await _apiClient.post(
      AppConstants.appareilsEndpoint,
      body: {'identifiant': await getDeviceIdentifier()},
    );
  }
}
