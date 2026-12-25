import 'package:daily_life_os/core/sync/remote_sync_engine.dart';
import 'package:daily_life_os/features/security/domain/entities/security_config_entity.dart';
import 'package:daily_life_os/features/security/domain/repositories/security_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSecurityRepo extends Fake implements SecurityRepository {
  bool unlocked = false;
  SecurityConfigEntity config = const SecurityConfigEntity(
    isSecurityEnabled: true,
    hasPin: true,
  );

  @override
  bool get isMasterSessionUnlocked => unlocked;

  @override
  Future<SecurityConfigEntity> getConfig() async => config;
}

class _StubAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    return ResponseBody.fromString(
      '{"newServerSeq":12,"remoteDeltas":[{"serverSeq":12}]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'HybridLogicalClock increments counter deterministically on clock stall',
    () {
      final clock = HybridLogicalClock('phone-1');
      final fixed = DateTime.utc(2026, 12, 25, 10, 0, 0);
      final t1 = clock.next(now: fixed);
      final t2 = clock.next(now: fixed);
      expect(t1, contains(':0:phone-1'));
      expect(t2, contains(':1:phone-1'));
    },
  );

  test(
    'RemoteSyncEngine suppresses sync in Decoy/locked mode and persists server_seq when unlocked',
    () async {
      final adapter = _StubAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8080/v1'))
        ..httpClientAdapter = adapter;
      final sec = _FakeSecurityRepo();
      final engine = RemoteSyncEngine(
        dio: dio,
        securityRepository: sec,
        deviceId: 'phone-1',
      );

      final skipped = await engine.syncOnce(
        accessToken: 'tok',
        pendingMutations: const [],
      );
      expect(skipped.skipped, isTrue);
      expect(adapter.calls, 0);

      sec.unlocked = true;
      final synced = await engine.syncOnce(
        accessToken: 'tok',
        pendingMutations: const [
          {'entityType': 'note', 'entityUuid': 'n1'},
        ],
      );
      expect(synced.skipped, isFalse);
      expect(synced.newServerSeq, 12);
      expect(synced.pulledCount, 1);
      expect(adapter.calls, 1);
      expect(await RemoteSyncEngine.getLastSyncedAt(), isNotNull);
    },
  );
}
