import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/interceptors/token_refresh_interceptor.dart';
import '../models/account_models.dart';
import 'account_local_datasource.dart';

abstract class AccountRemoteDataSource {
  Stream<void> get sessionExpiredStream;

  Future<ServerHealthModel> checkHealth(String baseUrl);

  Future<AccountAuthResponseModel> register({
    required String baseUrl,
    required String email,
    required String password,
    required String displayName,
    required String deviceId,
    required String deviceName,
    required String platform,
    required String joinCode,
    required String resetProofHex,
  });

  Future<AccountAuthResponseModel> login({
    required String baseUrl,
    required String email,
    required String password,
    required String deviceId,
    required String deviceName,
    required String platform,
  });

  Future<void> logout(String baseUrl);

  Future<void> resetPassword({
    required String baseUrl,
    required String email,
    required String resetProofHex,
    required String newPassword,
  });

  Future<void> changePassword({
    required String baseUrl,
    required String currentPassword,
    required String newPassword,
  });

  Future<AccountUserModel> getMe(String baseUrl);

  Future<AccountUserModel> updateDisplayName({
    required String baseUrl,
    required String displayName,
  });

  Future<List<AccountSessionModel>> listSessions(String baseUrl);

  Future<void> revokeSession({
    required String baseUrl,
    required String deviceId,
  });

  Future<void> deleteAccount({
    required String baseUrl,
    required String password,
  });

  Future<int> uploadEncryptedBackup({
    required String baseUrl,
    required String blobUuid,
    required Uint8List ciphertextBytes,
  });

  Future<Uint8List> downloadEncryptedBackup({
    required String baseUrl,
    required String blobUuid,
  });
}

class AccountRemoteDataSourceImpl implements AccountRemoteDataSource {
  final AccountLocalDataSource _local;
  final FlutterSecureStorage _secureStorage;
  final Dio Function(
    String baseUrl,
    TokenRefreshInterceptor refreshInterceptor,
  )?
  _dioFactory;
  final StreamController<void> _sessionExpiredController =
      StreamController<void>.broadcast();

  String? _cachedBaseUrl;
  Dio? _cachedDio;

  AccountRemoteDataSourceImpl({
    required this._local,
    required this._secureStorage,
    this._dioFactory,
  });

  @override
  Stream<void> get sessionExpiredStream => _sessionExpiredController.stream;

  Dio _clientFor(String baseUrl) {
    final normalized = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (_cachedDio != null && _cachedBaseUrl == normalized) {
      return _cachedDio!;
    }

    final refreshDio = Dio(
      BaseOptions(
        baseUrl: normalized,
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
        },
      ),
    );

    late final Dio mainDio;
    final refreshInterceptor = TokenRefreshInterceptor(
      dio: _LazyDioProxy(() => mainDio),
      refreshDio: refreshDio,
      readAccessToken: _local.getAccessToken,
      readRefreshToken: _local.getRefreshToken,
      readDeviceId: _local.getOrCreateDeviceId,
      saveTokens: (access, refresh) =>
          _local.saveTokens(accessToken: access, refreshToken: refresh),
      onSessionExpired: () async {
        await _local.clearSession(clearBackupKey: false);
        if (!_sessionExpiredController.isClosed) {
          _sessionExpiredController.add(null);
        }
      },
    );

    if (_dioFactory != null) {
      mainDio = _dioFactory(normalized, refreshInterceptor);
    } else {
      mainDio = ApiClient.forServer(
        normalized,
        secureStorage: _secureStorage,
        tokenRefreshInterceptor: refreshInterceptor,
        allowLocalHttp: !kReleaseMode,
      ).dio;
    }

