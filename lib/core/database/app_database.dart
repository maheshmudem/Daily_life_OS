import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../monitoring/app_monitor.dart';

part 'app_database.g.dart';

// ─── HABITS TABLE ────────────────────────────────────────────────────────────
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get iconCodePoint => integer()();
  IntColumn get colorValue => integer()();
  IntColumn get streakDays => integer().withDefault(const Constant(0))();
  BoolColumn get isDoneToday => boolean().withDefault(const Constant(false))();
  TextColumn get lastCompletedDate => text().nullable()();
  TextColumn get createdAt => text()();
  // v5 sync metadata
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── HABIT DETAILS TABLE (promoted from raw SQL in v5) ───────────────────────
class HabitDetails extends Table {
  IntColumn get habitId => integer()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('Morning'))();
  TextColumn get scheduleType => text().withDefault(const Constant('daily'))();
  TextColumn get repeatDays =>
      text().withDefault(const Constant('1,2,3,4,5,6,7'))();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get reminderTime => text().nullable()();
  TextColumn get completedDates => text().withDefault(const Constant(''))();
  TextColumn get skippedDates => text().withDefault(const Constant(''))();
  IntColumn get bestStreak => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {habitId};
}

// ─── TIMELINE ITEMS TABLE ────────────────────────────────────────────────────
class TimelineItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get time => text()();
  TextColumn get title => text()();
  TextColumn get category => text()();
  IntColumn get colorValue => integer()();
  IntColumn get iconCodePoint => integer()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  TextColumn get action => text()();
  TextColumn get date => text()(); // ISO8601 date
  // v5 sync metadata
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── TRANSACTIONS TABLE ──────────────────────────────────────────────────────
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get category => text()();
  RealColumn get amount => real()();
  TextColumn get mode => text()(); // UPI / Card / Cash
  IntColumn get iconCodePoint => integer()();
  TextColumn get date => text()(); // ISO8601
  TextColumn get type =>
      text().withDefault(const Constant('expense'))(); // expense / income
  TextColumn get note => text().nullable()(); // v3: optional free-text note
  // v5: automatic account balance ledger sync + receipt link + sync metadata
  IntColumn get accountId => integer().nullable()();
  TextColumn get receiptAttachmentUuid => text().nullable()();
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── BUDGET SETTINGS TABLE ───────────────────────────────────────────────────
class BudgetSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  RealColumn get monthlyBudget => real().withDefault(const Constant(40000))();
  RealColumn get fixedBills => real().withDefault(const Constant(8000))();
  // v3: Money module preferences (single-row settings)
  TextColumn get currencyCode => text().withDefault(const Constant('INR'))();
  BoolColumn get budgetAlertsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get moneyLockEnabled =>
      boolean().withDefault(const Constant(false))();
  // v5 sync metadata
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

