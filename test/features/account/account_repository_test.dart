import 'dart:async';
import 'dart:typed_data';

import 'package:daily_life_os/core/backup/workspace_backup_service.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/database/database_seeder.dart';
import 'package:daily_life_os/core/error/exceptions.dart';
import 'package:daily_life_os/core/error/failures.dart';
import 'package:daily_life_os/features/account/data/datasources/account_local_datasource.dart';
import 'package:daily_life_os/features/account/data/datasources/account_remote_datasource.dart';
import 'package:daily_life_os/features/account/data/models/account_models.dart';
import 'package:daily_life_os/features/account/data/repositories/account_repository_impl.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/fake_notification_service.dart';

class _FakeRemoteDataSource implements AccountRemoteDataSource {
  final StreamController<void> _expired = StreamController<void>.broadcast();
  Future<void> dispose() => _expired.close();
  final Map<String, Uint8List> blobs = {};
  String? registeredResetProof;
  ServerException? nextError;
  AccountUserModel user = const AccountUserModel(
    id: 7,
    email: 'mahesh@home.lan',
    displayName: 'Mahesh',
    createdAtMs: 1700000000000,
  );
  List<AccountSessionModel> sessions = const [
    AccountSessionModel(
      deviceId: 'dev-1',
      name: 'Pixel 8',
      platform: 'Android',
      createdAtMs: 1700000000000,
      lastSeenMs: 1700000100000,
      isCurrent: true,
    ),
    AccountSessionModel(
      deviceId: 'dev-2',
      name: 'Laptop',
      platform: 'Windows',
      createdAtMs: 1700000000000,
      lastSeenMs: 1700000050000,
      isCurrent: false,
    ),
  ];

  void _throwIfSet() {
    final err = nextError;
    if (err != null) {
      nextError = null;
      throw err;
    }
  }

  @override
  Stream<void> get sessionExpiredStream => _expired.stream;

  @override
  Future<ServerHealthModel> checkHealth(String baseUrl) async {
    _throwIfSet();
    return const ServerHealthModel(
      status: 'ok',
      version: '1.0.0',
      requiresJoinCode: true,
    );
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
    _throwIfSet();
    registeredResetProof = resetProofHex;
    user = AccountUserModel(
      id: 7,
      email: email,
      displayName: displayName,
      createdAtMs: 1700000000000,
    );
    return AccountAuthResponseModel(
      user: user,
      accessToken: 'acc-1',
      refreshToken: 'ref-1',
      expiresInSec: 900,
    );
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
    _throwIfSet();
    return AccountAuthResponseModel(
      user: user,
      accessToken: 'acc-2',
      refreshToken: 'ref-2',
      expiresInSec: 900,
    );
  }

  @override
  Future<void> logout(String baseUrl) async {}

  @override
  Future<void> resetPassword({
    required String baseUrl,
    required String email,
    required String resetProofHex,
    required String newPassword,
  }) async {
    _throwIfSet();
    if (registeredResetProof != null && resetProofHex != registeredResetProof) {
      throw const ServerException(
        message: 'That email or recovery code does not match.',
        code: 'INVALID_RECOVERY_CODE',
        statusCode: 401,
      );
    }
  }

  @override
  Future<void> changePassword({
    required String baseUrl,
    required String currentPassword,
    required String newPassword,
  }) async {
    _throwIfSet();
  }

  @override
  Future<AccountUserModel> getMe(String baseUrl) async {
    _throwIfSet();
    return user;
  }

  @override
  Future<AccountUserModel> updateDisplayName({
    required String baseUrl,
    required String displayName,
  }) async {
    _throwIfSet();
    user = AccountUserModel(
      id: user.id,
      email: user.email,
      displayName: displayName,
      createdAtMs: user.createdAtMs,
      lastBackupAtMs: user.lastBackupAtMs,
    );
    return user;
  }

  @override
  Future<List<AccountSessionModel>> listSessions(String baseUrl) async {
    _throwIfSet();
    return sessions;
  }

  @override
  Future<void> revokeSession({
    required String baseUrl,
    required String deviceId,
  }) async {
    _throwIfSet();
    sessions = sessions.where((s) => s.deviceId != deviceId).toList();
  }

  @override
  Future<void> deleteAccount({
    required String baseUrl,
    required String password,
  }) async {
    _throwIfSet();
    blobs.clear();
  }

  @override
  Future<int> uploadEncryptedBackup({
    required String baseUrl,
    required String blobUuid,
    required Uint8List ciphertextBytes,
  }) async {
    _throwIfSet();
    blobs[blobUuid] = ciphertextBytes;
    return 1700000999000;
  }

  @override
  Future<Uint8List> downloadEncryptedBackup({
    required String baseUrl,
    required String blobUuid,
  }) async {
    _throwIfSet();
    final bytes = blobs[blobUuid];
    if (bytes == null) {
      throw const ServerException(
        message: 'No backup found on this server yet.',
        code: 'NOT_FOUND',
        statusCode: 404,
      );
    }
    return bytes;
  }
}

