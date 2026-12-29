import 'dart:async';

import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/backup/workspace_backup_service.dart';
import 'package:daily_life_os/core/error/failures.dart';
import 'package:daily_life_os/features/account/domain/entities/account_session.dart';
import 'package:daily_life_os/features/account/domain/entities/account_user.dart';
import 'package:daily_life_os/features/account/domain/entities/server_connection.dart';
import 'package:daily_life_os/features/account/domain/repositories/account_repository.dart';
import 'package:daily_life_os/features/account/domain/usecases/account_usecases.dart';
import 'package:daily_life_os/features/account/presentation/bloc/account_bloc.dart';
import 'package:daily_life_os/features/account/presentation/bloc/account_state.dart';
import 'package:daily_life_os/features/account/presentation/pages/account_page.dart';
import 'package:daily_life_os/features/account/presentation/pages/forgot_password_page.dart';
import 'package:daily_life_os/features/account/presentation/pages/recovery_code_page.dart';
import 'package:daily_life_os/features/account/presentation/pages/register_page.dart';
import 'package:daily_life_os/features/account/presentation/pages/server_connect_page.dart';
import 'package:daily_life_os/features/account/presentation/pages/sign_in_page.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubRepo implements AccountRepository {
  @override
  Stream<void> get sessionExpiredStream => const Stream.empty();
  @override
  Future<Either<Failure, AccountStoredState>> loadStoredState() async =>
      const Right(AccountStoredState());
  @override
  Future<Either<Failure, ServerConnection>> connectServer({
    required String rawAddress,
    String? joinCode,
  }) async => const Right(
    ServerConnection(
      baseUrl: 'http://192.168.1.5:8080/v1',
      version: '1.0.0',
      requiresJoinCode: true,
    ),
  );
  @override
  Future<Either<Failure, AccountRegistrationResult>> register({
    required String email,
    required String password,
    required String displayName,
    required String joinCode,
  }) async => const Left(ServerFailure(message: 'Join code did not match.'));
  @override
  Future<Either<Failure, AccountUser>> signIn({
    required String email,
    required String password,
  }) async =>
      const Left(ServerFailure(message: 'Email or password does not match.'));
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
  Future<Either<Failure, AccountUser>> getMe() async => const Right(
    AccountUser(
      id: 1,
      email: 'mahesh@home.lan',
      displayName: 'Mahesh',
      createdAtMs: 1700000000000,
    ),
  );
  @override
  Future<Either<Failure, AccountUser>> updateDisplayName(
    String displayName,
  ) async => Right(
    AccountUser(
      id: 1,
      email: 'mahesh@home.lan',
      displayName: displayName,
      createdAtMs: 1700000000000,
    ),
  );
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
        AccountSession(
          deviceId: 'dev-2',
          name: 'Laptop',
          platform: 'Windows',
          createdAtMs: 1700000000000,
          lastSeenMs: 1700000050000,
          isCurrent: false,
        ),
      ]);
  @override
  Future<Either<Failure, void>> revokeSession(String deviceId) async =>
      const Right(null);
  @override
  Future<Either<Failure, void>> deleteAccount({
    required String password,
  }) async => const Right(null);
  @override
  Future<Either<Failure, int>> backupNow() async => const Right(1700000500000);
  @override
  Future<Either<Failure, WorkspaceRestoreResult>> restoreBackup({
    String? recoveryCode,
  }) async => const Right(
    WorkspaceRestoreResult(
      habitsRestored: 1,
      tasksRestored: 1,
      transactionsRestored: 1,
      notesRestored: 1,
    ),
  );
  @override
  Future<Either<Failure, void>> saveRecoveryCodeForBackups(
    String recoveryCode,
  ) async => const Right(null);
}

