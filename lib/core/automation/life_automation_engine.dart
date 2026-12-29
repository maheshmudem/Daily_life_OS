import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../config/theme/app_colors.dart';
import '../database/app_database.dart';

/// Descriptor for a calm, toggleable "If This, Then Life" personal automation.
@immutable
class AutomationRecipe extends Equatable {
  final String key;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final bool enabled;

  const AutomationRecipe({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.enabled,
  });

  AutomationRecipe copyWith({bool? enabled}) => AutomationRecipe(
    key: key,
    title: title,
    description: description,
    icon: icon,
    accentColor: accentColor,
    enabled: enabled ?? this.enabled,
  );

  @override
  List<Object?> get props => [key, title, description, enabled];
}

/// Pure-Dart + Drift v6 rule engine for personal cross-module automations.
class LifeAutomationEngine {
  static const String ruleBillToExpense = 'bill_done_log_expense';
  static const String ruleSubRenewalReminder = 'sub_renewal_auto_reminder';
  static const String ruleExpenseRoundUp = 'expense_round_up_pocket';
  static const String ruleSpendGuard = 'daily_spend_85_guard';
  static const String ruleStreakSaver = 'evening_streak_saver';

  static const List<AutomationRecipe> defaultRecipes = [
    AutomationRecipe(
      key: ruleBillToExpense,
      title: 'Bill Reminder to Expense',
      description:
          'Prompt 1-tap expense logging when a bill reminder is marked done.',
      icon: Icons.payments_outlined,
      accentColor: AppColors.moduleMoney,
      enabled: true,
    ),
    AutomationRecipe(
      key: ruleExpenseRoundUp,
      title: 'Spare-Change Round-Up',
      description:
          'Offer to sweep spare change into your active Savings Pocket.',
      icon: Icons.savings_outlined,
      accentColor: AppColors.moduleMoney,
      enabled: true,
    ),
    AutomationRecipe(
      key: ruleSubRenewalReminder,
      title: 'Subscription Renewal Alert',
      description:
          'Flag renewals 2 days early so you can review or auto-kill them.',
      icon: Icons.autorenew_rounded,
      accentColor: AppColors.moduleTime,
      enabled: true,
    ),
    AutomationRecipe(
      key: ruleSpendGuard,
      title: 'Calm Daily Spend Guard',
      description:
          'Surface a gentle heads-up when today hits 85% of your safe cap.',
      icon: Icons.shield_outlined,
      accentColor: AppColors.primary,
      enabled: true,
    ),
    AutomationRecipe(
      key: ruleStreakSaver,
      title: 'Resilient Streak Shield',
      description:
          'Use an earned shield during wrap-up on tough low-energy days.',
      icon: Icons.local_fire_department_outlined,
      accentColor: AppColors.moduleTime,
      enabled: true,
    ),
  ];

  final AppDatabase? _db;

  const LifeAutomationEngine([this._db]);

  /// Computes spare-change round-up delta toward the next [unit] (e.g. ₹100).
  /// Example: `computeRoundUpDelta(340, unit: 100)` -> `60.0`.
  /// Exact multiples (`400`) return `0.0` so no artificial sweep is suggested.
  static double computeRoundUpDelta(double amount, {double unit = 100.0}) {
    if (amount <= 0 || unit <= 0) return 0.0;
    final remainder = amount % unit;
    if (remainder < 0.01) return 0.0;
    final delta = unit - remainder;
    return double.parse(delta.toStringAsFixed(2));
  }

  /// Returns `true` when daily spend crosses the calm 85% guard threshold.
  static bool shouldTriggerSpendGuard({
    required double spentToday,
    required double safeDailyLimit,
  }) {
    if (safeDailyLimit <= 0) return false;
    return (spentToday / safeDailyLimit) >= 0.85;
  }

  Future<List<AutomationRecipe>> loadRecipes() async {
    final db = _db;
    if (db == null) return defaultRecipes;
    final rows = await db.select(db.automationRules).get();
    final map = {for (final r in rows) r.ruleKey: r.isEnabled};
    return defaultRecipes
        .map((r) => r.copyWith(enabled: map[r.key] ?? r.enabled))
        .toList();
  }

  Future<bool> isRuleEnabled(String key) async {
    final recipes = await loadRecipes();
    for (final r in recipes) {
      if (r.key == key) return r.enabled;
    }
    return false;
  }

  Future<void> setRuleEnabled(String key, bool enabled) async {
    final db = _db;
    if (db == null) return;
    await db
        .into(db.automationRules)
        .insertOnConflictUpdate(
          AutomationRulesCompanion.insert(
            ruleKey: key,
            isEnabled: Value(enabled),
            lastTriggeredAtMs: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
  }
}
