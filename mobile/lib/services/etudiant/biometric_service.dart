import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _localAuth;

  BiometricService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  Future<bool> isDeviceSupported() async {
    return _localAuth.isDeviceSupported();
  }

  Future<bool> canAuthenticate() async {
    final supported = await _localAuth.isDeviceSupported();
    final available = await _localAuth.canCheckBiometrics;
    return supported || available;
  }

  Future<bool> authenticate() async {
    final available = await canAuthenticate();

    if (!available) {
      throw Exception(
        'Aucune methode de verification locale n est disponible.',
      );
    }

    return _localAuth.authenticate(
      localizedReason: 'Confirme ton identite pour valider ta presence.',
      biometricOnly: false,
      persistAcrossBackgrounding: true,
    );
  }

  Future<void> stopAuthentication() async {
    await _localAuth.stopAuthentication();
  }
}