// ─── SUBSCRIPTIONS TABLE ─────────────────────────────────────────────────────
class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get amount => real()();
  TextColumn get renewalDate => text()(); // ISO8601
  BoolColumn get autoKillEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get iconCodePoint => integer()();
  // v5 sync metadata
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── IOU ENTRIES TABLE ───────────────────────────────────────────────────────
class IouEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get person => text()();
  RealColumn get amount => real()();
  TextColumn get type => text()(); // 'lent' / 'borrowed'
  TextColumn get note => text()();
  TextColumn get date => text()(); // ISO8601
  BoolColumn get isSettled => boolean().withDefault(const Constant(false))();
  // v5 sync metadata
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── NOTES TABLE ─────────────────────────────────────────────────────────────
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  IntColumn get colorValue => integer()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  // v5: audio memo path + entity cross-link + sync metadata
  TextColumn get audioPath => text().nullable()();
  TextColumn get linkedEntityRef => text().nullable()();
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── PLANNER ITEMS TABLE ─────────────────────────────────────────────────────
class PlannerItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get date => text()(); // ISO8601 date
  TextColumn get startTime => text().nullable()();
  TextColumn get endTime => text().nullable()();
  TextColumn get category => text()();
  IntColumn get colorValue => integer()();
  IntColumn get iconCodePoint => integer()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get repeatType => text().withDefault(
    const Constant('none'),
  )(); // 'none', 'daily', 'weekdays', 'weekly', 'monthly'
  TextColumn get repeatDays => text().withDefault(
    const Constant(''),
  )(); // e.g. '1,3,5' for Mon, Wed, Fri
  TextColumn get endDate =>
      text().nullable()(); // ISO8601 date or null (forever)
  TextColumn get priority => text().withDefault(
    const Constant('medium'),
  )(); // 'low', 'medium', 'high', 'urgent'
  IntColumn get reminderOffsetMinutes =>
      integer().withDefault(const Constant(0))(); // 0, 5, 15, 30, 60, 1440
  TextColumn get checklistJson =>
      text().withDefault(const Constant('[]'))(); // JSON array of subtasks
  TextColumn get completedDates =>
      text().withDefault(const Constant(''))(); // Comma-separated ISO dates
  // v5 sync metadata
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── CATEGORY BUDGETS TABLE (v3) ─────────────────────────────────────────────
class CategoryBudgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category =>
      text().unique()(); // MoneyCategory key, e.g. 'food'
  RealColumn get monthlyLimit => real().withDefault(const Constant(0))();
  // v5 sync metadata
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── MONEY ACCOUNTS TABLE (v3) ───────────────────────────────────────────────
class MoneyAccounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // 'cash' / 'savings' / 'investment'
  RealColumn get balance => real().withDefault(const Constant(0))();
  IntColumn get colorValue => integer()();
  IntColumn get iconCodePoint => integer()();
  // v5 sync metadata
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── POMODORO SESSIONS TABLE (v5) ────────────────────────────────────────────
class PomodoroSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get taskTitle => text().withDefault(const Constant('Focus'))();
  IntColumn get durationMinutes => integer()();
  TextColumn get mode => text().withDefault(const Constant('focus'))();
  TextColumn get completedAt => text()(); // ISO8601
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── COUNTDOWNS TABLE (v5) ───────────────────────────────────────────────────
class Countdowns extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get targetDate => text()(); // ISO8601
  TextColumn get category => text().withDefault(const Constant('Milestone'))();
  IntColumn get colorValue => integer()();
  IntColumn get iconCodePoint => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get remindDaysBefore => integer().withDefault(const Constant(7))();
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── ENCRYPTED VAULT ITEMS TABLE (v5) ────────────────────────────────────────
class VaultItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get itemType => text()(); // 'password' | 'document' | 'note'
  TextColumn get title => text()();
  TextColumn get category => text()();
  IntColumn get iconCodePoint => integer()();
  // AES-256-GCM serialized JSON envelope holding username, password, URL,
  // notes, TOTP secret, or document details (zero plaintext secrets stored).
  TextColumn get encryptedPayload => text()();
  TextColumn get expiryDateIso => text().nullable()();
  BoolColumn get isExpiringSoon =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get hasReminder => boolean().withDefault(const Constant(false))();
  BoolColumn get isDecoy => boolean().withDefault(const Constant(false))();
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── ENCRYPTED VAULT ATTACHMENTS TABLE (v5) ──────────────────────────────────
class VaultAttachments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vaultItemId => integer().nullable()();
  IntColumn get transactionId => integer().nullable()();
  TextColumn get fileName => text()();
  TextColumn get mimeType => text()();
  IntColumn get byteSize => integer().withDefault(const Constant(0))();
  TextColumn get localEncPath => text().nullable()();
  TextColumn get blobUuid => text().nullable()();
  TextColumn get ivBase64 => text()();
  TextColumn get authTagBase64 => text()();
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── SYNC OUTBOX TABLE (v5) ──────────────────────────────────────────────────
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityUuid => text()();
  TextColumn get operation => text()(); // 'upsert' | 'delete'
  TextColumn get payloadJson => text()();
  TextColumn get hlcTimestamp => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
}

// ─── LEARNED MERCHANT RULES TABLE (v6) ───────────────────────────────────────
class MerchantRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get normalizedMerchant => text().unique()();
  TextColumn get displayTitle => text()();
  TextColumn get categoryKey => text()();
  TextColumn get defaultMode => text().withDefault(const Constant('UPI'))();
  IntColumn get usageCount => integer().withDefault(const Constant(1))();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
}

