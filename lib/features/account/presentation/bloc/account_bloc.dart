import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/string_constants.dart';
import '../../domain/entities/account_user.dart';
import '../../domain/entities/server_connection.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/usecases/account_usecases.dart';
import 'account_event.dart';
import 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final LoadAccountStateUseCase _loadAccountState;
  final ConnectServerUseCase _connectServer;
  final RegisterAccountUseCase _registerAccount;
  final SignInAccountUseCase _signInAccount;
  final SignOutAccountUseCase _signOutAccount;
  final ResetPasswordUseCase _resetPassword;
  final ChangePasswordUseCase _changePassword;
  final GetAccountProfileUseCase _getAccountProfile;
  final UpdateAccountNameUseCase _updateAccountName;
  final ListAccountSessionsUseCase _listSessions;
  final RevokeAccountSessionUseCase _revokeSession;
  final DeleteUserAccountUseCase _deleteAccount;
  final BackUpWorkspaceNowUseCase _backupNow;
  final RestoreWorkspaceBackupUseCase _restoreBackup;
  final SaveRecoveryCodeUseCase _saveRecoveryCode;
  StreamSubscription<void>? _sessionExpiredSub;

  AccountBloc({
    required AccountRepository repository,
    required this._loadAccountState,
    required this._connectServer,
    required this._registerAccount,
    required this._signInAccount,
    required this._signOutAccount,
    required this._resetPassword,
    required this._changePassword,
    required this._getAccountProfile,
    required this._updateAccountName,
    required this._listSessions,
    required this._revokeSession,
    required this._deleteAccount,
    required this._backupNow,
    required this._restoreBackup,
    required this._saveRecoveryCode,
  }) : super(const AccountState()) {
    on<LoadAccountSession>(_onLoadSession);
    on<ConnectToServerRequested>(_onConnectServer);
    on<RegisterAccountRequested>(_onRegister);
    on<ConfirmRecoveryCodeSaved>(_onConfirmRecoveryCodeSaved);
    on<SignInRequested>(_onSignIn);
    on<SignOutRequested>(_onSignOut);
    on<ResetPasswordRequested>(_onResetPassword);
    on<ChangePasswordRequested>(_onChangePassword);
    on<RefreshAccountProfileRequested>(_onRefreshProfile);
    on<UpdateAccountNameRequested>(_onUpdateName);
    on<LoadSessionsRequested>(_onLoadSessions);
    on<RevokeSessionRequested>(_onRevokeSession);
    on<DeleteAccountRequested>(_onDeleteAccount);
    on<BackUpWorkspaceRequested>(_onBackupWorkspace);
    on<RestoreWorkspaceRequested>(_onRestoreWorkspace);
    on<SaveRecoveryCodeRequested>(_onSaveRecoveryCode);
    on<ClearAccountFeedback>(_onClearFeedback);
    on<AccountSessionExpired>(_onSessionExpired);

    _sessionExpiredSub = repository.sessionExpiredStream.listen((_) {
      if (!isClosed) add(const AccountSessionExpired());
    });
  }

  @override
  Future<void> close() async {
    await _sessionExpiredSub?.cancel();
    return super.close();
  }

  Future<void> _onLoadSession(
    LoadAccountSession event,
    Emitter<AccountState> emit,
  ) async {
    final res = await _loadAccountState();
    res.fold((_) => emit(state.copyWith(status: AccountStatus.signedOut)), (
      stored,
    ) {
      final server = stored.serverUrl == null
          ? null
          : ServerConnection(
              baseUrl: stored.serverUrl!,
              version: '1.0.0',
              requiresJoinCode: true,
              joinCode: stored.joinCode,
            );
      final cached = stored.cachedUser;
      if (stored.hasTokens && cached != null) {
        emit(
          state.copyWith(
            status: AccountStatus.signedIn,
            server: server,
            user: AccountUser(
              id: cached.id,
              email: cached.email,
              displayName: cached.displayName,
              createdAtMs: cached.createdAtMs,
              lastBackupAtMs: cached.lastBackupAtMs,
            ),
            hasBackupKey: stored.hasBackupKey,
            clearError: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AccountStatus.signedOut,
            server: server,
            clearUser: true,
            hasBackupKey: stored.hasBackupKey,
            clearError: true,
          ),
        );
      }
    });
  }

  Future<void> _onConnectServer(
    ConnectToServerRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.connectServer,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _connectServer(
      rawAddress: event.serverAddress,
      joinCode: event.joinCode,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (connection) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          server: connection,
          successMessage: 'Server found, v${connection.version}',
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onRegister(
    RegisterAccountRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.register,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _registerAccount(
      email: event.email,
      password: event.password,
      displayName: event.displayName,
      joinCode: event.joinCode,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (reg) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          status: AccountStatus.needsRecoveryCodeBackup,
          user: reg.user,
          pendingRecoveryCode: reg.recoveryCode,
          hasBackupKey: true,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  void _onConfirmRecoveryCodeSaved(
    ConfirmRecoveryCodeSaved event,
    Emitter<AccountState> emit,
  ) {
    emit(
      state.copyWith(
        status: AccountStatus.signedIn,
        clearPendingRecoveryCode: true,
        successMessage: 'Account ready',
        feedbackTick: state.feedbackTick + 1,
      ),
    );
  }

  Future<void> _onSignIn(
    SignInRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.signIn,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _signInAccount(
      email: event.email,
      password: event.password,
    );
    await res.fold(
      (failure) async {
        emit(
          state.copyWith(
            isBusy: false,
            activeAction: AccountActionType.none,
            errorMessage: failure.message,
            feedbackTick: state.feedbackTick + 1,
          ),
        );
      },
      (user) async {
        final storedRes = await _loadAccountState();
        final hasKey = storedRes.fold(
          (_) => state.hasBackupKey,
          (stored) => stored.hasBackupKey,
        );
        emit(
          state.copyWith(
            isBusy: false,
            activeAction: AccountActionType.none,
            status: AccountStatus.signedIn,
            user: user,
            hasBackupKey: hasKey,
            successMessage: 'Signed in',
            feedbackTick: state.feedbackTick + 1,
          ),
        );
      },
    );
  }

  Future<void> _onSignOut(
    SignOutRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.signOut,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _signOutAccount();
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          status: AccountStatus.signedOut,
          clearUser: true,
          clearPendingRecoveryCode: true,
          sessions: const [],
          successMessage: StringConstants.accountSignedOutToast,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onResetPassword(
    ResetPasswordRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.resetPassword,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _resetPassword(
      email: event.email,
      recoveryCode: event.recoveryCode,
      newPassword: event.newPassword,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          hasBackupKey: true,
          successMessage: 'Password reset. Sign in with your new password.',
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onChangePassword(
    ChangePasswordRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.changePassword,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _changePassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          successMessage:
              'Password updated. Other signed-in devices were signed out.',
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onRefreshProfile(
    RefreshAccountProfileRequested event,
    Emitter<AccountState> emit,
  ) async {
    final res = await _getAccountProfile();
    res.fold(
      (failure) {
        if (state.status == AccountStatus.signedIn) {
          emit(
            state.copyWith(
              errorMessage: failure.message,
              feedbackTick: state.feedbackTick + 1,
            ),
          );
        }
      },
      (user) => emit(
        state.copyWith(
          status: AccountStatus.signedIn,
          user: user,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onUpdateName(
    UpdateAccountNameRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.updateName,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _updateAccountName(event.displayName);
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (user) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          user: user,
          successMessage: 'Name updated',
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onLoadSessions(
    LoadSessionsRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.loadSessions,
        clearError: true,
      ),
    );
    final res = await _listSessions();
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (sessions) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          sessions: sessions,
        ),
      ),
    );
  }

  Future<void> _onRevokeSession(
    RevokeSessionRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.revokeSession,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _revokeSession(event.deviceId);
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (_) {
        final remaining = state.sessions
            .where((s) => s.deviceId != event.deviceId)
            .toList();
        emit(
          state.copyWith(
            isBusy: false,
            activeAction: AccountActionType.none,
            sessions: remaining,
            successMessage: 'Device signed out',
            feedbackTick: state.feedbackTick + 1,
          ),
        );
      },
    );
  }

  Future<void> _onDeleteAccount(
    DeleteAccountRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.deleteAccount,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _deleteAccount(password: event.password);
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          status: AccountStatus.signedOut,
          clearUser: true,
          clearPendingRecoveryCode: true,
          hasBackupKey: false,
          sessions: const [],
          successMessage: StringConstants.accountDeletedToast,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onBackupWorkspace(
    BackUpWorkspaceRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.backup,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _backupNow();
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (uploadedAtMs) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          user: state.user?.copyWith(lastBackupAtMs: uploadedAtMs),
          successMessage: StringConstants.accountBackedUpToast,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onRestoreWorkspace(
    RestoreWorkspaceRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.restore,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _restoreBackup(recoveryCode: event.recoveryCode);
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (summary) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          hasBackupKey: true,
          successMessage:
              'Restored ${summary.habitsRestored} habits, ${summary.tasksRestored} tasks, ${summary.transactionsRestored} transactions, and ${summary.notesRestored} notes.',
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  Future<void> _onSaveRecoveryCode(
    SaveRecoveryCodeRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(
      state.copyWith(
        isBusy: true,
        activeAction: AccountActionType.saveRecoveryKey,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _saveRecoveryCode(event.recoveryCode);
    res.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          errorMessage: failure.message,
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isBusy: false,
          activeAction: AccountActionType.none,
          hasBackupKey: true,
          successMessage: 'Encrypted backup key unlocked on this device',
          feedbackTick: state.feedbackTick + 1,
        ),
      ),
    );
  }

  void _onClearFeedback(
    ClearAccountFeedback event,
    Emitter<AccountState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  void _onSessionExpired(
    AccountSessionExpired event,
    Emitter<AccountState> emit,
  ) {
    emit(
      state.copyWith(
        status: AccountStatus.signedOut,
        clearUser: true,
        clearPendingRecoveryCode: true,
        sessions: const [],
        isBusy: false,
        activeAction: AccountActionType.none,
        errorMessage: StringConstants.accountSessionExpiredMessage,
        feedbackTick: state.feedbackTick + 1,
      ),
    );
  }
}
