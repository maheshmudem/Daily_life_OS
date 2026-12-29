import 'package:dartz/dartz.dart';

import '../../../../core/backup/workspace_backup_service.dart';
import '../../../../core/error/failures.dart';
import '../entities/account_session.dart';
import '../entities/account_user.dart';
import '../entities/server_connection.dart';
import '../repositories/account_repository.dart';

class LoadAccountStateUseCase {
  final AccountRepository _repository;
  const LoadAccountStateUseCase(this._repository);

  Future<Either<Failure, AccountStoredState>> call() =>
      _repository.loadStoredState();
}

class ConnectServerUseCase {
  final AccountRepository _repository;
  const ConnectServerUseCase(this._repository);

  Future<Either<Failure, ServerConnection>> call({
    required String rawAddress,
    String? joinCode,
  }) => _repository.connectServer(rawAddress: rawAddress, joinCode: joinCode);
}

class RegisterAccountUseCase {
  final AccountRepository _repository;
  const RegisterAccountUseCase(this._repository);

  Future<Either<Failure, AccountRegistrationResult>> call({
    required String email,
    required String password,
    required String displayName,
    required String joinCode,
  }) => _repository.register(
    email: email,
    password: password,
    displayName: displayName,
    joinCode: joinCode,
  );
}

class SignInAccountUseCase {
  final AccountRepository _repository;
  const SignInAccountUseCase(this._repository);

  Future<Either<Failure, AccountUser>> call({
    required String email,
    required String password,
  }) => _repository.signIn(email: email, password: password);
}

class SignOutAccountUseCase {
  final AccountRepository _repository;
  const SignOutAccountUseCase(this._repository);

  Future<Either<Failure, void>> call() => _repository.signOut();
}

class ResetPasswordUseCase {
  final AccountRepository _repository;
  const ResetPasswordUseCase(this._repository);

  Future<Either<Failure, void>> call({
    required String email,
    required String recoveryCode,
    required String newPassword,
  }) => _repository.resetPassword(
    email: email,
    recoveryCode: recoveryCode,
    newPassword: newPassword,
  );
}

class ChangePasswordUseCase {
  final AccountRepository _repository;
  const ChangePasswordUseCase(this._repository);

  Future<Either<Failure, void>> call({
    required String currentPassword,
    required String newPassword,
  }) => _repository.changePassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );
}

class GetAccountProfileUseCase {
  final AccountRepository _repository;
  const GetAccountProfileUseCase(this._repository);

  Future<Either<Failure, AccountUser>> call() => _repository.getMe();
}

class UpdateAccountNameUseCase {
  final AccountRepository _repository;
  const UpdateAccountNameUseCase(this._repository);

  Future<Either<Failure, AccountUser>> call(String displayName) =>
      _repository.updateDisplayName(displayName);
}

class ListAccountSessionsUseCase {
  final AccountRepository _repository;
  const ListAccountSessionsUseCase(this._repository);

  Future<Either<Failure, List<AccountSession>>> call() =>
      _repository.listSessions();
}

class RevokeAccountSessionUseCase {
  final AccountRepository _repository;
  const RevokeAccountSessionUseCase(this._repository);

  Future<Either<Failure, void>> call(String deviceId) =>
      _repository.revokeSession(deviceId);
}

class DeleteUserAccountUseCase {
  final AccountRepository _repository;
  const DeleteUserAccountUseCase(this._repository);

  Future<Either<Failure, void>> call({required String password}) =>
      _repository.deleteAccount(password: password);
}

class BackUpWorkspaceNowUseCase {
  final AccountRepository _repository;
  const BackUpWorkspaceNowUseCase(this._repository);

  Future<Either<Failure, int>> call() => _repository.backupNow();
}

class RestoreWorkspaceBackupUseCase {
  final AccountRepository _repository;
  const RestoreWorkspaceBackupUseCase(this._repository);

  Future<Either<Failure, WorkspaceRestoreResult>> call({
    String? recoveryCode,
  }) => _repository.restoreBackup(recoveryCode: recoveryCode);
}

class SaveRecoveryCodeUseCase {
  final AccountRepository _repository;
  const SaveRecoveryCodeUseCase(this._repository);

  Future<Either<Failure, void>> call(String recoveryCode) =>
      _repository.saveRecoveryCodeForBackups(recoveryCode);
}
