import 'package:dio/dio.dart';

import '../../error/exceptions.dart';
import '../api_endpoints.dart';

/// Concurrency-safe Dio [QueuedInterceptor] that attaches the current access
/// token, refreshes once on a `401` response, retries the failed request, and
/// invokes [onSessionExpired] if refresh fails.
class TokenRefreshInterceptor extends QueuedInterceptor {
  static const String skipAuthExtraKey = 'skipAuth';
  static const String _retriedExtraKey = 'retriedAfterRefresh';

  static const Set<String> _nonRefreshableCodes = {
    'INVALID_CREDENTIALS',
    'WRONG_PASSWORD',
    'INVALID_RECOVERY_CODE',
    'INVALID_JOIN_CODE',
  };

  final Dio _dio;
  final Dio _refreshDio;
  final Future<String?> Function() _readAccessToken;
  final Future<String?> Function() _readRefreshToken;
  final Future<String?> Function() _readDeviceId;
  final Future<void> Function(String accessToken, String refreshToken)
  _saveTokens;
  final Future<void> Function() _onSessionExpired;

  TokenRefreshInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._readAccessToken,
    required this._readRefreshToken,
    required this._readDeviceId,
    required this._saveTokens,
    required this._onSessionExpired,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthExtraKey] != true) {
      try {
        final token = await _readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (_) {
        // Proceed unauthenticated if secure storage is unavailable.
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;

    if (statusCode != 401 ||
        options.extra[skipAuthExtraKey] == true ||
        options.extra[_retriedExtraKey] == true) {
      return handler.next(err);
    }

    final body = err.response?.data;
    final serverCode = body is Map ? body['code'] as String? : null;
    if (serverCode != null && _nonRefreshableCodes.contains(serverCode)) {
      return handler.next(err);
    }

    // Because this is a QueuedInterceptor, an earlier parallel 401 may have
    // already rotated the token. Reuse the fresher token instead of refreshing twice.
    final sentAuth = options.headers['Authorization'] as String?;
    final sentToken = sentAuth != null && sentAuth.startsWith('Bearer ')
        ? sentAuth.substring(7).trim()
        : null;
    final currentAccess = await _readAccessToken();
    if (currentAccess != null &&
        currentAccess.isNotEmpty &&
        currentAccess != sentToken) {
      return _retryWithToken(options, currentAccess, handler);
    }

    final refreshToken = await _readRefreshToken();
    final deviceId = await _readDeviceId();
    if (refreshToken == null ||
        refreshToken.isEmpty ||
        deviceId == null ||
        deviceId.isEmpty) {
      await _onSessionExpired();
      return handler.reject(_expiredException(err));
    }

    try {
      final res = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken, 'deviceId': deviceId},
      );
      final data = res.data;
      final newAccess = data?['accessToken'] as String?;
      final newRefresh = data?['refreshToken'] as String?;
      if (newAccess == null ||
          newAccess.isEmpty ||
          newRefresh == null ||
          newRefresh.isEmpty) {
        await _onSessionExpired();
        return handler.reject(_expiredException(err));
      }
      await _saveTokens(newAccess, newRefresh);
      return _retryWithToken(options, newAccess, handler);
    } catch (_) {
      await _onSessionExpired();
      return handler.reject(_expiredException(err));
    }
  }

  Future<void> _retryWithToken(
    RequestOptions options,
    String accessToken,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      options.headers['Authorization'] = 'Bearer $accessToken';
      options.extra[_retriedExtraKey] = true;
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryErr) {
      if (retryErr.response?.statusCode == 401) {
        await _onSessionExpired();
        handler.reject(_expiredException(retryErr));
      } else {
        handler.next(retryErr);
      }
    }
  }

  DioException _expiredException(DioException original) {
    return DioException(
      requestOptions: original.requestOptions,
      response: original.response,
      type: original.type,
      error: const ServerException(
        message: "You've been signed out. Sign in again to keep backing up.",
        code: 'SESSION_EXPIRED',
        statusCode: 401,
      ),
    );
  }
}
