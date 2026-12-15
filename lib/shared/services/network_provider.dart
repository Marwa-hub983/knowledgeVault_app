import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:knowledge_vault_app/shared/config/api_config.dart';
import 'package:knowledge_vault_app/shared/services/api_client.dart'
    show ApiException, SseEvent;

export 'package:knowledge_vault_app/shared/services/api_client.dart'
    show ApiException, SseEvent;

/// Dio-based network layer with auth headers, 401 token refresh, retries,
/// optional GET response caching, multipart uploads, and SSE streaming.
class NetworkProvider {
  final Dio _dio;
  final String? devUser;
  final Future<String?> Function({bool forceRefresh})? tokenProvider;

  static final Map<String, Response<dynamic>> _cache = {};
  static Future<String?>? _refreshTokenFuture;

  static void resetRefresh() {
    _refreshTokenFuture = null;
  }

  static void clearCache() {
    _cache.clear();
  }

  NetworkProvider({
    Dio? dio,
    String? baseUrl,
    this.devUser,
    this.tokenProvider,
    bool enableRetry = true,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? ApiConfig.baseUrl,
                connectTimeout: ApiConfig.requestTimeout,
                receiveTimeout: ApiConfig.requestTimeout,
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    if (dio == null && kDebugMode && !kIsWeb) {
      _dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
          return client;
        },
      );
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          log('🚀 REQUEST [${options.method}] => ${options.uri}');
          if (options.data != null) {
            log('📦 DATA => ${options.data}');
          }

          if (options.extra['skipAuth'] == true ||
              options.extra['retry'] == true) {
            return handler.next(options);
          }

          final token = await _getFirebaseToken(forceRefresh: false);
          final effectiveDevUser = devUser ?? ApiConfig.devUser;

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else if (effectiveDevUser.isNotEmpty) {
            options.headers['x-dev-user'] = effectiveDevUser;
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          log('✅ RESPONSE => ${response.statusCode}');
          return handler.next(response);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;
          log('❌ STATUS => ${error.response?.statusCode}');

          if (request.extra['skipRefresh'] == true) {
            return handler.next(error);
          }

          if (error.response?.statusCode == 401 &&
              request.extra['retry'] != true) {
            request.extra['retry'] = true;
            log('🔄 TRYING FIREBASE TOKEN REFRESH');

            final newToken = await _refreshFirebaseToken();
            if (newToken != null && newToken.isNotEmpty) {
              log('✅ TOKEN REFRESH SUCCESS');
              request.headers['Authorization'] = 'Bearer $newToken';
              try {
                final response = await _dio.fetch(request);
                return handler.resolve(response);
              } catch (e) {
                log('❌ RETRY FAILED => $e');
              }
            }
          }

          return handler.next(error);
        },
      ),
    );

    if (enableRetry) {
      _dio.interceptors.add(
        RetryInterceptor(
          dio: _dio,
          retries: 3,
          logPrint: (msg) => log(msg),
          retryEvaluator: (error, attempt) {
            final statusCode = error.response?.statusCode;
            if (statusCode == 401) return false;
            if (statusCode != null && statusCode >= 400 && statusCode < 500) {
              return false;
            }
            return true;
          },
        ),
      );
    }
  }

  Dio get dio => _dio;

  Future<String?> _getFirebaseToken({required bool forceRefresh}) async {
    if (tokenProvider != null) {
      return tokenProvider!(forceRefresh: forceRefresh);
    }
    if (Firebase.apps.isEmpty) return null;
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken(forceRefresh);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _refreshFirebaseToken() {
    _refreshTokenFuture ??=
        _getFirebaseToken(forceRefresh: true).whenComplete(() {
      _refreshTokenFuture = null;
    });
    return _refreshTokenFuture!;
  }

  Future<Response<T>> request<T>(
    String method,
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    void Function(int, int)? onSendProgress,
    void Function(int, int)? onReceiveProgress,
    bool useCache = false,
  }) async {
    final cacheKey =
        '$method:$path:${jsonEncode(queryParameters ?? const {})}';
    if (useCache && method == 'GET' && _cache.containsKey(cacheKey)) {
      return _cache[cacheKey]! as Response<T>;
    }

    try {
      final response = await _dio.request<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: (options ?? Options()).copyWith(method: method),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      if (useCache && method == 'GET') {
        _cache[cacheKey] = response;
      }
      return response;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool useCache = false,
  }) async {
    final response = await request<dynamic>(
      'GET',
      path,
      queryParameters: queryParameters,
      options: options,
      useCache: useCache,
    );
    return response.data;
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final response = await request<dynamic>(
      'POST',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return response.data;
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final response = await request<dynamic>(
      'PUT',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return response.data;
  }

  Future<dynamic> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final response = await request<dynamic>(
      'DELETE',
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return response.data;
  }

  /// Sends a `multipart/form-data` POST request (e.g., `POST /documents`).
  Future<dynamic> uploadFile(
    String path, {
    required List<int> bytes,
    required String filename,
    String fileField = 'file',
    Map<String, dynamic>? fields,
    void Function(int, int)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      fileField: MultipartFile.fromBytes(bytes, filename: filename),
      ...?fields,
    });

    try {
      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
      );
      return response.data;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Sends a POST request and parses an SSE (`text/event-stream`) response.
  Stream<SseEvent> postSse(
    String path, {
    dynamic data,
  }) async* {
    late final Response<ResponseBody> response;
    try {
      response = await _dio.post<ResponseBody>(
        path,
        data: data,
        options: Options(
          responseType: ResponseType.stream,
          headers: const {'Accept': 'text/event-stream'},
        ),
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }

    final body = response.data;
    if (body == null) return;

    String currentEvent = 'message';
    final dataBuffer = StringBuffer();

    await for (final line in body.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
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

  ApiException _mapDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    final body = e.response?.data;
    String message = e.message ?? 'Network request failed';

    if (body is Map) {
      if (body['message'] is String) {
        message = body['message'] as String;
      } else if (body['error'] is String) {
        message = body['error'] as String;
      } else if (body['detail'] is String) {
        message = body['detail'] as String;
      }
    }
    return ApiException(message, statusCode: statusCode);
  }
}
