import '../../domain/entities/account_session.dart';
import '../../domain/entities/account_user.dart';

class AccountUserModel extends AccountUser {
  const AccountUserModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.createdAtMs,
    super.lastBackupAtMs,
  });

  factory AccountUserModel.fromJson(Map<String, dynamic> json) {
    return AccountUserModel(
      id: (json['id'] as num).toInt(),
      email: (json['email'] as String? ?? '').trim(),
      displayName: (json['displayName'] as String? ?? 'User').trim(),
      createdAtMs: (json['createdAtMs'] as num?)?.toInt() ?? 0,
      lastBackupAtMs: (json['lastBackupAtMs'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'createdAtMs': createdAtMs,
    if (lastBackupAtMs != null) 'lastBackupAtMs': lastBackupAtMs,
  };
}

class AccountAuthResponseModel {
  final AccountUserModel user;
  final String accessToken;
  final String refreshToken;
  final int expiresInSec;

  const AccountAuthResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresInSec,
  });

  factory AccountAuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AccountAuthResponseModel(
      user: AccountUserModel.fromJson(
        Map<String, dynamic>.from(json['user'] as Map),
      ),
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresInSec: (json['expiresInSec'] as num?)?.toInt() ?? 900,
    );
  }
}

class AccountSessionModel extends AccountSession {
  const AccountSessionModel({
    required super.deviceId,
    required super.name,
    required super.platform,
    required super.createdAtMs,
    required super.lastSeenMs,
    required super.isCurrent,
  });

  factory AccountSessionModel.fromJson(Map<String, dynamic> json) {
    return AccountSessionModel(
      deviceId: json['deviceId'] as String? ?? '',
      name: json['name'] as String? ?? 'Device',
      platform: json['platform'] as String? ?? 'Unknown',
      createdAtMs: (json['createdAtMs'] as num?)?.toInt() ?? 0,
      lastSeenMs: (json['lastSeenMs'] as num?)?.toInt() ?? 0,
      isCurrent: json['isCurrent'] as bool? ?? false,
    );
  }
}

class ServerHealthModel {
  final String status;
  final String version;
  final bool requiresJoinCode;

  const ServerHealthModel({
    required this.status,
    required this.version,
    required this.requiresJoinCode,
  });

  factory ServerHealthModel.fromJson(Map<String, dynamic> json) {
    return ServerHealthModel(
      status: json['status'] as String? ?? 'ok',
      version: json['version'] as String? ?? '1.0.0',
      requiresJoinCode: json['requiresJoinCode'] as bool? ?? true,
    );
  }
}
