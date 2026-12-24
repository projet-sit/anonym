/// Client HTTP configuré avec Dio (intercepteurs auth, refresh automatique, logs)
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:anonym_mobile/core/constants/app_constants.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  final Dio dio;
  final Dio _refreshDio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  Future<String?>? _refreshInFlight;

  ApiClient._internal()
      : dio = Dio(BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )),
        _refreshDio = Dio(BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )) {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          final status = error.response?.statusCode;
          final requestPath = error.requestOptions.path;
          final isAuthCall = requestPath.startsWith('/auth/login') ||
              requestPath.startsWith('/auth/register') ||
              requestPath.startsWith('/auth/refresh') ||
              requestPath.startsWith('/auth/logout');
          final alreadyRetried = error.requestOptions.extra['retried'] == true;

          if (status == 401 && !isAuthCall && !alreadyRetried) {
            final newAccess = await _refreshAccessToken();
            if (newAccess != null) {
              try {
                final options = error.requestOptions;
                options.extra['retried'] = true;
                options.headers['Authorization'] = 'Bearer $newAccess';
                final response = await dio.fetch(options);
                return handler.resolve(response);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }
          return handler.reject(error);
        },
      ),
    );

    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        requestHeader: false,
        responseHeader: false,
        logPrint: (obj) {
          // Journalisation compacte (sans données sensibles de token)
          final text = obj.toString();
          if (text.contains('accessToken') || text.contains('refreshToken')) {
            return;
          }
          // ignore: avoid_print
          print(text.length > 600 ? '${text.substring(0, 600)}…' : text);
        },
      ),
    );
  }

  /// Tente un rafraîchissement unique (mutualisé) du token d'accès.
  Future<String?> _refreshAccessToken() async {
    _refreshInFlight ??= _doRefresh();
    try {
      return await _refreshInFlight;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<String?> _doRefresh() async {
    final refreshToken = await _storage.read(key: 'refresh_token');
    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }
    try {
      final response = await _refreshDio.post('/auth/refresh', data: {
        'refreshToken': refreshToken,
      });
      final newAccess = response.data['accessToken'] as String?;
      final newRefresh = response.data['refreshToken'] as String?;
      if (newAccess == null || newRefresh == null) {
        return null;
      }
      await saveTokens(accessToken: newAccess, refreshToken: newRefresh);
      return newAccess;
    } catch (_) {
      await clearTokens();
      return null;
    }
  }

  Future<String?> getAccessToken() => _storage.read(key: 'access_token');
  Future<String?> getRefreshToken() => _storage.read(key: 'refresh_token');

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  /// Extrait un message d'erreur lisible depuis une exception Dio.
  static String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final details = data['details'];
        if (details is List && details.isNotEmpty) {
          final first = details.first;
          if (first is String && first.contains(': ')) {
            return first.substring(first.indexOf(': ') + 2);
          }
          if (first is String) return first;
        }
        final message = data['message'];
        if (message is String && message.isNotEmpty) return message;
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return 'Le serveur met trop de temps à répondre.';
        case DioExceptionType.connectionError:
          return 'Impossible de joindre le serveur (${AppConstants.baseUrl}).';
        default:
          break;
      }
      if (error.response?.statusCode != null) {
        return 'Erreur serveur (${error.response!.statusCode}).';
      }
      return 'Une erreur réseau est survenue.';
    }
    return error.toString();
  }
}
