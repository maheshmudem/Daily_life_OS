import 'package:equatable/equatable.dart';

class AccountUser extends Equatable {
  final int id;
  final String email;
  final String displayName;
  final int createdAtMs;
  final int? lastBackupAtMs;

  const AccountUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.createdAtMs,
    this.lastBackupAtMs,
  });

  AccountUser copyWith({
    int? id,
    String? email,
    String? displayName,
    int? createdAtMs,
    int? lastBackupAtMs,
    bool clearLastBackup = false,
  }) {
    return AccountUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      lastBackupAtMs: clearLastBackup
          ? null
          : (lastBackupAtMs ?? this.lastBackupAtMs),
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    createdAtMs,
    lastBackupAtMs,
  ];
}

class AccountRegistrationResult extends Equatable {
  final AccountUser user;
  final String recoveryCode;

  const AccountRegistrationResult({
    required this.user,
    required this.recoveryCode,
  });

  @override
  List<Object?> get props => [user, recoveryCode];
}
