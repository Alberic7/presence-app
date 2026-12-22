import '../core/api_client.dart';
import '../core/constants.dart';
import '../core/secure_storage.dart';
import '../core/session.dart';
import '../models/user.dart';

/// Connexion, code e-mail et déconnexion. Chaque étape met à jour [session],
/// que le routeur écoute pour changer de page.
class AuthService {
  final ApiClient _apiClient;
  final SecureStorage _storage;

  AuthService({ApiClient? apiClient, SecureStorage? storage})
      : _apiClient = apiClient ?? ApiClient(),
        _storage = storage ?? SecureStorage();

  /// Au démarrage : retrouve l'utilisateur si un jeton est déjà enregistré.
  Future<void> restaurerSession() async {
    if (await _storage.getToken() == null) {
      session.fermer();
      return;
    }

    final response = await _apiClient.get(AppConstants.meEndpoint);
    session.ouvrir(User.fromJson(response));
  }

  /// Un étudiant doit ensuite saisir le code que /login vient de lui envoyer.
  /// Un enseignant ou un administrateur est connecté directement.
  Future<void> login({required String email, required String password}) async {
    final response = await _apiClient.post(
      AppConstants.loginEndpoint,
      body: {'email': email, 'password': password},
    );
    final token = response['token'] as String;

    if (response['otp_requis'] == true) {
      await _storage.savePendingToken(token);
      session.attendreCode();
      return;
    }

    await _storage.saveToken(token);
    session.ouvrir(_utilisateur(response));
  }

  /// Renvoie un code, au plus une fois par minute.
  Future<void> sendOtp() async {
    await _apiClient.post(
      AppConstants.otpSendEndpoint,
      token: await _jetonProvisoire(),
    );
  }

  Future<void> verifyOtp(String code) async {
    final response = await _apiClient.post(
      AppConstants.otpVerifyEndpoint,
      body: {'code': code},
      token: await _jetonProvisoire(),
    );

    // Le jeton final remplace le jeton provisoire.
    await _storage.clearTokens();
    await _storage.saveToken(response['token'] as String);
    session.ouvrir(_utilisateur(response));
  }

  /// Ferme la session même si le serveur est injoignable.
  Future<void> logout() async {
    try {
      final token =
          await _storage.getToken() ?? await _storage.getPendingToken();
      if (token != null) {
        await _apiClient
            .post(AppConstants.logoutEndpoint, token: token)
            .timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Le jeton est effacé du téléphone dans tous les cas.
    } finally {
      await _storage.clearTokens();
      session.fermer();
    }
  }

  Future<String> _jetonProvisoire() async {
    final token = await _storage.getPendingToken();
    if (token == null) {
      session.fermer();
      throw const AppException('La vérification a expiré. Reconnecte-toi.');
    }
    return token;
  }

  User _utilisateur(Map<String, dynamic> response) =>
      User.fromJson(response['user'] as Map<String, dynamic>);
}
