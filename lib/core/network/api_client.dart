import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

class ApiClient {
  late final Dio _dio;
  static ApiClient? _instance;

  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.dailylifeos.com/v1',
  );

  /// Validates that [url] uses encrypted `https://` transport (allowing
  /// loopback `localhost` / `127.0.0.1` / `::1` / Android Emulator `10.0.2.2`
  /// when [allowLocalhostHttp] is true, or an explicitly paired local server
  /// host passed via [pairedLanHost]).
  static bool isSecureEndpoint(
    String url, {
    bool allowLocalhostHttp = !kReleaseMode,
    String? pairedLanHost,
  }) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return false;
    }
    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();
    if (scheme == 'https') return true;
    if (scheme == 'http' && allowLocalhostHttp) {
      if (host == 'localhost' ||
          host == '127.0.0.1' ||
          host == '::1' ||
          host == '10.0.2.2') {
        return true;
      }
      if (pairedLanHost != null &&
          pairedLanHost.trim().isNotEmpty &&
          host == pairedLanHost.trim().toLowerCase()) {
        return true;
      }
    }
    return false;
  }

  ApiClient._internal(
    FlutterSecureStorage secureStorage, {
    VoidCallback? onUnauthorized,
    String? baseUrlOverride,
    String? pairedLanHost,
    Interceptor? authInterceptorOverride,
  }) {
    final baseUrl = baseUrlOverride ?? defaultBaseUrl;

    if (!isSecureEndpoint(baseUrl, pairedLanHost: pairedLanHost)) {
      throw ArgumentError.value(
        baseUrl,
        'baseUrl',
        'Insecure cleartext HTTP endpoint rejected. HTTPS is required.',
      );
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(
          milliseconds: AppConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: AppConstants.receiveTimeout,
        ),
        sendTimeout: const Duration(milliseconds: AppConstants.sendTimeout),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-Content-Type-Options': 'nosniff',
        },
      ),
    );

    _dio.interceptors.addAll([
      LoggingInterceptor(),
      authInterceptorOverride ?? AuthInterceptor(secureStorage),
      ErrorInterceptor(secureStorage, onUnauthorized: onUnauthorized),
    ]);
  }

  /// Creates an isolated client bound to a user-paired server [serverBaseUrl]
  /// (for example `http://10.0.2.2:8080/v1` or `http://192.168.1.5:8080/v1`
  /// in debug builds, or `https://...` in release builds).
  factory ApiClient.forServer(
    String serverBaseUrl, {
    required FlutterSecureStorage secureStorage,
    Interceptor? tokenRefreshInterceptor,
    VoidCallback? onUnauthorized,
    bool allowLocalHttp = !kReleaseMode,
  }) {
    final normalized = serverBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    final lanHost = allowLocalHttp && uri != null && uri.host.isNotEmpty
        ? uri.host
        : null;
    return ApiClient._internal(
      secureStorage,
      onUnauthorized: onUnauthorized,
      baseUrlOverride: normalized,
      pairedLanHost: lanHost,
      authInterceptorOverride: tokenRefreshInterceptor,
    );
  }

  factory ApiClient(
    FlutterSecureStorage secureStorage, {
    VoidCallback? onUnauthorized,
    String? baseUrlOverride,
    String? pairedLanHost,
  }) {
    if (baseUrlOverride != null) {
      return ApiClient._internal(
        secureStorage,
        onUnauthorized: onUnauthorized,
        baseUrlOverride: baseUrlOverride,
        pairedLanHost: pairedLanHost,
      );
    }
    _instance ??= ApiClient._internal(
      secureStorage,
      onUnauthorized: onUnauthorized,
    );
    return _instance!;
  }

  @visibleForTesting
  static void resetForTesting() {
    _instance = null;
  }

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
