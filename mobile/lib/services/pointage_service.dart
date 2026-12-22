import '../core/api_client.dart';
import 'biometric_service.dart';
import 'device_service.dart';
import 'location_service.dart';

enum EtapePointage { position, identite, envoi }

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

  /// Position, vérification locale, puis envoi. Rien n'est envoyé si une étape
  /// échoue. [qr] est le texte scanné, sans modification. Retourne l'heure
  /// enregistrée par le serveur.
  Future<DateTime> pointer({
    required int seanceId,
    required String qr,
    void Function(EtapePointage)? onEtape,
  }) async {
    onEtape?.call(EtapePointage.position);
    // Déjà fait après le code e-mail, mais cet appel a pu échouer.
    await _deviceService.registerDevice();
    final position = await _locationService.getCurrentPosition();

    onEtape?.call(EtapePointage.identite);
    await _biometricService.authenticate();

    onEtape?.call(EtapePointage.envoi);
    final response = await _apiClient.post(
      '/seances/$seanceId/pointer',
      body: {
        'qr': qr,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'precision': position.accuracy,
      },
      extraHeaders: {
        'X-Appareil-Id': await _deviceService.getDeviceIdentifier(),
      },
    );

    return DateTime.parse(response['pointee_a'] as String).toLocal();
  }
}
