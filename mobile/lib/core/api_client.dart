
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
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
      throw ApiException(
        message: data['message']?.toString() ??
            'Erreur serveur (${response.statusCode})',
        statusCode: response.statusCode,
        data: data,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw Exception('Impossible de récupérer le fichier : $e');
    }
  }

  Future<Map<String, dynamic>> postFichier(
    String endpoint, {
    required File fichier,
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
      await http.MultipartFile.fromPath(fieldName, fichier.path),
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

      throw ApiException(
        message: data['message']?.toString() ??
            'Erreur serveur (${response.statusCode})',
        statusCode: response.statusCode,
        data: data,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw Exception('Impossible d envoyer le fichier : $e');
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
      throw Exception('Impossible de contacter le serveur : $e');
    }

    final data = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw ApiException(
      message: data['message']?.toString() ??
          'Erreur serveur (${response.statusCode})',
      statusCode: response.statusCode,
      data: data,
    );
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
      return <String, dynamic>{'message': response.body};
    }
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
