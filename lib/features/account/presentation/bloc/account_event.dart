import 'package:equatable/equatable.dart';

abstract class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

class LoadAccountSession extends AccountEvent {
  const LoadAccountSession();
}

class ConnectToServerRequested extends AccountEvent {
  final String serverAddress;
  final String? joinCode;

  const ConnectToServerRequested({required this.serverAddress, this.joinCode});

  @override
  List<Object?> get props => [serverAddress, joinCode];
}

class RegisterAccountRequested extends AccountEvent {
  final String email;
  final String password;
  final String displayName;
  final String joinCode;

  const RegisterAccountRequested({
    required this.email,
    required this.password,
    required this.displayName,
    required this.joinCode,
  });

  @override
  List<Object?> get props => [email, password, displayName, joinCode];
}

class ConfirmRecoveryCodeSaved extends AccountEvent {
  const ConfirmRecoveryCodeSaved();
}

class SignInRequested extends AccountEvent {
  final String email;
  final String password;

  const SignInRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignOutRequested extends AccountEvent {
  const SignOutRequested();
}

class ResetPasswordRequested extends AccountEvent {
  final String email;
  final String recoveryCode;
  final String newPassword;

  const ResetPasswordRequested({
    required this.email,
    required this.recoveryCode,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [email, recoveryCode, newPassword];
}

class ChangePasswordRequested extends AccountEvent {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class RefreshAccountProfileRequested extends AccountEvent {
  const RefreshAccountProfileRequested();
}

class UpdateAccountNameRequested extends AccountEvent {
  final String displayName;

  const UpdateAccountNameRequested(this.displayName);

  @override
  List<Object?> get props => [displayName];
}

class LoadSessionsRequested extends AccountEvent {
  const LoadSessionsRequested();
}

class RevokeSessionRequested extends AccountEvent {
  final String deviceId;

  const RevokeSessionRequested(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

class DeleteAccountRequested extends AccountEvent {
  final String password;

  const DeleteAccountRequested({required this.password});

  @override
  List<Object?> get props => [password];
}

class BackUpWorkspaceRequested extends AccountEvent {
  const BackUpWorkspaceRequested();
}

class RestoreWorkspaceRequested extends AccountEvent {
  final String? recoveryCode;

  const RestoreWorkspaceRequested({this.recoveryCode});

  @override
  List<Object?> get props => [recoveryCode];
}

class SaveRecoveryCodeRequested extends AccountEvent {
  final String recoveryCode;

  const SaveRecoveryCodeRequested(this.recoveryCode);

  @override
  List<Object?> get props => [recoveryCode];
}

class ClearAccountFeedback extends AccountEvent {
  const ClearAccountFeedback();
}

class AccountSessionExpired extends AccountEvent {
  const AccountSessionExpired();
}
