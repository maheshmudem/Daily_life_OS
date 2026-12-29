import 'dart:async';

import 'package:daily_life_os/core/backup/workspace_backup_service.dart';
import 'package:daily_life_os/core/error/failures.dart';
import 'package:daily_life_os/features/account/domain/entities/account_session.dart';
import 'package:daily_life_os/features/account/domain/entities/account_user.dart';
import 'package:daily_life_os/features/account/domain/entities/server_connection.dart';
import 'package:daily_life_os/features/account/domain/repositories/account_repository.dart';
import 'package:daily_life_os/features/account/domain/usecases/account_usecases.dart';
import 'package:daily_life_os/features/account/presentation/bloc/account_bloc.dart';
import 'package:daily_life_os/features/account/presentation/bloc/account_event.dart';
import 'package:daily_life_os/features/account/presentation/bloc/account_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class _MockAccountRepository implements AccountRepository {
  final StreamController<void> expiredCtrl = StreamController<void>.broadcast();
  Future<void> dispose() => expiredCtrl.close();
  bool hasBackupKey = false;
  AccountUser user = const AccountUser(
    id: 1,
    email: 'mahesh@home.lan',
    displayName: 'Mahesh',
    createdAtMs: 1700000000000,
  );

  @override
  Stream<void> get sessionExpiredStream => expiredCtrl.stream;

  @override
  Future<Either<Failure, AccountStoredState>> loadStoredState() async => Right(
    AccountStoredState(
      serverUrl: 'http://10.0.2.2:8080/v1',
      hasTokens: false,
      hasBackupKey: hasBackupKey,
    ),
  );

  @override
  Future<Either<Failure, ServerConnection>> connectServer({
    required String rawAddress,
    String? joinCode,
  }) async => Right(
    ServerConnection(
      baseUrl: 'http://10.0.2.2:8080/v1',
      version: '1.0.0',
      requiresJoinCode: true,
      joinCode: joinCode,
    ),
  );

  @override
  Future<Either<Failure, AccountRegistrationResult>> register({
    required String email,
    required String password,
    required String displayName,
    required String joinCode,
  }) async {
    hasBackupKey = true;
    return Right(
      AccountRegistrationResult(
        user: user,
        recoveryCode:
            'A1B2-C3D4-E5F6-0718-9A0B-1C2D-3E4F-5061-7283-94A5-B6C7-D8E9-F012-3456-789A-BCDE',
      ),
    );
  }

  @override
  Future<Either<Failure, AccountUser>> signIn({
    required String email,
    required String password,
  }) async => Right(user);

  @override
  Future<Either<Failure, void>> signOut() async => const Right(null);

  @override
  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String recoveryCode,
    required String newPassword,
  }) async => const Right(null);

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async => const Right(null);

  @override
  Future<Either<Failure, AccountUser>> getMe() async => Right(user);

  @override
  Future<Either<Failure, AccountUser>> updateDisplayName(
    String displayName,
  ) async {
    user = user.copyWith(displayName: displayName);
    return Right(user);
  }

  @override
  Future<Either<Failure, List<AccountSession>>> listSessions() async =>
      const Right([
        AccountSession(
          deviceId: 'dev-1',
          name: 'Pixel 8',
          platform: 'Android',
          createdAtMs: 1700000000000,
          lastSeenMs: 1700000100000,
          isCurrent: true,
        ),
      ]);

  @override
  Future<Either<Failure, void>> revokeSession(String deviceId) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> deleteAccount({
    required String password,
  }) async {
    hasBackupKey = false;
    return const Right(null);
  }

  @override
  Future<Either<Failure, int>> backupNow() async => const Right(1700000500000);

  @override
  Future<Either<Failure, WorkspaceRestoreResult>> restoreBackup({
    String? recoveryCode,
  }) async {
    if (!hasBackupKey && (recoveryCode == null || recoveryCode.isEmpty)) {
      return const Left(
        ValidationFailure(
          message: 'Enter your recovery code to unlock and restore.',
        ),
      );
    }
    hasBackupKey = true;
    return const Right(
      WorkspaceRestoreResult(
        habitsRestored: 3,
        tasksRestored: 2,
        transactionsRestored: 5,
        notesRestored: 4,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> saveRecoveryCodeForBackups(
    String recoveryCode,
  ) async {
    hasBackupKey = true;
    return const Right(null);
  }
}

void main() {
  group('AccountBloc lifecycle', () {
    late _MockAccountRepository repo;
    late AccountBloc bloc;

    setUp(() {
      repo = _MockAccountRepository();
      bloc = AccountBloc(
        repository: repo,
        loadAccountState: LoadAccountStateUseCase(repo),
        connectServer: ConnectServerUseCase(repo),
        registerAccount: RegisterAccountUseCase(repo),
        signInAccount: SignInAccountUseCase(repo),
        signOutAccount: SignOutAccountUseCase(repo),
        resetPassword: ResetPasswordUseCase(repo),
        changePassword: ChangePasswordUseCase(repo),
        getAccountProfile: GetAccountProfileUseCase(repo),
        updateAccountName: UpdateAccountNameUseCase(repo),
        listSessions: ListAccountSessionsUseCase(repo),
        revokeSession: RevokeAccountSessionUseCase(repo),
        deleteAccount: DeleteUserAccountUseCase(repo),
        backupNow: BackUpWorkspaceNowUseCase(repo),
        restoreBackup: RestoreWorkspaceBackupUseCase(repo),
        saveRecoveryCode: SaveRecoveryCodeUseCase(repo),
      );
    });

    tearDown(() async {
      await bloc.close();
      await repo.dispose();
    });

    test(
      'walks register -> recovery code confirmation -> backup -> sign out -> new-device restore -> session expiration',
      () async {
        bloc.add(const LoadAccountSession());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, AccountStatus.signedOut);

        bloc.add(
          const RegisterAccountRequested(
            email: 'mahesh@home.lan',
            password: 'StrongPassword!1',
            displayName: 'Mahesh',
            joinCode: '7KQ-4MX',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, AccountStatus.needsRecoveryCodeBackup);
        expect(bloc.state.pendingRecoveryCode, isNotNull);

        bloc.add(const ConfirmRecoveryCodeSaved());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, AccountStatus.signedIn);
        expect(bloc.state.pendingRecoveryCode, isNull);

        bloc.add(const BackUpWorkspaceRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.user?.lastBackupAtMs, 1700000500000);
        expect(bloc.state.successMessage, 'Backed up');

        bloc.add(const SignOutRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, AccountStatus.signedOut);

        // Simulate signing in on a fresh device without local backupKey
        repo.hasBackupKey = false;
        bloc.add(
          const SignInRequested(
            email: 'mahesh@home.lan',
            password: 'StrongPassword!1',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, AccountStatus.signedIn);
        expect(bloc.state.hasBackupKey, isFalse);

        // Restoring without recovery code fails cleanly; with code succeeds
        bloc.add(const RestoreWorkspaceRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.errorMessage, contains('recovery code'));

        bloc.add(
          const RestoreWorkspaceRequested(
            recoveryCode:
                'A1B2-C3D4-E5F6-0718-9A0B-1C2D-3E4F-5061-7283-94A5-B6C7-D8E9-F012-3456-789A-BCDE',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.hasBackupKey, isTrue);
        expect(bloc.state.successMessage, contains('Restored 3 habits'));

        // Remote revocation / expired refresh signs out cleanly
        repo.expiredCtrl.add(null);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, AccountStatus.signedOut);
        expect(bloc.state.errorMessage, contains("You've been signed out"));
      },
    );
  });
}