void main() {
  group('AccountRepositoryImpl', () {
    late AppDatabase db;
    late AccountLocalDataSourceImpl local;
    late _FakeRemoteDataSource remote;
    late WorkspaceBackupService backupService;
    late AccountRepositoryImpl repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      await DatabaseSeeder.seedIfEmpty(db);
      local = AccountLocalDataSourceImpl(
        secureStorage: const FlutterSecureStorage(),
      );
      remote = _FakeRemoteDataSource();
      backupService = WorkspaceBackupService(
        database: db,
        notificationService: FakeNotificationService(),
      );
      repo = AccountRepositoryImpl(
        local: local,
        remote: remote,
        backupService: backupService,
      );
    });

    tearDown(() async {
      await remote.dispose();
      await db.close();
    });

    test(
      'connects, registers, encrypts backup, wipes local DB, and restores using recovery code',
      () async {
        final conn = await repo.connectServer(
          rawAddress: '10.0.2.2:8080',
          joinCode: '7KQ-4MX',
        );
        expect(conn.isRight(), isTrue);
        expect(
          conn.getOrElse(() => throw StateError('no conn')).baseUrl,
          'http://10.0.2.2:8080/v1',
        );

        final regRes = await repo.register(
          email: 'mahesh@home.lan',
          password: 'StrongPassword!1',
          displayName: 'Mahesh',
          joinCode: '7KQ-4MX',
        );
        expect(regRes.isRight(), isTrue);
        final reg = regRes.getOrElse(() => throw StateError('no reg'));
        expect(reg.recoveryCode.split('-').length, 16);

        // Encrypt & upload workspace backup
        final backUpRes = await repo.backupNow();
        expect(backUpRes.isRight(), isTrue);
        final uploaded = remote.blobs['workspace-backup-u7'];
        expect(uploaded, isNotNull);
        expect(String.fromCharCodes(uploaded!), isNot(contains('Morning')));

        // Simulate new device without backupKey stored locally
        await local.clearBackupKey();
        await backupService.clearSampleDataAndStartFresh();
        expect((await db.select(db.notes).get()), isEmpty);

        // Restore using the saved recovery code
        final restoreRes = await repo.restoreBackup(
          recoveryCode: reg.recoveryCode,
        );
        expect(restoreRes.isRight(), isTrue);
        expect((await db.select(db.notes).get()), isNotEmpty);

        // Reset password with same recovery code matches registered resetProof
        final resetRes = await repo.resetPassword(
          email: 'mahesh@home.lan',
          recoveryCode: reg.recoveryCode,
          newPassword: 'BrandNewPassword!9',
        );
        expect(resetRes.isRight(), isTrue);
      },
    );

    test(
      'maps 409, 423 lockout, and 401 server errors into friendly ServerFailures',
      () async {
        await repo.connectServer(rawAddress: '10.0.2.2:8080');

        remote.nextError = const ServerException(
          message: 'An account with this email already exists.',
          code: 'EMAIL_ALREADY_EXISTS',
          statusCode: 409,
        );
        final dup = await repo.register(
          email: 'mahesh@home.lan',
          password: 'StrongPassword!1',
          displayName: 'Mahesh',
          joinCode: '7KQ-4MX',
        );
        expect(dup.fold((l) => (l as ServerFailure).statusCode, (_) => 0), 409);

        remote.nextError = const ServerException(
          message: 'Too many failed attempts. Try again in 15 minutes.',
          code: 'ACCOUNT_LOCKED',
          statusCode: 423,
        );
        final locked = await repo.signIn(
          email: 'mahesh@home.lan',
          password: 'WrongPassword!',
        );
        expect(
          locked.fold((l) => l.message, (_) => ''),
          contains('Try again in 15 minutes'),
        );

        remote.nextError = const ServerException(
          message: 'Email or password does not match.',
          code: 'INVALID_CREDENTIALS',
          statusCode: 401,
        );
        final badCreds = await repo.signIn(
          email: 'mahesh@home.lan',
          password: 'WrongPassword!',
        );
        expect(
          badCreds.fold((l) => (l as ServerFailure).statusCode, (_) => 0),
          401,
        );
      },
    );

    test(
      'signOut keeps local data and deleteAccount clears server secrets while keeping local DB',
      () async {
        await repo.connectServer(rawAddress: '10.0.2.2:8080');
        await repo.register(
          email: 'mahesh@home.lan',
          password: 'StrongPassword!1',
          displayName: 'Mahesh',
          joinCode: '7KQ-4MX',
        );
        final beforeNotesCount = (await db.select(db.notes).get()).length;
        expect(beforeNotesCount, greaterThan(0));

        await repo.signOut();
        expect(await local.getAccessToken(), isNull);
        expect((await db.select(db.notes).get()).length, beforeNotesCount);

        await repo.signIn(
          email: 'mahesh@home.lan',
          password: 'StrongPassword!1',
        );
        final del = await repo.deleteAccount(password: 'StrongPassword!1');
        expect(del.isRight(), isTrue);
        expect(await local.getAccessToken(), isNull);
        expect(await local.getBackupKeyBytes(), isNull);
        expect((await db.select(db.notes).get()).length, beforeNotesCount);
      },
    );
  });
}