// ─── SAVINGS POCKETS & LIFE GOALS TABLE (v6) ─────────────────────────────────
class LifeGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get kind => text()(); // 'financial' | 'milestone'
  RealColumn get targetAmount => real().withDefault(const Constant(0))();
  RealColumn get savedAmount => real().withDefault(const Constant(0))();
  RealColumn get monthlyContribution => real().withDefault(const Constant(0))();
  TextColumn get targetDateIso => text().nullable()();
  IntColumn get linkedHabitId => integer().nullable()();
  BoolColumn get roundUpEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get colorValue => integer()();
  IntColumn get iconCodePoint => integer()();
  TextColumn get syncUuid => text().nullable()();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer().nullable()();
  BoolColumn get syncDirty => boolean().withDefault(const Constant(false))();
}

// ─── DAILY ENERGY & FOCUS INTENTION LOGS TABLE (v6) ──────────────────────────
class DailyEnergyLogs extends Table {
  TextColumn get dateIso => text()(); // 'YYYY-MM-DD'
  IntColumn get energyLevel => integer()(); // 1=Low, 2=Steady, 3=High
  TextColumn get focusIntention => text().withDefault(const Constant(''))();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {dateIso};
}

// ─── PERSONAL AUTOMATION RULES TABLE (v6) ────────────────────────────────────
class AutomationRules extends Table {
  TextColumn get ruleKey => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get configJson => text().withDefault(const Constant('{}'))();
  IntColumn get lastTriggeredAtMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {ruleKey};
}

// ─── DATABASE ────────────────────────────────────────────────────────────────
@DriftDatabase(
  tables: [
    Habits,
    HabitDetails,
    TimelineItems,
    Transactions,
    BudgetSettings,
    Subscriptions,
    IouEntries,
    Notes,
    PlannerItems,
    CategoryBudgets,
    MoneyAccounts,
    PomodoroSessions,
    Countdowns,
    VaultItems,
    VaultAttachments,
    SyncOutbox,
    MerchantRules,
    LifeGoals,
    DailyEnergyLogs,
    AutomationRules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      await _ensureSchemaIntegrity(m);
    },
    beforeOpen: (details) async {
      if (!details.wasCreated) {
        await _ensureSchemaIntegrity(createMigrator());
      }
    },
  );

  /// Idempotently creates any missing tables and adds any missing columns
  /// across all schema versions so partial or interrupted SQLite migrations
  /// never fail with `duplicate column name` or `table already exists`.
  Future<void> _ensureSchemaIntegrity(Migrator m) async {
    final existingTables = await _allExistingTableNames();
    final tablesToInspect = <TableInfo<Table, Object?>>[];

    for (final table in allTables) {
      if (!existingTables.contains(table.actualTableName.toLowerCase())) {
        try {
          await m.createTable(table);
        } catch (_) {}
      } else {
        tablesToInspect.add(table);
      }
    }

    if (tablesToInspect.isEmpty) return;

    final columnSets = await Future.wait(
      tablesToInspect.map((t) => _existingColumns(t.actualTableName)),
    );

    for (var i = 0; i < tablesToInspect.length; i++) {
      final table = tablesToInspect[i];
      final existingColumns = columnSets[i];
      for (final column in table.$columns) {
        if (!existingColumns.contains(column.$name.toLowerCase())) {
          try {
            await m.addColumn(table, column);
          } catch (_) {}
        }
      }
    }
  }

  Future<Set<String>> _allExistingTableNames() async {
    final rows = await customSelect(
      "SELECT LOWER(name) AS name FROM sqlite_master WHERE type = 'table'",
    ).get();
    return rows.map((row) => row.read<String>('name')).toSet();
  }

  Future<Set<String>> _existingColumns(String tableName) async {
    final rows = await customSelect('PRAGMA table_info("$tableName")').get();
    return rows.map((row) => row.read<String>('name').toLowerCase()).toSet();
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'daily_life_os',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
        onResult: (result) {
          if (result.missingFeatures.isNotEmpty) {
            AppMonitor.instance.recordBreadcrumb(
              category: 'database.web',
              message:
                  'Drift Web using ${result.chosenImplementation} (missing: ${result.missingFeatures})',
            );
          }
        },
      ),
    );
  }
}
