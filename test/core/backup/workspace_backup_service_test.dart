import 'package:daily_life_os/core/backup/workspace_backup_service.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/database/database_seeder.dart';
import 'package:daily_life_os/core/error/exceptions.dart';
import 'package:daily_life_os/core/monitoring/app_monitor.dart';
import 'package:daily_life_os/core/sync/workspace_sync_bus.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../notifications/fake_notification_service.dart';

void main() {
  group('WorkspaceBackupService — Portable JSON Export, Start Fresh & Restore', () {
    late AppDatabase db;
    late WorkspaceSyncBus syncBus;
    late WorkspaceBackupService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'daily_scratchpad_content': 'Buy almonds @Market',
      });
      db = AppDatabase(NativeDatabase.memory());
      syncBus = WorkspaceSyncBus();
      service = WorkspaceBackupService(
        database: db,
        syncBus: syncBus,
        notificationService: FakeNotificationService(),
      );
      await DatabaseSeeder.seedIfEmpty(db);
    });

    tearDown(() async {
      syncBus.dispose();
      await db.close();
    });

    test(
      'exports full JSON snapshot, clears sample data via Start Fresh, and restores 100% of items',
      () async {
        final initialHabits = (await db.select(db.habits).get()).length;
        final initialTx = (await db.select(db.transactions).get()).length;
        final initialNotes = (await db.select(db.notes).get()).length;
        expect(initialHabits, greaterThan(0));
        expect(initialTx, greaterThan(0));

        // 1. Export JSON snapshot
        final exportedJson = await service.exportWorkspaceJson();
        expect(exportedJson, contains('"format": "daily_life_os_backup"'));
        expect(exportedJson, contains('Buy almonds @Market'));

        // 2. Clear sample data & Start Fresh
        await service.clearSampleDataAndStartFresh();
        expect(await db.select(db.habits).get(), isEmpty);
        expect(await db.select(db.transactions).get(), isEmpty);
        expect(await db.select(db.notes).get(), isEmpty);
        final prefsAfterClear = await SharedPreferences.getInstance();
        expect(prefsAfterClear.getString('daily_scratchpad_content'), isNull);

        // 3. Restore from JSON snapshot
        final restoreResult = await service.restoreWorkspaceJson(exportedJson);
        expect(restoreResult.habitsRestored, initialHabits);
        expect(restoreResult.transactionsRestored, initialTx);
        expect(restoreResult.notesRestored, initialNotes);

        expect((await db.select(db.habits).get()).length, initialHabits);
        expect((await db.select(db.transactions).get()).length, initialTx);
        expect(
          prefsAfterClear.getString('daily_scratchpad_content'),
          'Buy almonds @Market',
        );
      },
    );

    test(
      'rejects malformed or unrecognized JSON with human-friendly ValidationException',
      () async {
        await expectLater(
          () => service.restoreWorkspaceJson('not-json-at-all'),
          throwsA(isA<ValidationException>()),
        );

        try {
          await service.restoreWorkspaceJson('{"wrong": true}');
          fail('Expected ValidationException');
        } catch (e) {
          final friendly = AppMonitor.toUserFriendlyError(e);
          expect(AppMonitor.containsTechnicalJargon(friendly.message), isFalse);
        }
      },
    );
  });
}
