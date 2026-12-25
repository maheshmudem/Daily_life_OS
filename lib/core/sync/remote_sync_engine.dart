import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/security/domain/repositories/security_repository.dart';

/// Deterministic Hybrid Logical Clock generator matching `/backend`'s
/// `"<wallTimeMs>:<logicalCounter>:<nodeId>"` format.
class HybridLogicalClock {
  final String nodeId;
  int _lastWallMs = 0;
  int _counter = 0;

  HybridLogicalClock(this.nodeId);

  String next({DateTime? now}) {
    final wallMs = (now ?? DateTime.now().toUtc()).millisecondsSinceEpoch;
    if (wallMs > _lastWallMs) {
      _lastWallMs = wallMs;
      _counter = 0;
    } else {
      _counter++;
    }
    return '$_lastWallMs:$_counter:$nodeId';
  }
}

class SyncRunResult {
  final bool skipped;
  final String reason;
  final int newServerSeq;
  final int pushedCount;
  final int pulledCount;

  const SyncRunResult({
    required this.skipped,
    required this.reason,
    this.newServerSeq = 0,
    this.pushedCount = 0,
    this.pulledCount = 0,
  });
}

/// Client-side coordinator for local Wi-Fi Dual-SQLite delta sync.
///
/// Enforces Stealth Decoy isolation: when the user unlocks in Decoy Mode,
/// background sync is completely suppressed so duress usage leaves zero
/// network trace.
class RemoteSyncEngine {
  static const String serverSeqKey = 'sync_last_server_seq_v1';
  static const String lastSyncIsoKey = 'sync_last_success_iso_v1';
  static const String pairedUrlKey = 'sync_paired_server_url_v1';

  final Dio _dio;
  final SecurityRepository _securityRepository;
  final HybridLogicalClock clock;
  final bool Function()? isDecoyActiveOverride;

  RemoteSyncEngine({
    required this._dio,
    required this._securityRepository,
    required String deviceId,
    this.isDecoyActiveOverride,
  }) : clock = HybridLogicalClock(deviceId);

  Future<bool> get _isDecoyMode async {
    if (isDecoyActiveOverride != null) return isDecoyActiveOverride!();
    return !_securityRepository.isMasterSessionUnlocked &&
        (await _securityRepository.getConfig()).isSecurityEnabled;
  }

  Future<SyncRunResult> syncOnce({
    required String accessToken,
    required List<Map<String, dynamic>> pendingMutations,
  }) async {
    if (await _isDecoyMode) {
      return const SyncRunResult(
        skipped: true,
        reason: 'Paused while Vault is locked or in Decoy Mode.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final lastSeq = prefs.getInt(serverSeqKey) ?? 0;

    final response = await _dio.post<Map<String, dynamic>>(
      '/sync/push',
      data: {
        'deviceId': clock.nodeId,
        'lastServerSeq': lastSeq,
        'mutations': pendingMutations,
      },
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );

    final body = response.data ?? const {};
    final newSeq = (body['newServerSeq'] as int?) ?? lastSeq;
    final deltas = (body['remoteDeltas'] as List<dynamic>?) ?? const [];

    await prefs.setInt(serverSeqKey, newSeq);
    await prefs.setString(
      lastSyncIsoKey,
      DateTime.now().toUtc().toIso8601String(),
    );

    return SyncRunResult(
      skipped: false,
      reason: 'Synced on local Wi-Fi.',
      newServerSeq: newSeq,
      pushedCount: pendingMutations.length,
      pulledCount: deltas.length,
    );
  }

  static Future<String?> getPairedServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(pairedUrlKey);
  }

  static Future<void> savePairedServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(pairedUrlKey, url.trim());
  }

  static Future<DateTime?> getLastSyncedAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(lastSyncIsoKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }
}
