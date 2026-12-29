import 'dart:convert';
import 'dart:typed_data';

import 'package:daily_life_os/core/error/exceptions.dart';
import 'package:daily_life_os/core/network/api_endpoints.dart';
import 'package:daily_life_os/core/network/interceptors/token_refresh_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _ScriptedAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _ScriptedAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Object data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

void main() {
  group('TokenRefreshInterceptor', () {
    test(
      'deduplicates parallel 401 responses into a single refresh call and retries both requests',
      () async {
        var accessToken = 'expired-token';
        var refreshToken = 'refresh-1';
        var refreshCalls = 0;
        var expiredCallbacks = 0;

        final mainDio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8080/v1'));
        final refreshDio = Dio(
          BaseOptions(baseUrl: 'http://127.0.0.1:8080/v1'),
        );

        refreshDio.httpClientAdapter = _ScriptedAdapter((options) async {
          expect(options.path, ApiEndpoints.refreshToken);
          refreshCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return _jsonBody({
            'accessToken': 'fresh-token',
            'refreshToken': 'refresh-2',
          }, 200);
        });

        mainDio.httpClientAdapter = _ScriptedAdapter((options) async {
          if (options.headers['Authorization'] == 'Bearer fresh-token') {
            return _jsonBody({'ok': true, 'path': options.path}, 200);
          }
          return _jsonBody({
            'error': 'Invalid or expired access token',
            'code': 'UNAUTHORIZED',
          }, 401);
        });

        mainDio.interceptors.add(
          TokenRefreshInterceptor(
            dio: mainDio,
            refreshDio: refreshDio,
            readAccessToken: () async => accessToken,
            readRefreshToken: () async => refreshToken,
            readDeviceId: () async => 'dev-1',
            saveTokens: (a, r) async {
              accessToken = a;
              refreshToken = r;
            },
            onSessionExpired: () async => expiredCallbacks++,
          ),
        );

        final results = await Future.wait([
          mainDio.get<Map<String, dynamic>>('/users/me'),
          mainDio.get<Map<String, dynamic>>('/auth/sessions'),
        ]);

        expect(results[0].statusCode, 200);
        expect(results[1].statusCode, 200);
        expect(refreshCalls, 1);
        expect(expiredCallbacks, 0);
        expect(accessToken, 'fresh-token');
        expect(refreshToken, 'refresh-2');
      },
    );

    test(
      'calls onSessionExpired and returns plain message when refresh fails',
      () async {
        var expiredCallbacks = 0;
        final mainDio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8080/v1'));
        final refreshDio = Dio(
          BaseOptions(baseUrl: 'http://127.0.0.1:8080/v1'),
        );

        refreshDio.httpClientAdapter = _ScriptedAdapter(
          (_) async => _jsonBody({'error': 'Refresh revoked'}, 401),
        );
        mainDio.httpClientAdapter = _ScriptedAdapter(
          (_) async => _jsonBody({'code': 'SESSION_REVOKED'}, 401),
        );

        mainDio.interceptors.add(
          TokenRefreshInterceptor(
            dio: mainDio,
            refreshDio: refreshDio,
            readAccessToken: () async => 'revoked-token',
            readRefreshToken: () async => 'revoked-refresh',
            readDeviceId: () async => 'dev-1',
            saveTokens: (_, _) async {},
            onSessionExpired: () async => expiredCallbacks++,
          ),
        );

        await expectLater(
          () => mainDio.get<Map<String, dynamic>>('/users/me'),
          throwsA(
            isA<DioException>().having(
              (e) => (e.error as ServerException?)?.message,
              'message',
              contains("You've been signed out"),
            ),
          ),
        );
        expect(expiredCallbacks, 1);
      },
    );

    test(
      'does not trigger refresh or sign-out on WRONG_PASSWORD 401 responses',
      () async {
        var refreshCalls = 0;
        var expiredCallbacks = 0;

        final mainDio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8080/v1'));
        final refreshDio = Dio(
          BaseOptions(baseUrl: 'http://127.0.0.1:8080/v1'),
        );
        refreshDio.httpClientAdapter = _ScriptedAdapter((_) async {
          refreshCalls++;
          return _jsonBody({}, 200);
        });
        mainDio.httpClientAdapter = _ScriptedAdapter(
          (_) async => _jsonBody({
            'error': 'Your current password does not match.',
            'code': 'WRONG_PASSWORD',
          }, 401),
        );

        mainDio.interceptors.add(
          TokenRefreshInterceptor(
            dio: mainDio,
            refreshDio: refreshDio,
            readAccessToken: () async => 'valid-token',
            readRefreshToken: () async => 'valid-refresh',
            readDeviceId: () async => 'dev-1',
            saveTokens: (_, _) async {},
            onSessionExpired: () async => expiredCallbacks++,
          ),
        );

        await expectLater(
          () => mainDio.post<void>('/auth/change-password', data: const {}),
          throwsA(isA<DioException>()),
        );
        expect(refreshCalls, 0);
        expect(expiredCallbacks, 0);
      },
    );
  });
}
