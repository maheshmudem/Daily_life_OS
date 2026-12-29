import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/services/bank_sms_transaction_parser.dart';

/// Persists and caches user-learned merchant -> category/mode mappings in the
/// Drift v6 `MerchantRules` table (approval-first Copilot Money style).
class MerchantRulesService {
  final AppDatabase _db;
  Map<String, MerchantRuleMemory>? _cache;

  MerchantRulesService(this._db);

  Future<Map<String, MerchantRuleMemory>> loadRules() async {
    if (_cache != null) return _cache!;
    final rows = await _db.select(_db.merchantRules).get();
    final map = <String, MerchantRuleMemory>{};
    for (final row in rows) {
      map[row.normalizedMerchant] = MerchantRuleMemory(
        normalizedMerchant: row.normalizedMerchant,
        displayTitle: row.displayTitle,
        categoryKey: row.categoryKey,
        defaultMode: row.defaultMode,
        usageCount: row.usageCount,
      );
    }
    _cache = map;
    return map;
  }

  /// Synchronous snapshot if rules have already been loaded.
  Map<String, MerchantRuleMemory> get cachedRules => _cache ?? const {};

  /// Records or updates a learned merchant rule whenever the user saves a
  /// transaction with a recognizable merchant name.
  Future<void> learnRule({
    required String displayTitle,
    required String categoryKey,
    required String defaultMode,
  }) async {
    final normalized = BankSmsTransactionParser.normalizeMerchantKey(
      displayTitle,
    );
    if (normalized.length < 3) return;
    // Skip generic fallback titles
    if (const {
      'quick expense',
      'upi payment',
      'bank credit',
      'card upi payment',
      'monthly salary',
      'expense',
      'income',
    }.contains(normalized)) {
      return;
    }

    final existing = await (_db.select(
      _db.merchantRules,
    )..where((t) => t.normalizedMerchant.equals(normalized))).getSingleOrNull();

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final nextCount = (existing?.usageCount ?? 0) + 1;

    await _db
        .into(_db.merchantRules)
        .insertOnConflictUpdate(
          MerchantRulesCompanion(
            id: existing != null ? Value(existing.id) : const Value.absent(),
            normalizedMerchant: Value(normalized),
            displayTitle: Value(displayTitle.trim()),
            categoryKey: Value(categoryKey),
            defaultMode: Value(defaultMode),
            usageCount: Value(nextCount),
            updatedAtMs: Value(nowMs),
          ),
        );

    final updated = Map<String, MerchantRuleMemory>.from(_cache ?? const {});
    updated[normalized] = MerchantRuleMemory(
      normalizedMerchant: normalized,
      displayTitle: displayTitle.trim(),
      categoryKey: categoryKey,
      defaultMode: defaultMode,
      usageCount: nextCount,
    );
    _cache = updated;
  }

  void invalidateCache() {
    _cache = null;
  }
}
