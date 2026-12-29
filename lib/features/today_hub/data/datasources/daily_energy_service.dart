import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/date_utils.dart';

/// Persists daily Energy Check-Ins (`1=Low, 2=Steady, 3=High`) and optional
/// focus intention in Drift v6 (`DailyEnergyLogs`).
class DailyEnergyService {
  final AppDatabase _db;
  final WorkspaceSyncBus? syncBus;

  const DailyEnergyService(this._db, {this.syncBus});

  Future<DailyEnergyLog?> getLogForDate(DateTime date) {
    final iso = AppDateUtils.formatApiDate(date);
    return (_db.select(
      _db.dailyEnergyLogs,
    )..where((t) => t.dateIso.equals(iso))).getSingleOrNull();
  }

  Future<DailyEnergyLog?> getTodayLog() => getLogForDate(DateTime.now());

  Future<List<DailyEnergyLog>> loadRecentLogs({int days = 14}) async {
    final cutoff = AppDateUtils.formatApiDate(
      DateTime.now().subtract(Duration(days: days)),
    );
    return (_db.select(_db.dailyEnergyLogs)
          ..where((t) => t.dateIso.isBiggerOrEqualValue(cutoff))
          ..orderBy([(t) => OrderingTerm.desc(t.dateIso)]))
        .get();
  }

  Future<void> saveTodayEnergy({
    required int energyLevel,
    String focusIntention = '',
    DateTime? date,
  }) async {
    final iso = AppDateUtils.formatApiDate(date ?? DateTime.now());
    await _db
        .into(_db.dailyEnergyLogs)
        .insertOnConflictUpdate(
          DailyEnergyLogsCompanion.insert(
            dateIso: iso,
            energyLevel: energyLevel.clamp(1, 3),
            focusIntention: Value(focusIntention.trim()),
            updatedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
    syncBus?.notify(const {WorkspaceDomain.timeline}, origin: 'daily_energy');
  }
}
