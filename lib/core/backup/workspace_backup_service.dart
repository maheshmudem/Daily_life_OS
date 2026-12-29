import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../error/exceptions.dart';
import '../notifications/notification_service.dart';
import '../sync/workspace_sync_bus.dart';

@immutable
class WorkspaceRestoreResult {
  final int habitsRestored;
  final int tasksRestored;
  final int transactionsRestored;
  final int notesRestored;

  const WorkspaceRestoreResult({
    required this.habitsRestored,
    required this.tasksRestored,
    required this.transactionsRestored,
    required this.notesRestored,
  });

  int get totalPrimaryItems =>
      habitsRestored + tasksRestored + transactionsRestored + notesRestored;
}

/// Portable, schema-validated JSON workspace backup, restore, and clean-slate
/// service. Explicitly excludes Vault PIN/pattern hashes and secret passwords.
class WorkspaceBackupService {
  static const String backupFormatId = 'daily_life_os_backup';
  static const int currentBackupVersion = 1;
  static const int _maxPayloadBytes = 5 * 1024 * 1024;

  static const List<String> _portablePrefKeys = [
    'planner_saved_countdowns',
    'daily_scratchpad_content',
    'vault_custom_documents_v1',
  ];

  final AppDatabase _db;
  final WorkspaceSyncBus? syncBus;
  final NotificationService? _notifications;

  const WorkspaceBackupService({
    required AppDatabase database,
    this.syncBus,
    NotificationService? notificationService,
  }) : _db = database,
       _notifications = notificationService;

