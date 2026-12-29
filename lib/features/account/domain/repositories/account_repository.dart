import 'package:dartz/dartz.dart';

import '../../../../core/backup/workspace_backup_service.dart';
import '../../../../core/error/failures.dart';
import '../entities/account_session.dart';
import '../entities/account_user.dart';
import '../entities/server_connection.dart';

abstract class AccountRepository {
  /// Fires whenever a refresh token is rejected or this device is remotely
  /// signed out, so the UI can transition cleanly to signed-out state.
  Stream<void> get sessionExpiredStream;

  Future<Either<Failure, AccountStoredState>> loadStoredState();

  Future<Either<Failure, ServerConnection>> connectServer({
    required String rawAddress,
    String? joinCode,
  });

  Future<Either<Failure, AccountRegistrationResult>> register({
    required String email,
    required String password,
    required String displayName,
    required String joinCode,
  });

  Future<Either<Failure, AccountUser>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> signOut();

  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String recoveryCode,
    required String newPassword,
  });

  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Either<Failure, AccountUser>> getMe();

  Future<Either<Failure, AccountUser>> updateDisplayName(String displayName);

  Future<Either<Failure, List<AccountSession>>> listSessions();

  Future<Either<Failure, void>> revokeSession(String deviceId);

  Future<Either<Failure, void>> deleteAccount({required String password});

  Future<Either<Failure, int>> backupNow();

  Future<Either<Failure, WorkspaceRestoreResult>> restoreBackup({
    String? recoveryCode,
  });

  Future<Either<Failure, void>> saveRecoveryCodeForBackups(String recoveryCode);
}