    _cachedBaseUrl = normalized;
    _cachedDio = mainDio;
    return mainDio;
  }

  static Options _skipAuthOptions([Options? base]) {
    final opts = base ?? Options();
    opts.extra = {
      ...?opts.extra,
      TokenRefreshInterceptor.skipAuthExtraKey: true,
    };
    return opts;
  }

  @override
  Future<ServerHealthModel> checkHealth(String baseUrl) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.get<Map<String, dynamic>>(
      ApiEndpoints.health,
      options: _skipAuthOptions(),
    );
    final data = res.data;
    if (data == null || data['status'] != 'ok') {
      throw const ServerException(
        message: 'That address did not respond as a Daily Life OS server.',
        code: 'INVALID_SERVER',
      );
    }
    return ServerHealthModel.fromJson(data);
  }

  @override
  Future<AccountAuthResponseModel> register({
    required String baseUrl,
    required String email,
    required String password,
    required String displayName,
    required String deviceId,
    required String deviceName,
    required String platform,
    required String joinCode,
    required String resetProofHex,
  }) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: {
        'email': email.trim(),
        'password': password,
        'displayName': displayName.trim(),
        'deviceId': deviceId,
        'deviceName': deviceName,
        'platform': platform,
        'joinCode': joinCode.trim(),
        'resetProof': resetProofHex,
      },
      options: _skipAuthOptions(),
    );
    return AccountAuthResponseModel.fromJson(res.data!);
  }

  @override
  Future<AccountAuthResponseModel> login({
    required String baseUrl,
    required String email,
    required String password,
    required String deviceId,
    required String deviceName,
    required String platform,
  }) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {
        'email': email.trim(),
        'password': password,
        'deviceId': deviceId,
        'deviceName': deviceName,
        'platform': platform,
      },
      options: _skipAuthOptions(),
    );
    return AccountAuthResponseModel.fromJson(res.data!);
  }

  @override
  Future<void> logout(String baseUrl) async {
    final dio = _clientFor(baseUrl);
    await dio.post<void>(ApiEndpoints.logout);
  }

  @override
  Future<void> resetPassword({
    required String baseUrl,
    required String email,
    required String resetProofHex,
    required String newPassword,
  }) async {
    final dio = _clientFor(baseUrl);
    await dio.post<void>(
      ApiEndpoints.resetPassword,
      data: {
        'email': email.trim(),
        'resetProof': resetProofHex,
        'newPassword': newPassword,
      },
      options: _skipAuthOptions(),
    );
  }

  @override
  Future<void> changePassword({
    required String baseUrl,
    required String currentPassword,
    required String newPassword,
  }) async {
    final dio = _clientFor(baseUrl);
    await dio.post<void>(
      ApiEndpoints.changePassword,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  @override
  Future<AccountUserModel> getMe(String baseUrl) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.get<Map<String, dynamic>>(ApiEndpoints.me);
    return AccountUserModel.fromJson(res.data!);
  }

  @override
  Future<AccountUserModel> updateDisplayName({
    required String baseUrl,
    required String displayName,
  }) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.patch<Map<String, dynamic>>(
      ApiEndpoints.me,
      data: {'displayName': displayName.trim()},
    );
    return AccountUserModel.fromJson(res.data!);
  }

  @override
  Future<List<AccountSessionModel>> listSessions(String baseUrl) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.get<Map<String, dynamic>>(ApiEndpoints.sessions);
    final raw = res.data?['sessions'] as List<dynamic>? ?? const [];
    return raw
        .map(
          (e) =>
              AccountSessionModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  @override
  Future<void> revokeSession({
    required String baseUrl,
    required String deviceId,
  }) async {
    final dio = _clientFor(baseUrl);
    await dio.delete<void>(ApiEndpoints.sessionDetail(deviceId));
  }

  @override
  Future<void> deleteAccount({
    required String baseUrl,
    required String password,
  }) async {
    final dio = _clientFor(baseUrl);
    await dio.delete<void>(
      ApiEndpoints.deleteAccount,
      data: {'password': password},
    );
  }

  @override
  Future<int> uploadEncryptedBackup({
    required String baseUrl,
    required String blobUuid,
    required Uint8List ciphertextBytes,
  }) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.put<Map<String, dynamic>>(
      ApiEndpoints.fileBlob(blobUuid),
      data: Stream.fromIterable(<List<int>>[ciphertextBytes]),
      options: Options(
        contentType: 'application/octet-stream',
        headers: {
          Headers.contentLengthHeader: ciphertextBytes.length,
          'Content-Type': 'application/octet-stream',
        },
      ),
    );
    return (res.data?['uploadedAtMs'] as num?)?.toInt() ??
        DateTime.now().millisecondsSinceEpoch;
  }

  @override
  Future<Uint8List> downloadEncryptedBackup({
    required String baseUrl,
    required String blobUuid,
  }) async {
    final dio = _clientFor(baseUrl);
    final res = await dio.get<List<int>>(
      ApiEndpoints.fileBlob(blobUuid),
      options: Options(responseType: ResponseType.bytes),
    );
    final data = res.data;
    if (data == null || data.isEmpty) {
      throw const ServerException(
        message: 'No backup found on this server yet.',
        code: 'NOT_FOUND',
        statusCode: 404,
      );
    }
    return Uint8List.fromList(data);
  }
}

/// Thin forwarding wrapper so [TokenRefreshInterceptor] can reference the
/// surrounding [Dio] instance before [ApiClient.forServer] finishes creating it.
class _LazyDioProxy implements Dio {
  final Dio Function() _resolve;
  _LazyDioProxy(this._resolve);

  @override
  Future<Response<T>> fetch<T>(RequestOptions requestOptions) =>
      _resolve().fetch<T>(requestOptions);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
