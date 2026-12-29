import 'package:equatable/equatable.dart';

import '../../domain/entities/account_session.dart';
import '../../domain/entities/account_user.dart';
import '../../domain/entities/server_connection.dart';

enum AccountStatus { initial, signedOut, needsRecoveryCodeBackup, signedIn }

enum AccountActionType {
  none,
  connectServer,
  register,
  signIn,
  signOut,
  resetPassword,
  changePassword,
  updateName,
  loadSessions,
  revokeSession,
  deleteAccount,
  backup,
  restore,
  saveRecoveryKey,
}

class AccountState extends Equatable {
  final AccountStatus status;
  final ServerConnection? server;
  final AccountUser? user;
  final List<AccountSession> sessions;
  final String? pendingRecoveryCode;
  final bool hasBackupKey;
  final bool isBusy;
  final AccountActionType activeAction;
  final String? errorMessage;
  final String? successMessage;
  final int feedbackTick;

  const AccountState({
    this.status = AccountStatus.initial,
    this.server,
    this.user,
    this.sessions = const [],
    this.pendingRecoveryCode,
    this.hasBackupKey = false,
    this.isBusy = false,
    this.activeAction = AccountActionType.none,
    this.errorMessage,
    this.successMessage,
    this.feedbackTick = 0,
  });

  bool get isSignedIn =>
      status == AccountStatus.signedIn ||
      status == AccountStatus.needsRecoveryCodeBackup;

  bool get hasServer => server != null && server!.baseUrl.isNotEmpty;

  AccountState copyWith({
    AccountStatus? status,
    ServerConnection? server,
    bool clearServer = false,
    AccountUser? user,
    bool clearUser = false,
    List<AccountSession>? sessions,
    String? pendingRecoveryCode,
    bool clearPendingRecoveryCode = false,
    bool? hasBackupKey,
    bool? isBusy,
    AccountActionType? activeAction,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
    int? feedbackTick,
  }) {
    return AccountState(
      status: status ?? this.status,
      server: clearServer ? null : (server ?? this.server),
      user: clearUser ? null : (user ?? this.user),
      sessions: sessions ?? this.sessions,
      pendingRecoveryCode: clearPendingRecoveryCode
          ? null
          : (pendingRecoveryCode ?? this.pendingRecoveryCode),
      hasBackupKey: hasBackupKey ?? this.hasBackupKey,
      isBusy: isBusy ?? this.isBusy,
      activeAction: activeAction ?? this.activeAction,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
      feedbackTick: feedbackTick ?? this.feedbackTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    server,
    user,
    sessions,
    pendingRecoveryCode,
    hasBackupKey,
    isBusy,
    activeAction,
    errorMessage,
    successMessage,
    feedbackTick,
  ];
}
