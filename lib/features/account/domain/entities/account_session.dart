import 'package:equatable/equatable.dart';

class AccountSession extends Equatable {
  final String deviceId;
  final String name;
  final String platform;
  final int createdAtMs;
  final int lastSeenMs;
  final bool isCurrent;

  const AccountSession({
    required this.deviceId,
    required this.name,
    required this.platform,
    required this.createdAtMs,
    required this.lastSeenMs,
    required this.isCurrent,
  });

  @override
  List<Object?> get props => [
    deviceId,
    name,
    platform,
    createdAtMs,
    lastSeenMs,
    isCurrent,
  ];
}
