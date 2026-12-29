import 'package:equatable/equatable.dart';

class ServerConnection extends Equatable {
  final String baseUrl;
  final String version;
  final bool requiresJoinCode;
  final String? joinCode;

  const ServerConnection({
    required this.baseUrl,
    required this.version,
    required this.requiresJoinCode,
    this.joinCode,
  });

  String get displayHost {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || uri.host.isEmpty) return baseUrl;
    return uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;
  }

  ServerConnection copyWith({
    String? baseUrl,
    String? version,
    bool? requiresJoinCode,
    String? joinCode,
  }) {
    return ServerConnection(
      baseUrl: baseUrl ?? this.baseUrl,
      version: version ?? this.version,
      requiresJoinCode: requiresJoinCode ?? this.requiresJoinCode,
      joinCode: joinCode ?? this.joinCode,
    );
  }

  @override
  List<Object?> get props => [baseUrl, version, requiresJoinCode, joinCode];
}

class AccountStoredState extends Equatable {
  final String? serverUrl;
  final String? joinCode;
  final AccountUserSummary? cachedUser;
  final bool hasTokens;
  final bool hasBackupKey;

  const AccountStoredState({
    this.serverUrl,
    this.joinCode,
    this.cachedUser,
    this.hasTokens = false,
    this.hasBackupKey = false,
  });

  @override
  List<Object?> get props => [
    serverUrl,
    joinCode,
    cachedUser,
    hasTokens,
    hasBackupKey,
  ];
}

class AccountUserSummary extends Equatable {
  final int id;
  final String email;
  final String displayName;
  final int createdAtMs;
  final int? lastBackupAtMs;

  const AccountUserSummary({
    required this.id,
    required this.email,
    required this.displayName,
    required this.createdAtMs,
    this.lastBackupAtMs,
  });

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    createdAtMs,
    lastBackupAtMs,
  ];
}
