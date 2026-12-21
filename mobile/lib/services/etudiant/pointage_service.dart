import 'package:geolocator/geolocator.dart';
import '../../core/api_client.dart';
import 'biometric_service.dart';
import 'device_service.dart';
import 'location_service.dart';

class PointageService {
  final ApiClient _apiClient;
  final LocationService _locationService;
  final BiometricService _biometricService;
  final DeviceService _deviceService;

  PointageService({
    ApiClient? apiClient,
    LocationService? locationService,
    BiometricService? biometricService,
    DeviceService? deviceService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _locationService = locationService ?? LocationService(),
        _biometricService = biometricService ?? BiometricService(),
        _deviceService = deviceService ?? DeviceService();

  Future<Map<String, dynamic>> pointer({
    required dynamic seanceId,
    required String qr,
  }) async {
    if (qr.trim().isEmpty) {
      throw Exception('Le code QR est vide.');
    }

    if (seanceId == null) {
      throw Exception('La seance est introuvable.');
    }

    await _deviceService.registerDevice();

    final Position position =
        await _locationService.getCurrentPosition();

    final deviceIdentifier =
        await _deviceService.getDeviceIdentifier();

    final authenticated = await _biometricService.authenticate();

    if (!authenticated) {
      throw Exception(
        'Verification annulee. Aucun pointage n a ete envoye.',
      );
    }

    return _apiClient.post(
      '/seances/$seanceId/pointer',
      body: {
        'qr': qr,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'precision': position.accuracy,
      },
      extraHeaders: {
        'X-Appareil-Id': deviceIdentifier,
      },
    );
  }
}