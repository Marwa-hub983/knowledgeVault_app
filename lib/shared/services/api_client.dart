import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'package:knowledge_vault_app/shared/config/api_config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      statusCode != null ? 'ApiException($statusCode): $message' : message;
}

class SseEvent {
  final String event;
  final dynamic data;

  const SseEvent({required this.event, required this.data});
}

/// Lightweight HTTP client that attaches Firebase Auth ID tokens (or `x-dev-user`).
class ApiClient {
  final http.Client _client;
  final String? _baseUrlOverride;
  final Future<String?> Function()? tokenProvider;
  final String? devUser;

  ApiClient({
    http.Client? client,
    String? baseUrl,
    this.tokenProvider,
    this.devUser,
  })  : _client = client ?? http.Client(),
        _baseUrlOverride = baseUrl;

  String get baseUrl => _baseUrlOverride ?? ApiConfig.baseUrl;

  Future<String?> _getAuthToken() async {
    if (tokenProvider != null) {
      return tokenProvider!();
    }
    if (Firebase.apps.isEmpty) return null;
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, String>> _buildHeaders({
    bool includeJsonContentType = true,
    Map<String, String>? extra,
  }) async {
    final token = await _getAuthToken();
    final effectiveDevUser = devUser ?? ApiConfig.devUser;
    return {
      if (includeJsonContentType) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token'
      else if (effectiveDevUser.isNotEmpty)
        'x-dev-user': effectiveDevUser,
      ...?extra,
    };
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final normalizedBase =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final response = await _client
        .get(
          _uri(path, queryParameters),
          headers: await _buildHeaders(),
        )
        .timeout(ApiConfig.requestTimeout);
    return _decodeResponse(response);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
  }) async {
    final response = await _client
        .post(
          _uri(path),
          headers: await _buildHeaders(),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(ApiConfig.requestTimeout);
    return _decodeResponse(response);
  }

  Future<dynamic> delete(String path) async {
    final response = await _client
        .delete(
          _uri(path),
          headers: await _buildHeaders(),
        )
        .timeout(ApiConfig.requestTimeout);
    return _decodeResponse(response);
  }

  /// Sends a `multipart/form-data` POST request (e.g., `POST /documents`).
  Future<dynamic> postMultipart(
    String path, {
    required List<http.MultipartFile> files,
    Map<String, String>? fields,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    request.headers.addAll(
      await _buildHeaders(includeJsonContentType: false),
    );
    if (fields != null) {
      request.fields.addAll(fields);
    }
    request.files.addAll(files);

    final streamed = await _client.send(request).timeout(ApiConfig.requestTimeout);
    final response = await http.Response.fromStream(streamed);
    return _decodeResponse(response);
  }

  /// Sends a POST request and parses an SSE (`text/event-stream`) response.
  Stream<SseEvent> postSse(
    String path, {
    Object? body,
  }) async* {
    final request = http.Request('POST', _uri(path));
    request.headers.addAll(
      await _buildHeaders(
        extra: const {'Accept': 'text/event-stream'},
      ),
    );
    if (body != null) {
      request.body = jsonEncode(body);
    }

    final streamed = await _client.send(request).timeout(ApiConfig.requestTimeout);
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final response = await http.Response.fromStream(streamed);
      _decodeResponse(response); // throws ApiException
    }

    String currentEvent = 'message';
    final dataBuffer = StringBuffer();

    await for (final line
        in streamed.stream.transform(utf8.decoder).transform(const LineSplitter())) {
      if (line.isEmpty) {
        if (dataBuffer.isNotEmpty) {
          final rawData = dataBuffer.toString().trimRight();
          dynamic parsedData = rawData;
          try {
            parsedData = jsonDecode(rawData);
          } catch (_) {}
          yield SseEvent(event: currentEvent, data: parsedData);
          currentEvent = 'message';
          dataBuffer.clear();
        }
        continue;
      }
      if (line.startsWith('event:')) {
        currentEvent = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        if (dataBuffer.isNotEmpty) dataBuffer.writeln();
        dataBuffer.write(line.substring(5).trimLeft());
      }
    }

    if (dataBuffer.isNotEmpty) {
      final rawData = dataBuffer.toString().trimRight();
      dynamic parsedData = rawData;
      try {
        parsedData = jsonDecode(rawData);
      } catch (_) {}
      yield SseEvent(event: currentEvent, data: parsedData);
    }
  }

  dynamic _decodeResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    String message = 'Request failed with status ${response.statusCode}';
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['message'] is String) {
          message = decoded['message'] as String;
        } else if (decoded is Map && decoded['error'] is String) {
          message = decoded['error'] as String;
        } else if (decoded is Map && decoded['detail'] is String) {
          message = decoded['detail'] as String;
        }
      } catch (_) {}
    }
    throw ApiException(message, statusCode: response.statusCode);
  }
}
