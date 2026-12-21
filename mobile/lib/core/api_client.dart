import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_constants.dart';
import 'secure_storage_service.dart';

class ApiClient {
  final SecureStorageService _storage;
  final http.Client _client;
  ApiClient({
    SecureStorageService? storage,
    http.Client? client,
  })  : _storage = storage ?? SecureStorageService(),
        _client = client ?? http.Client();
  Future<Map<String, dynamic>> get(
    String endpoint, {
    String? token,
  }) async {
    return _send('GET', endpoint, token: token);
  }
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
      if (method == 'GET') {
        response = await _client
            .get(uri, headers: headers)
            .timeout(AppConstants.receiveTimeout);
      } else {
        response = await _client
            .post(
              uri,
              headers: headers,
              body: jsonEncode(body ?? {}),
            )
            .timeout(AppConstants.receiveTimeout);
      }
    } catch (e) {
      throw Exception('Impossible de contacter le serveur : $e');
    }
    final dynamic decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body);
    final data = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'data': decoded};
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    final message = data['message']?.toString() ??
        'Erreur serveur (${response.statusCode})';
    throw ApiException(
      message: message,
      statusCode: response.statusCode,
      data: data,
    );
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic> data;
  const ApiException({
    required this.message,
    required this.statusCode,
    required this.data,
  });
  @override
  String toString() => message;
}