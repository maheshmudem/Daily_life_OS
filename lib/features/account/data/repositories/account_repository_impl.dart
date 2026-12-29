import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/backup/workspace_backup_service.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/security/account_crypto.dart';
import '../../domain/entities/account_session.dart';
import '../../domain/entities/account_user.dart';
import '../../domain/entities/server_connection.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_local_datasource.dart';
import '../datasources/account_remote_datasource.dart';
import '../models/account_models.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountLocalDataSource _local;
  final AccountRemoteDataSource _remote;
  final WorkspaceBackupService _backupService;

  AccountRepositoryImpl({
    required this._local,
    required this._remote,
    required this._backupService,
  });

  @override
  Stream<void> get sessionExpiredStream => _remote.sessionExpiredStream;

  static String normalizeServerBaseUrl(String rawInput) {
    var trimmed = rawInput.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      throw const ValidationException(
        message: 'Enter your server address, such as 192.168.1.5:8080.',
      );
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      const defaultScheme = kReleaseMode ? 'https://' : 'http://';
      trimmed = '$defaultScheme$trimmed';
    }
    final parsed = Uri.tryParse(trimmed);
    if (parsed == null || parsed.host.isEmpty) {
      throw const ValidationException(
        message: 'That address does not look valid. Example: 192.168.1.5:8080.',
      );
    }
    final normalizedPath = parsed.path.replaceAll(RegExp(r'/+$'), '');
    final withApiPath = normalizedPath.endsWith('/v1')
        ? parsed.replace(path: normalizedPath).toString()
        : parsed.replace(path: '$normalizedPath/v1').toString();

    final isAllowed = ApiClient.isSecureEndpoint(
      withApiPath,
      allowLocalhostHttp: !kReleaseMode,
      pairedLanHost: kReleaseMode ? null : parsed.host,
    );
    if (!isAllowed) {
      throw const ValidationException(
        message:
            'Release builds require https:// for home Wi-Fi servers. Use a debug build or local HTTPS.',
      );
    }
    return withApiPath;
  }

  static ({String name, String platform}) _currentDeviceInfo() {
    if (kIsWeb) return (name: 'Web Browser', platform: 'Web');
    if (Platform.isAndroid) return (name: 'Android Phone', platform: 'Android');
    if (Platform.isIOS) return (name: 'iPhone / iPad', platform: 'iOS');
    if (Platform.isWindows) return (name: 'Windows PC', platform: 'Windows');
    if (Platform.isMacOS) return (name: 'Mac', platform: 'macOS');
    if (Platform.isLinux) return (name: 'Linux PC', platform: 'Linux');
    return (name: 'This Device', platform: 'Device');
  }

  Future<String> _requireServerUrl() async {
    final url = await _local.getServerUrl();
    if (url == null || url.isEmpty) {
      throw const ValidationException(
        message: 'Connect to your local server first.',
      );
    }
    return url;
  }

  static String _backupBlobUuid(int userId) => 'workspace-backup-u$userId';

  @override
  Future<Either<Failure, AccountStoredState>> loadStoredState() {
    return guardRepositoryCall(context: 'Account.loadStoredState', () async {
      final serverUrl = await _local.getServerUrl();
      final joinCode = await _local.getJoinCode();
      final cached = await _local.getCachedUser();
      final access = await _local.getAccessToken();
      final refresh = await _local.getRefreshToken();
      final backupKey = await _local.getBackupKeyBytes();
      final lastBackup = await _local.getLastBackupAtMs();

      return AccountStoredState(
        serverUrl: serverUrl,
        joinCode: joinCode,
        cachedUser: cached == null
            ? null
            : AccountUserSummary(
                id: cached.id,
                email: cached.email,
                displayName: cached.displayName,
                createdAtMs: cached.createdAtMs,
                lastBackupAtMs: cached.lastBackupAtMs ?? lastBackup,
              ),
        hasTokens:
            (access != null && access.isNotEmpty) ||
            (refresh != null && refresh.isNotEmpty),
        hasBackupKey: backupKey != null,
      );
    });
  }

  @override
  Future<Either<Failure, ServerConnection>> connectServer({
    required String rawAddress,
    String? joinCode,
  }) {
    return guardRepositoryCall(context: 'Account.connectServer', () async {
      final baseUrl = normalizeServerBaseUrl(rawAddress);
      final health = await _remote.checkHealth(baseUrl);
      await _local.saveServerUrl(baseUrl);
      final trimmedJoin = joinCode?.trim();
      if (trimmedJoin != null && trimmedJoin.isNotEmpty) {
        await _local.saveJoinCode(trimmedJoin);
      }
      final storedJoin = await _local.getJoinCode();
      return ServerConnection(
        baseUrl: baseUrl,
        version: health.version,
        requiresJoinCode: health.requiresJoinCode,
        joinCode: storedJoin,
      );
    });
  }

  @override
  Future<Either<Failure, AccountRegistrationResult>> register({
    required String email,
    required String password,
    required String displayName,
    required String joinCode,
  }) {
    return guardRepositoryCall(context: 'Account.register', () async {
      final baseUrl = await _requireServerUrl();
      final trimmedJoin = joinCode.trim();
      if (trimmedJoin.isEmpty) {
        throw const ValidationException(
          message: 'Enter the join code shown when your server started.',
        );
      }
      final recoveryCode = AccountCrypto.generateRecoveryCode();
      final keys = await AccountCrypto.deriveKeys(recoveryCode);
      final deviceId = await _local.getOrCreateDeviceId();
      final deviceInfo = _currentDeviceInfo();

      final response = await _remote.register(
        baseUrl: baseUrl,
        email: email,
        password: password,
        displayName: displayName.trim().isEmpty ? 'User' : displayName.trim(),
        deviceId: deviceId,
        deviceName: deviceInfo.name,
        platform: deviceInfo.platform,
        joinCode: trimmedJoin,
        resetProofHex: keys.resetProofHex,
      );

      await _local.saveJoinCode(trimmedJoin);
      await _local.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _local.saveBackupKeyBytes(keys.backupKeyBytes);
      await _local.saveCachedUser(response.user);

      return AccountRegistrationResult(
        user: response.user,
        recoveryCode: recoveryCode,
      );
    });
  }

  @override
  Future<Either<Failure, AccountUser>> signIn({
    required String email,
    required String password,
  }) {
    return guardRepositoryCall(context: 'Account.signIn', () async {
      final baseUrl = await _requireServerUrl();
      final deviceId = await _local.getOrCreateDeviceId();
      final deviceInfo = _currentDeviceInfo();

      final response = await _remote.login(
        baseUrl: baseUrl,
        email: email,
        password: password,
        deviceId: deviceId,
        deviceName: deviceInfo.name,
        platform: deviceInfo.platform,
      );

      await _local.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _local.saveCachedUser(response.user);
      return response.user;
    });
  }

  @override
  Future<Either<Failure, void>> signOut() {
    return guardRepositoryCall(context: 'Account.signOut', () async {
      final baseUrl = await _local.getServerUrl();
      if (baseUrl != null && baseUrl.isNotEmpty) {
        try {
          await _remote.logout(baseUrl);
        } catch (_) {
          // Best-effort server revoke; always finish signing out locally.
        }
      }
      // Keep local workspace data and backup key on device per user choice.
      await _local.clearSession(clearBackupKey: false);
    });
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String recoveryCode,
    required String newPassword,
  }) {
    return guardRepositoryCall(context: 'Account.resetPassword', () async {
      final baseUrl = await _requireServerUrl();
      final normalized = AccountCrypto.normalizeRecoveryCode(recoveryCode);
      if (normalized == null) {
        throw const ValidationException(
          message: 'Enter all 64 letters and numbers from your recovery code.',
        );
      }
      final keys = await AccountCrypto.deriveKeys(normalized);
      await _remote.resetPassword(
        baseUrl: baseUrl,
        email: email,
        resetProofHex: keys.resetProofHex,
        newPassword: newPassword,
      );
      // Save derived backup key locally so restoring works immediately after sign-in.
      await _local.saveBackupKeyBytes(keys.backupKeyBytes);
    });
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return guardRepositoryCall(context: 'Account.changePassword', () async {
      final baseUrl = await _requireServerUrl();
      await _remote.changePassword(
        baseUrl: baseUrl,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    });
  }

  @override
  Future<Either<Failure, AccountUser>> getMe() {
    return guardRepositoryCall(context: 'Account.getMe', () async {
      final baseUrl = await _requireServerUrl();
      final user = await _remote.getMe(baseUrl);
      await _local.saveCachedUser(user);
      return user;
    });
  }

  @override
  Future<Either<Failure, AccountUser>> updateDisplayName(String displayName) {
    return guardRepositoryCall(context: 'Account.updateDisplayName', () async {
      final baseUrl = await _requireServerUrl();
      final trimmed = displayName.trim();
      if (trimmed.isEmpty) {
        throw const ValidationException(message: 'Enter a display name.');
      }
      final user = await _remote.updateDisplayName(
        baseUrl: baseUrl,
        displayName: trimmed,
      );
      await _local.saveCachedUser(user);
      return user;
    });
  }

  @override
  Future<Either<Failure, List<AccountSession>>> listSessions() {
    return guardRepositoryCall(context: 'Account.listSessions', () async {
      final baseUrl = await _requireServerUrl();
      return _remote.listSessions(baseUrl);
    });
  }

  @override
  Future<Either<Failure, void>> revokeSession(String deviceId) {
    return guardRepositoryCall(context: 'Account.revokeSession', () async {
      final baseUrl = await _requireServerUrl();
      await _remote.revokeSession(baseUrl: baseUrl, deviceId: deviceId);
    });
  }

  @override
  Future<Either<Failure, void>> deleteAccount({required String password}) {
    return guardRepositoryCall(context: 'Account.deleteAccount', () async {
      final baseUrl = await _requireServerUrl();
      if (password.isEmpty) {
        throw const ValidationException(
          message: 'Enter your current password to confirm account deletion.',
        );
      }
      await _remote.deleteAccount(baseUrl: baseUrl, password: password);
      // Keep local workspace data untouched; clear only server account secrets.
      await _local.clearSession(clearBackupKey: true);
    });
  }

  @override
  Future<Either<Failure, int>> backupNow() {
    return guardRepositoryCall(context: 'Account.backupNow', () async {
      final baseUrl = await _requireServerUrl();
      final backupKey = await _local.getBackupKeyBytes();
      if (backupKey == null) {
        throw const ValidationException(
          message:
              'Enter your recovery code once on this phone to encrypt backups.',
        );
      }
      final user = await _local.getCachedUser() ?? await _remote.getMe(baseUrl);
      final plaintextBytes = await _backupService.exportWorkspaceBytes();
      final encryptedBytes = await AccountCrypto.encryptBackupBytes(
        plaintextBytes,
        backupKeyBytes: backupKey,
      );
      final uploadedAtMs = await _remote.uploadEncryptedBackup(
        baseUrl: baseUrl,
        blobUuid: _backupBlobUuid(user.id),
        ciphertextBytes: encryptedBytes,
      );
      await _local.saveLastBackupAtMs(uploadedAtMs);
      await _local.saveCachedUser(
        AccountUserModel(
          id: user.id,
          email: user.email,
          displayName: user.displayName,
          createdAtMs: user.createdAtMs,
          lastBackupAtMs: uploadedAtMs,
        ),
      );
      return uploadedAtMs;
    });
  }

  @override
  Future<Either<Failure, WorkspaceRestoreResult>> restoreBackup({
    String? recoveryCode,
  }) {
    return guardRepositoryCall(context: 'Account.restoreBackup', () async {
      final baseUrl = await _requireServerUrl();
      var backupKey = await _local.getBackupKeyBytes();
      var providedFreshKey = false;

      if (recoveryCode != null && recoveryCode.trim().isNotEmpty) {
        final normalized = AccountCrypto.normalizeRecoveryCode(recoveryCode);
        if (normalized == null) {
          throw const ValidationException(
            message:
                'Enter all 64 letters and numbers from your recovery code.',
          );
        }
        final keys = await AccountCrypto.deriveKeys(normalized);
        backupKey = keys.backupKeyBytes;
        providedFreshKey = true;
      }

      if (backupKey == null) {
        throw const ValidationException(
          message:
              'Enter your recovery code to unlock and restore your encrypted backup.',
        );
      }

      final user = await _local.getCachedUser() ?? await _remote.getMe(baseUrl);
      final encryptedBytes = await _remote.downloadEncryptedBackup(
        baseUrl: baseUrl,
        blobUuid: _backupBlobUuid(user.id),
      );

      final Uint8List clearBytes;
      try {
        clearBytes = await AccountCrypto.decryptBackupBytes(
          encryptedBytes,
          backupKeyBytes: backupKey,
        );
      } catch (_) {
        throw const ValidationException(
          message:
              'That recovery code could not unlock your backup. Check the code and try again.',
        );
      }

      final result = await _backupService.restoreWorkspaceBytes(clearBytes);
      if (providedFreshKey) {
        await _local.saveBackupKeyBytes(backupKey);
      }
      return result;
    });
  }

  @override
  Future<Either<Failure, void>> saveRecoveryCodeForBackups(
    String recoveryCode,
  ) {
    return guardRepositoryCall(
      context: 'Account.saveRecoveryCodeForBackups',
      () async {
        final normalized = AccountCrypto.normalizeRecoveryCode(recoveryCode);
        if (normalized == null) {
          throw const ValidationException(
            message:
                'Enter all 64 letters and numbers from your recovery code.',
          );
        }
        final keys = await AccountCrypto.deriveKeys(normalized);
        await _local.saveBackupKeyBytes(keys.backupKeyBytes);
      },
    );
  }
}