  Future<String> exportWorkspaceJson() async {
    final habits = await _db.select(_db.habits).get();
    final timeline = await _db.select(_db.timelineItems).get();
    final planner = await _db.select(_db.plannerItems).get();
    final transactions = await _db.select(_db.transactions).get();
    final budgets = await _db.select(_db.budgetSettings).get();
    final categoryBudgets = await _db.select(_db.categoryBudgets).get();
    final accounts = await _db.select(_db.moneyAccounts).get();
    final subscriptions = await _db.select(_db.subscriptions).get();
    final ious = await _db.select(_db.iouEntries).get();
    final notes = await _db.select(_db.notes).get();

    var habitDetails = const <Map<String, Object?>>[];
    try {
      final rows = await _db.customSelect('SELECT * FROM habit_details').get();
      habitDetails = rows
          .map((r) => Map<String, Object?>.from(r.data))
          .toList();
    } catch (_) {
      // Optional table created on first habit detail write.
    }

    final prefs = await SharedPreferences.getInstance();
    final exportedPrefs = <String, String>{};
    for (final key in _portablePrefKeys) {
      final val = prefs.getString(key);
      if (val != null) {
        exportedPrefs[key] = val;
      }
    }

    final payload = <String, Object?>{
      'format': backupFormatId,
      'version': currentBackupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'tables': {
        'habits': habits
            .map(
              (h) => {
                'id': h.id,
                'title': h.title,
                'iconCodePoint': h.iconCodePoint,
                'colorValue': h.colorValue,
                'streakDays': h.streakDays,
                'isDoneToday': h.isDoneToday,
                'lastCompletedDate': h.lastCompletedDate,
                'createdAt': h.createdAt,
              },
            )
            .toList(),
        'habitDetails': habitDetails,
        'timelineItems': timeline
            .map(
              (t) => {
                'id': t.id,
                'time': t.time,
                'title': t.title,
                'category': t.category,
                'colorValue': t.colorValue,
                'iconCodePoint': t.iconCodePoint,
                'isDone': t.isDone,
                'action': t.action,
                'date': t.date,
              },
            )
            .toList(),
        'plannerItems': planner
            .map(
              (p) => {
                'id': p.id,
                'title': p.title,
                'date': p.date,
                'startTime': p.startTime,
                'endTime': p.endTime,
                'category': p.category,
                'colorValue': p.colorValue,
                'iconCodePoint': p.iconCodePoint,
                'isDone': p.isDone,
                'notes': p.notes,
                'repeatType': p.repeatType,
                'repeatDays': p.repeatDays,
                'endDate': p.endDate,
                'priority': p.priority,
                'reminderOffsetMinutes': p.reminderOffsetMinutes,
                'checklistJson': p.checklistJson,
                'completedDates': p.completedDates,
              },
            )
            .toList(),
        'transactions': transactions
            .map(
              (tx) => {
                'id': tx.id,
                'title': tx.title,
                'category': tx.category,
                'amount': tx.amount,
                'mode': tx.mode,
                'iconCodePoint': tx.iconCodePoint,
                'date': tx.date,
                'type': tx.type,
                'note': tx.note,
              },
            )
            .toList(),
        'budgetSettings': budgets
            .map(
              (b) => {
                'id': b.id,
                'monthlyBudget': b.monthlyBudget,
                'fixedBills': b.fixedBills,
                'currencyCode': b.currencyCode,
                'budgetAlertsEnabled': b.budgetAlertsEnabled,
                'moneyLockEnabled': b.moneyLockEnabled,
              },
            )
            .toList(),
        'categoryBudgets': categoryBudgets
            .map(
              (cb) => {
                'category': cb.category,
                'monthlyLimit': cb.monthlyLimit,
              },
            )
            .toList(),
        'moneyAccounts': accounts
            .map(
              (a) => {
                'name': a.name,
                'type': a.type,
                'balance': a.balance,
                'colorValue': a.colorValue,
                'iconCodePoint': a.iconCodePoint,
              },
            )
            .toList(),
        'subscriptions': subscriptions
            .map(
              (s) => {
                'name': s.name,
                'amount': s.amount,
                'renewalDate': s.renewalDate,
                'autoKillEnabled': s.autoKillEnabled,
                'iconCodePoint': s.iconCodePoint,
              },
            )
            .toList(),
        'iouEntries': ious
            .map(
              (i) => {
                'person': i.person,
                'amount': i.amount,
                'type': i.type,
                'note': i.note,
                'date': i.date,
                'isSettled': i.isSettled,
              },
            )
            .toList(),
        'notes': notes
            .map(
              (n) => {
                'title': n.title,
                'content': n.content,
                'colorValue': n.colorValue,
                'isPinned': n.isPinned,
                'tags': n.tags,
                'createdAt': n.createdAt,
                'updatedAt': n.updatedAt,
              },
            )
            .toList(),
      },
      'preferences': exportedPrefs,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<WorkspaceRestoreResult> restoreWorkspaceJson(String rawJson) async {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException(
        message: 'Please paste a valid Daily Life OS backup snapshot first.',
      );
    }
    if (trimmed.length > _maxPayloadBytes) {
      throw const ValidationException(
        message: 'That backup file is too large to import safely.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      throw const ValidationException(
        message:
            'That text is not a valid Daily Life OS backup. Please copy the full JSON snapshot and try again.',
      );
    }

    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != backupFormatId ||
        decoded['tables'] is! Map<String, dynamic>) {
      throw const ValidationException(
        message: 'This snapshot was not recognized as a Daily Life OS backup.',
      );
    }

    final tables = decoded['tables'] as Map<String, dynamic>;
    final habitsList = _asMapList(tables['habits']);
    final habitDetailsList = _asMapList(tables['habitDetails']);
    final timelineList = _asMapList(tables['timelineItems']);
    final plannerList = _asMapList(tables['plannerItems']);
    final txList = _asMapList(tables['transactions']);
    final budgetList = _asMapList(tables['budgetSettings']);
    final catBudgetList = _asMapList(tables['categoryBudgets']);
    final accountList = _asMapList(tables['moneyAccounts']);
    final subList = _asMapList(tables['subscriptions']);
    final iouList = _asMapList(tables['iouEntries']);
    final notesList = _asMapList(tables['notes']);

    await _db.transaction(() async {
      await _wipeCoreTables();

      for (final m in habitsList) {
        final id = _asInt(m['id']);
        await _db
            .into(_db.habits)
            .insert(
              HabitsCompanion.insert(
                id: id != null ? Value(id) : const Value.absent(),
                title: _asString(m['title'], fallback: 'Habit'),
                iconCodePoint: _asInt(m['iconCodePoint']) ?? 0xe57f,
                colorValue: _asInt(m['colorValue']) ?? 0xFF6366F1,
                streakDays: Value(_asInt(m['streakDays']) ?? 0),
                isDoneToday: Value(_asBool(m['isDoneToday'])),
                lastCompletedDate: Value(
                  _asNullableString(m['lastCompletedDate']),
                ),
                createdAt: _asString(
                  m['createdAt'],
                  fallback: DateTime.now().toIso8601String(),
                ),
              ),
            );
      }

      if (habitDetailsList.isNotEmpty) {
        await _db.customStatement('''
          CREATE TABLE IF NOT EXISTS habit_details (
            habit_id INTEGER PRIMARY KEY,
            description TEXT NOT NULL DEFAULT '',
            category TEXT NOT NULL DEFAULT 'Morning',
            schedule_type TEXT NOT NULL DEFAULT 'daily',
            repeat_days TEXT NOT NULL DEFAULT '1,2,3,4,5,6,7',
            reminder_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_time TEXT,
            completed_dates TEXT NOT NULL DEFAULT '',
            skipped_dates TEXT NOT NULL DEFAULT '',
            best_streak INTEGER NOT NULL DEFAULT 0
          )
        ''');
        for (final hd in habitDetailsList) {
          final hid = _asInt(hd['habit_id']);
          if (hid == null) continue;
          await _db.customStatement(
            '''
            INSERT OR REPLACE INTO habit_details (
              habit_id, description, category, schedule_type, repeat_days,
              reminder_enabled, reminder_time, completed_dates, skipped_dates, best_streak
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            [
              hid,
              _asString(hd['description']),
              _asString(hd['category'], fallback: 'Morning'),
              _asString(hd['schedule_type'], fallback: 'daily'),
              _asString(hd['repeat_days'], fallback: '1,2,3,4,5,6,7'),
              _asInt(hd['reminder_enabled']) ?? 0,
              _asNullableString(hd['reminder_time']),
              _asString(hd['completed_dates']),
              _asString(hd['skipped_dates']),
              _asInt(hd['best_streak']) ?? 0,
            ],
          );
        }
      }

      for (final m in timelineList) {
        await _db
            .into(_db.timelineItems)
            .insert(
              TimelineItemsCompanion.insert(
                time: _asString(m['time'], fallback: '09:00 AM'),
                title: _asString(m['title'], fallback: 'Timeline Task'),
                category: _asString(m['category'], fallback: 'Personal'),
                colorValue: _asInt(m['colorValue']) ?? 0xFF6366F1,
                iconCodePoint: _asInt(m['iconCodePoint']) ?? 0xe8b5,
                isDone: Value(_asBool(m['isDone'])),
                action: _asString(m['action'], fallback: 'Done'),
                date: _asString(
                  m['date'],
                  fallback: DateTime.now().toIso8601String().substring(0, 10),
                ),
              ),
            );
      }

      for (final m in plannerList) {
        await _db
            .into(_db.plannerItems)
            .insert(
              PlannerItemsCompanion.insert(
                title: _asString(m['title'], fallback: 'Reminder'),
                date: _asString(
                  m['date'],
                  fallback: DateTime.now().toIso8601String().substring(0, 10),
                ),
                startTime: Value(_asNullableString(m['startTime'])),
                endTime: Value(_asNullableString(m['endTime'])),
                category: _asString(m['category'], fallback: 'Personal'),
                colorValue: _asInt(m['colorValue']) ?? 0xFFF59E0B,
                iconCodePoint: _asInt(m['iconCodePoint']) ?? 0xe7f4,
                isDone: Value(_asBool(m['isDone'])),
                notes: Value(_asString(m['notes'])),
                repeatType: Value(_asString(m['repeatType'], fallback: 'none')),
                repeatDays: Value(_asString(m['repeatDays'])),
                endDate: Value(_asNullableString(m['endDate'])),
                priority: Value(_asString(m['priority'], fallback: 'medium')),
                reminderOffsetMinutes: Value(
                  _asInt(m['reminderOffsetMinutes']) ?? 0,
                ),
                checklistJson: Value(
                  _asString(m['checklistJson'], fallback: '[]'),
                ),
                completedDates: Value(_asString(m['completedDates'])),
              ),
            );
      }

      for (final m in txList) {
        final amt = _asDouble(m['amount']);
        if (amt <= 0) continue;
        await _db
            .into(_db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: _asString(m['title'], fallback: 'Transaction'),
                category: _asString(m['category'], fallback: 'other'),
                amount: amt,
                mode: _asString(m['mode'], fallback: 'UPI'),
                iconCodePoint: _asInt(m['iconCodePoint']) ?? 0xe8b0,
                date: _asString(
                  m['date'],
                  fallback: DateTime.now().toIso8601String(),
                ),
                type: Value(_asString(m['type'], fallback: 'expense')),
                note: Value(_asNullableString(m['note'])),
              ),
            );
      }

      for (final m in budgetList) {
        await _db
            .into(_db.budgetSettings)
            .insertOnConflictUpdate(
              BudgetSettingsCompanion.insert(
                id: Value(_asInt(m['id']) ?? 1),
                monthlyBudget: Value(
                  _asDouble(m['monthlyBudget'], fallback: 40000),
                ),
                fixedBills: Value(_asDouble(m['fixedBills'], fallback: 8000)),
                currencyCode: Value(
                  _asString(m['currencyCode'], fallback: 'INR'),
                ),
                budgetAlertsEnabled: Value(
                  _asBool(m['budgetAlertsEnabled'], fallback: true),
                ),
                moneyLockEnabled: Value(_asBool(m['moneyLockEnabled'])),
              ),
            );
      }

      for (final m in catBudgetList) {
        final cat = _asString(m['category']);
        if (cat.isEmpty) continue;
        await _db
            .into(_db.categoryBudgets)
            .insertOnConflictUpdate(
              CategoryBudgetsCompanion.insert(
                category: cat,
                monthlyLimit: Value(_asDouble(m['monthlyLimit'])),
              ),
            );
      }

      for (final m in accountList) {
        await _db
            .into(_db.moneyAccounts)
            .insert(
              MoneyAccountsCompanion.insert(
                name: _asString(m['name'], fallback: 'Account'),
                type: _asString(m['type'], fallback: 'cash'),
                balance: Value(_asDouble(m['balance'])),
                colorValue: _asInt(m['colorValue']) ?? 0xFF10B981,
                iconCodePoint: _asInt(m['iconCodePoint']) ?? 0xe850,
              ),
            );
      }

      for (final m in subList) {
        final amt = _asDouble(m['amount']);
        if (amt <= 0) continue;
        await _db
            .into(_db.subscriptions)
            .insert(
              SubscriptionsCompanion.insert(
                name: _asString(m['name'], fallback: 'Subscription'),
                amount: amt,
                renewalDate: _asString(
                  m['renewalDate'],
                  fallback: DateTime.now().toIso8601String(),
                ),
                autoKillEnabled: Value(_asBool(m['autoKillEnabled'])),
                iconCodePoint: _asInt(m['iconCodePoint']) ?? 0xe863,
              ),
            );
      }

      for (final m in iouList) {
        final amt = _asDouble(m['amount']);
        if (amt <= 0) continue;
        await _db
            .into(_db.iouEntries)
            .insert(
              IouEntriesCompanion.insert(
                person: _asString(m['person'], fallback: 'Contact'),
                amount: amt,
                type: _asString(m['type'], fallback: 'lent'),
                note: _asString(m['note']),
                date: _asString(
                  m['date'],
                  fallback: DateTime.now().toIso8601String(),
                ),
                isSettled: Value(_asBool(m['isSettled'])),
              ),
            );
      }

      for (final m in notesList) {
        final nowIso = DateTime.now().toIso8601String();
        await _db
            .into(_db.notes)
            .insert(
              NotesCompanion.insert(
                title: _asString(m['title']),
                content: _asString(m['content']),
                colorValue: _asInt(m['colorValue']) ?? 0xFF0EA5E9,
                isPinned: Value(_asBool(m['isPinned'])),
                tags: Value(_asString(m['tags'])),
                createdAt: _asString(m['createdAt'], fallback: nowIso),
                updatedAt: _asString(m['updatedAt'], fallback: nowIso),
              ),
            );
      }
    });

    final prefsMap = decoded['preferences'];
    if (prefsMap is Map<String, dynamic>) {
      final prefs = await SharedPreferences.getInstance();
      for (final key in _portablePrefKeys) {
        final val = prefsMap[key];
        if (val is String) {
          await prefs.setString(key, val);
        }
      }
    }

    syncBus?.notifyAll(origin: 'workspace_restore');

    return WorkspaceRestoreResult(
      habitsRestored: habitsList.length,
      tasksRestored: plannerList.length,
      transactionsRestored: txList.length,
      notesRestored: notesList.length,
    );
  }

  /// Exports the full workspace JSON encoded as UTF-8 bytes for encrypted
  /// backup upload.
  Future<Uint8List> exportWorkspaceBytes() async {
    final json = await exportWorkspaceJson();
    return Uint8List.fromList(utf8.encode(json));
  }

  /// Decodes UTF-8 JSON [bytes] and restores the workspace through
  /// [restoreWorkspaceJson] so encrypted backups share the exact same format.
  Future<WorkspaceRestoreResult> restoreWorkspaceBytes(Uint8List bytes) {
    final rawJson = utf8.decode(bytes);
    return restoreWorkspaceJson(rawJson);
  }

  /// Clears seeded/demo workspace entries so the user starts with a clean slate
  /// while keeping their Profile appearance and currency preferences intact.
  Future<void> clearSampleDataAndStartFresh() async {
    await _db.transaction(() async {
      await _wipeCoreTables();
      await _db
          .into(_db.budgetSettings)
          .insertOnConflictUpdate(
            BudgetSettingsCompanion.insert(
              id: const Value(1),
              monthlyBudget: const Value(40000),
              fixedBills: const Value(8000),
            ),
          );
    });

    final prefs = await SharedPreferences.getInstance();
    for (final key in _portablePrefKeys) {
      await prefs.remove(key);
    }

    try {
      await _notifications?.cancelAllNotifications();
    } catch (_) {}

    syncBus?.notifyAll(origin: 'workspace_start_fresh');
  }

  Future<void> _wipeCoreTables() async {
    await _db.delete(_db.habits).go();
    try {
      await _db.customStatement('DELETE FROM habit_details');
    } catch (_) {}
    await _db.delete(_db.timelineItems).go();
    await _db.delete(_db.plannerItems).go();
    await _db.delete(_db.transactions).go();
    await _db.delete(_db.categoryBudgets).go();
    await _db.delete(_db.moneyAccounts).go();
    await _db.delete(_db.subscriptions).go();
    await _db.delete(_db.iouEntries).go();
    await _db.delete(_db.notes).go();
  }

  static List<Map<String, dynamic>> _asMapList(Object? raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  static String _asString(Object? v, {String fallback = ''}) =>
      v is String ? v : fallback;

  static String? _asNullableString(Object? v) => v is String ? v : null;

  static int? _asInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double _asDouble(Object? v, {double fallback = 0.0}) {
    final parsed = switch (v) {
      num() => v.toDouble(),
      String() => double.tryParse(v),
      _ => null,
    };
    if (parsed == null || !parsed.isFinite) return fallback;
    return parsed;
  }

  static bool _asBool(Object? v, {bool fallback = false}) {
    if (v is bool) return v;
    if (v is int) return v != 0;
    return fallback;
  }
}
