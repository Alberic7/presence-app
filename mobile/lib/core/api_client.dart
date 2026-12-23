import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'constants.dart';
import 'exceptions.dart';
import 'secure_storage.dart';
import 'session.dart';

export 'exceptions.dart';

class ApiClient {
  static const String _horsLigne =
      'Impossible de joindre le serveur. Vérifie ta connexion.';

  final SecureStorage _storage;
  final http.Client _client;

  ApiClient({
    SecureStorage? storage,
    http.Client? client,
  })  : _storage = storage ?? SecureStorage(),
        _client = client ?? http.Client();

  Future<Map<String, dynamic>> get(
    String endpoint, {
    String? token,
  }) async {
    return _send('GET', endpoint, token: token);
  }

  /// Pour les routes qui renvoient une liste.
  Future<List<Map<String, dynamic>>> getListe(String endpoint) async =>
      ((await get(endpoint))['data'] as List).cast<Map<String, dynamic>>();

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    return _send(
      'POST',
      endpoint,
      body: body,
      token: token,
      extraHeaders: extraHeaders,
    );
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    return _send(
      'PUT',
      endpoint,
      body: body,
      token: token,
      extraHeaders: extraHeaders,
    );
  }

  Future<Map<String, dynamic>> delete(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    return _send(
      'DELETE',
      endpoint,
      body: body,
      token: token,
      extraHeaders: extraHeaders,
    );
  }

  Future<Uint8List> getBytes(
    String endpoint, {
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}$endpoint');
    final savedToken = token ?? await _storage.getToken();

    final headers = <String, String>{
      'Accept': '*/*',
      if (savedToken != null) 'Authorization': 'Bearer $savedToken',
      ...?extraHeaders,
    };

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(AppConstants.receiveTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.bodyBytes;
      }

      final data = _decodeResponse(response);
      throw await _erreur(endpoint, response.statusCode, data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw const AppException(_horsLigne);
    }
  }

  Future<Map<String, dynamic>> postFichier(
    String endpoint, {
    required String nom,
    required Uint8List contenu,
    String fieldName = 'fichier',
    Map<String, String>? fields,
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}$endpoint');
    final savedToken = token ?? await _storage.getToken();

    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      if (savedToken != null) 'Authorization': 'Bearer $savedToken',
      ...?extraHeaders,
    });

    if (fields != null) {
      request.fields.addAll(fields);
    }

    request.files.add(
      http.MultipartFile.fromBytes(fieldName, contenu, filename: nom),
    );

    try {
      final streamedResponse = await _client
          .send(request)
          .timeout(AppConstants.receiveTimeout);

      final response = await http.Response.fromStream(streamedResponse);
      final data = _decodeResponse(response);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      throw await _erreur(endpoint, response.statusCode, data);
    } catch (e) {
      if (e is AppException) rethrow;
      throw const AppException(_horsLigne);
    }
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}$endpoint');
    final savedToken = token ?? await _storage.getToken();

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (savedToken != null) 'Authorization': 'Bearer $savedToken',
      ...?extraHeaders,
    };

    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(AppConstants.receiveTimeout);
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(AppConstants.receiveTimeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(AppConstants.receiveTimeout);
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(AppConstants.receiveTimeout);
          break;
        default:
          throw ArgumentError('Méthode HTTP non prise en charge : $method');
      }
    } catch (e) {
      throw const AppException(_horsLigne);
    }

    final data = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw await _erreur(endpoint, response.statusCode, data);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.body.isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return <String, dynamic>{'data': decoded};
    } catch (_) {
      return <String, dynamic>{}; // page HTML ou texte : rien à afficher
    }
  }

  /// Prépare l'erreur à afficher. Un jeton refusé ferme aussi la session,
  /// ce qui ramène à la page de connexion.
  Future<ApiException> _erreur(
    String endpoint,
    int statut,
    Map<String, dynamic> data,
  ) async {
    if (statut == 401 && endpoint != AppConstants.loginEndpoint) {
      await _storage.clearTokens();
      session.fermer();
    }

    return ApiException(
      message: _message(endpoint, statut, data),
      statusCode: statut,
      data: data,
    );
  }

  /// Nos messages sont en français et s'affichent tels quels. Ceux de Laravel
  /// sont en anglais : on les remplace.
  String _message(String endpoint, int statut, Map<String, dynamic> data) {
    if (statut == 401 && endpoint != AppConstants.loginEndpoint) {
      return 'Ta session a expiré. Reconnecte-toi.';
    }
    if (statut == 422 && data['errors'] != null) {
      return 'Certains champs sont mal remplis.';
    }
    if (statut == 404) return 'Élément introuvable.';
    if (statut >= 500) return 'Le serveur a rencontré une erreur. Réessaie.';

    final message = data['message']?.toString() ?? '';
    return switch (message) {
      'Too Many Attempts.' => 'Trop de requêtes. Attends une minute.',
      'This action is unauthorized.' ||
      'Forbidden' => 'Action non autorisée pour ce compte.',
      '' => 'Erreur du serveur ($statut).',
      _ => message,
    };
  }
}
