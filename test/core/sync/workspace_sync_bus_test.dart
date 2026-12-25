import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/sync/workspace_sync_bus.dart';
import 'package:daily_life_os/features/planner/data/datasources/planner_local_datasource.dart';
import 'package:daily_life_os/features/planner/data/repositories/planner_repository_impl.dart';
import 'package:daily_life_os/features/planner/domain/usecases/get_planner_items_usecase.dart';
import 'package:daily_life_os/features/planner/domain/usecases/manage_planner_items_usecase.dart';
import 'package:daily_life_os/features/planner/presentation/bloc/planner_bloc.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WorkspaceSyncBus & Planner Reliability Suite', () {
    late AppDatabase db;
    late PlannerLocalDataSourceImpl dataSource;
    late PlannerRepositoryImpl repo;
    late WorkspaceSyncBus syncBus;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      dataSource = PlannerLocalDataSourceImpl(db);
      repo = PlannerRepositoryImpl(dataSource);
      syncBus = WorkspaceSyncBus();
    });

    tearDown(() async {
      syncBus.dispose();
      await db.close();
    });

    test(
      'syncs two independent PlannerBloc instances live without self-echo loops',
      () async {
        PlannerBloc createBloc() => PlannerBloc(
          getPlannerItemsUseCase: GetPlannerItemsUseCase(repo),
          togglePlannerItemUseCase: TogglePlannerItemUseCase(repo),
          deletePlannerItemUseCase: DeletePlannerItemUseCase(repo),
          addPlannerItemUseCase: AddPlannerItemUseCase(repo),
          updatePlannerItemUseCase: UpdatePlannerItemUseCase(repo),
          clearCompletedPlannerItemsUseCase: ClearCompletedPlannerItemsUseCase(
            repo,
          ),
          syncBus: syncBus,
        );

        final blocA = createBloc()..add(const LoadPlanner('all'));
        final blocB = createBloc()..add(const LoadPlanner('all'));
        await Future<void>.delayed(const Duration(milliseconds: 40));

        // Mutate through blocA -> blocB receives WorkspaceSyncEvent automatically
        blocA.add(
          const AddPlannerItem(
            title: 'Cross-Tab Synced Task',
            date: '2026-12-25',
            startTime: '10:30 AM',
            category: 'Work',
            colorValue: 0xFFF59E0B,
            iconCodePoint: 0xe8b5,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 80));

        expect(blocA.state, isA<PlannerLoaded>());
        expect(blocB.state, isA<PlannerLoaded>());
        expect(
          (blocB.state as PlannerLoaded).items.map((e) => e.title),
          contains('Cross-Tab Synced Task'),
        );

        await blocA.close();
        await blocB.close();
      },
    );

    test(
      'clamps monthly recurring 31st tasks cleanly to Feb 28 in non-leap years',
      () async {
        await dataSource.addItem(
          title: 'Monthly Rent Bill',
          date: '2026-01-31',
          startTime: '09:00 AM',
          category: 'Personal',
          colorValue: 0xFFF59E0B,
          iconCodePoint: 0xe8b5,
          repeatType: 'monthly',
        );

        final feb28 = await dataSource.getItemsForDate('2026-02-28');
        final feb27 = await dataSource.getItemsForDate('2026-02-27');
        final apr30 = await dataSource.getItemsForDate('2026-04-30');

        expect(feb28.map((e) => e.title), contains('Monthly Rent Bill'));
        expect(feb27, isEmpty);
        expect(apr30.map((e) => e.title), contains('Monthly Rent Bill'));
      },
    );

    test('reminderNotificationId produces identical deterministic IDs', () {
      final idOnCreate = PlannerBloc.reminderNotificationId(
        title: 'Call Bank',
        isoDate: '2026-12-25T00:00:00.000',
        startTime: '05:00 PM',
      );
      final idOnDelete = PlannerBloc.reminderNotificationId(
        title: 'Call Bank',
        isoDate: '2026-12-25',
        startTime: '05:00 PM',
      );
      expect(idOnCreate, idOnDelete);
    });
  });
}
