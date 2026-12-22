import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../core/exceptions.dart';

class LocationService {
  /// Au-delà, le serveur refuse le pointage.
  static const double precisionMax = 50;

  Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppException('Active la localisation de ton téléphone.');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const AppException(
        'L’autorisation de localisation a été refusée.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const AppException(
        'La localisation est bloquée. Autorise-la dans les paramètres.',
      );
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      throw const AppException(
        'Position introuvable. Approche-toi d’une fenêtre et réessaie.',
      );
    }

    if (position.accuracy > precisionMax) {
      throw AppException(
        'Position trop imprécise (${position.accuracy.round()} m). '
        'Approche-toi d’une fenêtre et réessaie.',
      );
    }

    return position;
  }
}