AccountBloc _makeBloc(AccountState initialState) {
  final repo = _StubRepo();
  final bloc = AccountBloc(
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
  // ignore: invalid_use_of_visible_for_testing_member
  bloc.emit(initialState);
  return bloc;
}

Future<void> _pumpAt320x13(
  WidgetTester tester, {
  required Widget child,
  required bool dark,
}) async {
  tester.view.physicalSize = const Size(320, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      builder: (context, w) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.3)),
        child: w!,
      ),
      home: child,
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  group('Account pages — Light & Dark, 320px width, 1.3x text scale', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'Dark' : 'Light';

      testWidgets('renders all 6 account screens cleanly in $mode mode', (
        tester,
      ) async {
        final signedOutBloc = _makeBloc(
          const AccountState(
            status: AccountStatus.signedOut,
            server: ServerConnection(
              baseUrl: 'http://192.168.1.5:8080/v1',
              version: '1.0.0',
              requiresJoinCode: true,
              joinCode: '7KQ-4MX',
            ),
          ),
        );
        addTearDown(signedOutBloc.close);

        await _pumpAt320x13(
          tester,
          dark: dark,
          child: ServerConnectPage(blocOverride: signedOutBloc),
        );
        expect(find.text('Connect to your server'), findsOneWidget);

        await _pumpAt320x13(
          tester,
          dark: dark,
          child: SignInPage(blocOverride: signedOutBloc),
        );
        expect(find.text('Connected to 192.168.1.5:8080'), findsOneWidget);

        await _pumpAt320x13(
          tester,
          dark: dark,
          child: RegisterPage(blocOverride: signedOutBloc),
        );
        expect(find.text('Create account'), findsWidgets);

        await _pumpAt320x13(
          tester,
          dark: dark,
          child: ForgotPasswordPage(blocOverride: signedOutBloc),
        );
        expect(find.text('Reset password'), findsWidgets);

        final signedInBloc = _makeBloc(
          const AccountState(
            status: AccountStatus.signedIn,
            server: ServerConnection(
              baseUrl: 'http://192.168.1.5:8080/v1',
              version: '1.0.0',
              requiresJoinCode: true,
            ),
            user: AccountUser(
              id: 1,
              email: 'mahesh@home.lan',
              displayName: 'Mahesh',
              createdAtMs: 1700000000000,
              lastBackupAtMs: 1700000500000,
            ),
            hasBackupKey: true,
          ),
        );
        addTearDown(signedInBloc.close);

        await _pumpAt320x13(
          tester,
          dark: dark,
          child: AccountPage(blocOverride: signedInBloc),
        );
        expect(find.text('Mahesh'), findsOneWidget);
        expect(find.text('Back up now'), findsOneWidget);
      });
    }

    testWidgets(
      'RecoveryCodePage keeps Continue disabled until saved checkbox is checked',
      (tester) async {
        final bloc = _makeBloc(
          const AccountState(
            status: AccountStatus.needsRecoveryCodeBackup,
            pendingRecoveryCode:
                'A1B2-C3D4-E5F6-0718-9A0B-1C2D-3E4F-5061-7283-94A5-B6C7-D8E9-F012-3456-789A-BCDE',
            hasBackupKey: true,
          ),
        );
        addTearDown(bloc.close);

        await _pumpAt320x13(
          tester,
          dark: false,
          child: RecoveryCodePage(blocOverride: bloc),
        );

        final continueBtn = find.byKey(const ValueKey('recovery_continue_btn'));
        expect(tester.widget<FilledButton>(continueBtn).onPressed, isNull);

        await tester.ensureVisible(
          find.byKey(const ValueKey('recovery_saved_checkbox')),
        );
        await tester.tap(find.byKey(const ValueKey('recovery_saved_checkbox')));
        await tester.pumpAndSettle();

        expect(tester.widget<FilledButton>(continueBtn).onPressed, isNotNull);
      },
    );

    testWidgets('SignInPage displays plain-language validation error', (
      tester,
    ) async {
      final bloc = _makeBloc(
        const AccountState(status: AccountStatus.signedOut),
      );
      addTearDown(bloc.close);

      await _pumpAt320x13(
        tester,
        dark: false,
        child: SignInPage(blocOverride: bloc),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('sign_in_submit_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('sign_in_submit_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
    });

    testWidgets(
      'AccountPage dialogs dispose TextEditingControllers cleanly through exit animations',
      (tester) async {
        final bloc = _makeBloc(
          const AccountState(
            status: AccountStatus.signedIn,
            server: ServerConnection(
              baseUrl: 'http://10.0.2.2:8080/v1',
              version: '1.0.0',
              requiresJoinCode: true,
            ),
            user: AccountUser(
              id: 1,
              email: 'mahesh@home.lan',
              displayName: 'Mahesh',
              createdAtMs: 1700000000000,
              lastBackupAtMs: 1700000500000,
            ),
            hasBackupKey: true,
          ),
        );
        addTearDown(bloc.close);

        await _pumpAt320x13(
          tester,
          dark: false,
          child: AccountPage(blocOverride: bloc),
        );

        // 1. Edit Name dialog open + save + full exit animation
        await tester.tap(find.byKey(const ValueKey('account_edit_name_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('edit_account_name_input')),
          'Mahesh K',
        );
        await tester.tap(
          find.byKey(const ValueKey('edit_account_name_save_btn')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mahesh K'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 2. Change Password dialog open + submit + full exit animation
        await tester.ensureVisible(
          find.byKey(const ValueKey('account_change_password_tile')),
        );
        await tester.tap(
          find.byKey(const ValueKey('account_change_password_tile')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('change_pw_current_input')),
          'OldPass!123',
        );
        await tester.enterText(
          find.byKey(const ValueKey('change_pw_new_input')),
          'NewPass!456',
        );
        await tester.enterText(
          find.byKey(const ValueKey('change_pw_confirm_input')),
          'NewPass!456',
        );
        await tester.tap(find.byKey(const ValueKey('change_pw_submit_btn')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
