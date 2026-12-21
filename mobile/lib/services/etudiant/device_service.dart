import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api_client.dart';
import '../../core/app_constants.dart';

class DeviceService {
  static const String _deviceKey = 'device_identifier';

  final ApiClient _apiClient;

  DeviceService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<String> getDeviceIdentifier() async {
    final preferences = await SharedPreferences.getInstance();
    String? identifier = preferences.getString(_deviceKey);

    if (identifier != null && identifier.isNotEmpty) {
      return identifier;
    }

    final random = Random.secure();
    final values = List<int>.generate(
      32,
      (_) => random.nextInt(256),
    );

    identifier = values
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();

    await preferences.setString(_deviceKey, identifier);
    return identifier;
  }

  Future<void> registerDevice() async {
    final identifier = await getDeviceIdentifier();

    await _apiClient.post(
      AppConstants.appareilsEndpoint,
      body: {'identifiant': identifier},
    );
  }
}