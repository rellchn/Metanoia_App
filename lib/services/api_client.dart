import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'session_manager.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final int? status;
  final String message;
  final Map<String, List<String>> fieldErrors;
  final Map<String, dynamic>? body;

  const ApiException({
    this.status,
    required this.message,
    this.fieldErrors = const {},
    this.body,
  });

  String? firstErrorFor(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  String get displayMessage {
    for (final errors in fieldErrors.values) {
      if (errors.isNotEmpty) return errors.first;
    }
    return message;
  }

  @override
  String toString() => 'ApiException($status): $displayMessage';
}

class ApiClient {
  static const Duration defaultTimeout = Duration(seconds: 20);

  final http.Client _client;
  final TokenStorage _tokenStorage;
  final String _baseUrl;
  final bool _isRelease;
  final bool _allowHttp;
  final VoidCallback? onUnauthorized;

  static VoidCallback? onUnauthorizedHandler;

  ApiClient({
    http.Client? client,
    TokenStorage? tokenStorage,
    String? baseUrl,
    bool? isRelease,
    bool? allowHttp,
    this.onUnauthorized,
  }) : _client = client ?? http.Client(),
       _tokenStorage = tokenStorage ?? TokenStorage.instance,
       _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), ''),
       _isRelease = isRelease ?? kReleaseMode,
       _allowHttp = allowHttp ?? ApiConfig.allowHttp;

  static final ApiClient instance = ApiClient();

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      body: body,
      requiresAuth: requiresAuth,
    );
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Future<Map<String, dynamic>> _send({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
    required bool requiresAuth,
  }) async {
    final configError = ApiConfig.validateBaseUrl(
      _baseUrl,
      isRelease: _isRelease,
      allowHttpInRelease: _allowHttp,
    );
    if (configError != null) {
      throw ApiException(message: configError);
    }

    final uri = _buildUri(path, queryParameters);
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (requiresAuth) {
      final token = await _tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    late http.Response response;
    try {
      final encodedBody = body == null ? null : jsonEncode(body);
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(defaultTimeout);
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: encodedBody)
              .timeout(defaultTimeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: encodedBody)
              .timeout(defaultTimeout);
          break;
        default:
          throw ApiException(message: 'Metode HTTP tidak didukung: $method');
      }
    } on TimeoutException {
      throw const ApiException(message: 'Tidak dapat terhubung ke server.');
    } catch (_) {
      throw const ApiException(message: 'Tidak dapat terhubung ke server.');
    }

    final parsedBody = _decodeBody(response.body);
    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      return parsedBody;
    }

    if (statusCode == 401 && requiresAuth) {
      await Session.clear(tokenStorage: _tokenStorage);
      (onUnauthorized ?? onUnauthorizedHandler)?.call();
      throw ApiException(
        status: 401,
        message: _extractMessage(
          parsedBody,
          fallback: 'Sesi telah berakhir. Silakan masuk kembali.',
        ),
        body: parsedBody,
      );
    }

    if (statusCode == 422) {
      final fieldErrors = _extractFieldErrors(parsedBody);
      throw ApiException(
        status: 422,
        message: _extractMessage(
          parsedBody,
          fallback: 'Data yang dikirim tidak valid.',
        ),
        fieldErrors: fieldErrors,
        body: parsedBody,
      );
    }

    if (statusCode == 404) {
      throw ApiException(
        status: 404,
        message: _extractMessage(
          parsedBody,
          fallback: 'Data atau layanan tidak ditemukan (404).',
        ),
        body: parsedBody,
      );
    }

    if (statusCode >= 500) {
      throw ApiException(
        status: statusCode,
        message: _extractMessage(
          parsedBody,
          fallback: 'Terjadi gangguan pada server ($statusCode).',
        ),
        body: parsedBody,
      );
    }

    throw ApiException(
      status: statusCode,
      message: _extractMessage(
        parsedBody,
        fallback: 'Permintaan gagal ($statusCode).',
      ),
      fieldErrors: _extractFieldErrors(parsedBody),
      body: parsedBody,
    );
  }

  Map<String, dynamic> _decodeBody(String rawBody) {
    if (rawBody.trim().isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is List) {
        return <String, dynamic>{'data': decoded};
      }
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String _extractMessage(
    Map<String, dynamic> body, {
    required String fallback,
  }) {
    final msg = body['message'];
    if (msg is String && msg.trim().isNotEmpty) {
      return msg.trim();
    }
    return fallback;
  }

  Map<String, List<String>> _extractFieldErrors(Map<String, dynamic> body) {
    final rawErrors = body['errors'];
    if (rawErrors is! Map) return const {};

    final result = <String, List<String>>{};
    rawErrors.forEach((key, value) {
      final field = key.toString();
      if (value is List) {
        final messages = value
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (messages.isNotEmpty) {
          result[field] = messages;
        }
      } else if (value != null) {
        final msg = value.toString().trim();
        if (msg.isNotEmpty) {
          result[field] = [msg];
        }
      }
    });
    return result;
  }
}
