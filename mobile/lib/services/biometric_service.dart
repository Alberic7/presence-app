import 'package:local_auth/local_auth.dart';
import '../core/exceptions.dart';

/// Vérification locale : empreinte, visage ou code du téléphone.
class BiometricService {
  final LocalAuthentication _localAuth;

  BiometricService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  /// Lève une [AppException] si l'identité n'est pas confirmée.
  Future<void> authenticate() async {
    const annulee = AppException(
      'Vérification annulée. Aucun pointage n’a été envoyé.',
    );
    const sansVerrouillage = AppException(
      'Ton téléphone n’a aucun verrouillage. Ajoute une empreinte ou un code '
      'dans les paramètres.',
    );

    if (!await _localAuth.isDeviceSupported()) throw sansVerrouillage;

    try {
      final confirmee = await _localAuth.authenticate(
        localizedReason: 'Confirme ton identité pour valider ta présence.',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      if (!confirmee) throw annulee;
    } on LocalAuthException catch (e) {
      throw switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet => sansVerrouillage,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => const AppException(
            'Trop d’essais. Déverrouille ton téléphone puis réessaie.',
          ),
        _ => annulee,
      };
    }
  }
}
