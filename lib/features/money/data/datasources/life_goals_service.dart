import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../domain/entities/life_goal_entity.dart';

/// Persistence layer for V2.0 Savings Pockets & Life Goals (`LifeGoals` table).
class LifeGoalsService {
  final AppDatabase _db;
  final WorkspaceSyncBus? syncBus;

  const LifeGoalsService(this._db, {this.syncBus});

  Future<List<LifeGoalEntity>> loadGoals({bool seedIfEmpty = true}) async {
    var rows = await (_db.select(
      _db.lifeGoals,
    )..where((t) => t.deletedAtMs.isNull())).get();

    if (rows.isEmpty && seedIfEmpty) {
      await _seedStarterPockets();
      rows = await (_db.select(
        _db.lifeGoals,
      )..where((t) => t.deletedAtMs.isNull())).get();
    }

    return rows.map(_mapRow).toList();
  }

  Future<void> _seedStarterPockets() async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await _db.batch((batch) {
      batch.insertAll(_db.lifeGoals, [
        LifeGoalsCompanion.insert(
          title: 'Emergency Fund',
          kind: 'financial',
          targetAmount: const Value(150000),
          savedAmount: const Value(85000),
          monthlyContribution: const Value(12000),
          roundUpEnabled: const Value(true),
          colorValue: AppColors.moduleMoney.toARGB32(),
          iconCodePoint: Icons.shield_outlined.codePoint,
          updatedAtMs: Value(nowMs),
        ),
        LifeGoalsCompanion.insert(
          title: 'Travel Escape',
          kind: 'financial',
          targetAmount: const Value(80000),
          savedAmount: const Value(28000),
          monthlyContribution: const Value(8000),
          roundUpEnabled: const Value(false),
          colorValue: AppColors.primary.toARGB32(),
          iconCodePoint: Icons.flight_takeoff_rounded.codePoint,
          updatedAtMs: Value(nowMs),
        ),
      ]);
    });
  }

  Future<LifeGoalEntity?> activeRoundUpPocket() async {
    final goals = await loadGoals(seedIfEmpty: false);
    for (final g in goals) {
      if (g.roundUpEnabled && g.isFinancial && !g.isCompleted) {
        return g;
      }
    }
    return null;
  }

  Future<int> saveGoal(LifeGoalEntity goal) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (goal.roundUpEnabled) {
      // Only one pocket holds active auto round-up at a time
      await _db
          .update(_db.lifeGoals)
          .write(const LifeGoalsCompanion(roundUpEnabled: Value(false)));
    }

    final int id;
    if (goal.id > 0) {
      await (_db.update(
        _db.lifeGoals,
      )..where((t) => t.id.equals(goal.id))).write(
        LifeGoalsCompanion(
          title: Value(goal.title.trim()),
          kind: Value(goal.kind),
          targetAmount: Value(goal.targetAmount),
          savedAmount: Value(goal.savedAmount),
          monthlyContribution: Value(goal.monthlyContribution),
          targetDateIso: Value(goal.targetDateIso),
          linkedHabitId: Value(goal.linkedHabitId),
          roundUpEnabled: Value(goal.roundUpEnabled),
          colorValue: Value(goal.colorValue),
          iconCodePoint: Value(goal.iconCodePoint),
          updatedAtMs: Value(nowMs),
        ),
      );
      id = goal.id;
    } else {
      id = await _db
          .into(_db.lifeGoals)
          .insert(
            LifeGoalsCompanion.insert(
              title: goal.title.trim(),
              kind: goal.kind,
              targetAmount: Value(goal.targetAmount),
              savedAmount: Value(goal.savedAmount),
              monthlyContribution: Value(goal.monthlyContribution),
              targetDateIso: Value(goal.targetDateIso),
              linkedHabitId: Value(goal.linkedHabitId),
              roundUpEnabled: Value(goal.roundUpEnabled),
              colorValue: goal.colorValue,
              iconCodePoint: goal.iconCodePoint,
              updatedAtMs: Value(nowMs),
            ),
          );
    }

    syncBus?.notify(const {WorkspaceDomain.money}, origin: 'life_goals');
    return id;
  }

  Future<void> topUpGoal(int id, double delta) async {
    if (delta == 0) return;
    final row = await (_db.select(
      _db.lifeGoals,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final nextSaved = (row.savedAmount + delta).clamp(0.0, double.infinity);
    await (_db.update(_db.lifeGoals)..where((t) => t.id.equals(id))).write(
      LifeGoalsCompanion(
        savedAmount: Value(nextSaved),
        updatedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
    syncBus?.notify(const {WorkspaceDomain.money}, origin: 'life_goals');
  }

  Future<void> deleteGoal(int id) async {
    await (_db.update(_db.lifeGoals)..where((t) => t.id.equals(id))).write(
      LifeGoalsCompanion(
        deletedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
    syncBus?.notify(const {WorkspaceDomain.money}, origin: 'life_goals');
  }

  LifeGoalEntity _mapRow(LifeGoal row) => LifeGoalEntity(
    id: row.id,
    title: row.title,
    kind: row.kind,
    targetAmount: row.targetAmount,
    savedAmount: row.savedAmount,
    monthlyContribution: row.monthlyContribution,
    targetDateIso: row.targetDateIso,
    linkedHabitId: row.linkedHabitId,
    roundUpEnabled: row.roundUpEnabled,
    colorValue: row.colorValue,
    iconCodePoint: row.iconCodePoint,
  );
}
