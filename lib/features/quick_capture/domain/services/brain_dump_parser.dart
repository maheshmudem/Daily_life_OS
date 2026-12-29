import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../money/domain/services/bank_sms_transaction_parser.dart';
import '../entities/quick_capture_entities.dart';
import 'quick_capture_intent_parser.dart';

/// Extended intent kind supporting Multi-Intent Brain Dumps (including IOUs).
enum BrainDumpItemKind { expense, income, reminder, habit, note, iou }

/// A single actionable ghost-card draft extracted from a multi-clause brain dump.
@immutable
class BrainDumpDraftItem extends Equatable {
  final String id;
  final BrainDumpItemKind kind;
  final String title;
  final String rawClause;
  final double? amount;
  final String? categoryKey;
  final String? paymentMode;
  final DateTime? targetDate;
  final String? timeLabel;
  final String priority;
  final String? noteTag;
  final String? iouPerson;
  final bool iouIsLent;
  final bool matchedLearnedRule;

  const BrainDumpDraftItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.rawClause,
    this.amount,
    this.categoryKey,
    this.paymentMode,
    this.targetDate,
    this.timeLabel,
    this.priority = 'medium',
    this.noteTag,
    this.iouPerson,
    this.iouIsLent = true,
    this.matchedLearnedRule = false,
  });

  DetectedIntent get asDetectedIntent => switch (kind) {
    BrainDumpItemKind.expense ||
    BrainDumpItemKind.income ||
    BrainDumpItemKind.iou => DetectedIntent.expense,
    BrainDumpItemKind.reminder => DetectedIntent.reminder,
    BrainDumpItemKind.habit => DetectedIntent.habit,
    BrainDumpItemKind.note => DetectedIntent.note,
  };

  @override
  List<Object?> get props => [
    id,
    kind,
    title,
    rawClause,
    amount,
    categoryKey,
    paymentMode,
    targetDate,
    timeLabel,
    priority,
    noteTag,
    iouPerson,
    iouIsLent,
    matchedLearnedRule,
  ];
}

/// Pure-Dart multi-intent natural language parser ("Brain Dump Engine").
///
/// Splits unstructured multi-item thoughts or pasted bank/UPI alerts into clean,
/// typed [BrainDumpDraftItem] ghost-cards in `<1ms` on-device.
class BrainDumpParser {
  final QuickCaptureIntentParser singleParser;
  final BankSmsTransactionParser smsParser;

  const BrainDumpParser({
    this.singleParser = const QuickCaptureIntentParser(),
    this.smsParser = const BankSmsTransactionParser(),
  });

  static final RegExp _iouLentRegex = RegExp(
    r'\b(?:lent|gave)\s+[₹$€£]?\s*(\d+(?:,\d{3})*(?:\.\d{1,2})?)\s+(?:to\s+)?([A-Za-z][A-Za-z\s]{1,24}?)(?:\s+(?:for|on|today|tomorrow)\b|$)',
    caseSensitive: false,
  );

  static final RegExp _iouBorrowedRegex = RegExp(
    r'\b(?:borrowed|owe|took)\s+[₹$€£]?\s*(\d+(?:,\d{3})*(?:\.\d{1,2})?)\s+(?:from\s+)?([A-Za-z][A-Za-z\s]{1,24}?)(?:\s+(?:for|on|today|tomorrow)\b|$)',
    caseSensitive: false,
  );

  static final RegExp _inHoursRegex = RegExp(
    r'\bin\s+(\d{1,2})\s*(?:hours?|hrs?)\b',
    caseSensitive: false,
  );

  static final RegExp _inDaysRegex = RegExp(
    r'\bin\s+(\d{1,2})\s*days?\b',
    caseSensitive: false,
  );

  static final RegExp _nextWeekdayRegex = RegExp(
    r'\b(?:next\s+)?(monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tue|wed|thu|fri|sat|sun)\b',
    caseSensitive: false,
  );

  static const Map<String, int> _weekdayMap = {
    'monday': DateTime.monday,
    'mon': DateTime.monday,
    'tuesday': DateTime.tuesday,
    'tue': DateTime.tuesday,
    'wednesday': DateTime.wednesday,
    'wed': DateTime.wednesday,
    'thursday': DateTime.thursday,
    'thu': DateTime.thursday,
    'friday': DateTime.friday,
    'fri': DateTime.friday,
    'saturday': DateTime.saturday,
    'sat': DateTime.saturday,
    'sunday': DateTime.sunday,
    'sun': DateTime.sunday,
  };

  /// Splits and parses [rawInput] into one or more [BrainDumpDraftItem]s.
  List<BrainDumpDraftItem> parseAll(
    String rawInput, {
    DateTime? now,
    Map<String, MerchantRuleMemory> learnedRules = const {},
  }) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return const [];
    final refNow = now ?? DateTime.now();

    // Fast path: whole input is a single Bank / UPI SMS alert
    if (smsParser.looksLikeBankAlert(trimmed)) {
      final sms = smsParser.parse(trimmed, learnedRules: learnedRules);
      if (sms != null) {
        return [
          BrainDumpDraftItem(
            id: 'draft_0',
            kind: sms.isIncome
                ? BrainDumpItemKind.income
                : BrainDumpItemKind.expense,
            title: sms.merchantTitle,
            rawClause: trimmed,
            amount: sms.amount,
            categoryKey: sms.categoryKey,
            paymentMode: sms.paymentMode,
            targetDate: sms.parsedDate ?? refNow,
            matchedLearnedRule: sms.matchedLearnedRule,
          ),
        ];
      }
    }

    final clauses = _splitClauses(trimmed);
    final drafts = <BrainDumpDraftItem>[];

    for (var i = 0; i < clauses.length; i++) {
      final clause = clauses[i];
      final draft = _parseClause(
        clause,
        index: i,
        refNow: refNow,
        learnedRules: learnedRules,
      );
      if (draft != null) {
        drafts.add(draft);
      }
    }
    return drafts;
  }

  /// Splits multi-item text safely without breaking numbers (`1,500`) or
  /// short noun pairs (`coffee and toast`).
  List<String> _splitClauses(String input) {
    // 1. Split hard delimiters first (newlines and semicolons)
    final majorParts = input
        .split(RegExp(r'[\r\n;]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final result = <String>[];
    // Split on conjunctions ONLY when followed by an action/intent verb or tag
    final intentSplitter = RegExp(
      r'(?:,\s*(?:and\s+)?|\s+and\s+|\s+also\s+|\s+then\s+)(?=(?:remind|call|pay|paid|spent|bought|earned|received|lent|gave|borrowed|owe|note|idea|habit|routine|buy|add|schedule|book|send|check|email|meet|meeting|@))',
      caseSensitive: false,
    );

    for (final part in majorParts) {
      // Remove leading bullet markers ("- ", "• ", "1. ")
      final stripped = part.replaceFirst(RegExp(r'^(?:[-•*]|\d+[.)])\s*'), '');
      final subParts = stripped
          .split(intentSplitter)
          .map((s) => s.trim())
          .where((s) => s.length >= 2);
      result.addAll(subParts);
    }

    return result.isEmpty ? [input] : result;
  }

  BrainDumpDraftItem? _parseClause(
    String clause, {
    required int index,
    required DateTime refNow,
    required Map<String, MerchantRuleMemory> learnedRules,
  }) {
    final trimmed = clause.trim();
    if (trimmed.isEmpty) return null;

    // 1. Bank/UPI SMS alert inside a multi-line paste
    if (smsParser.looksLikeBankAlert(trimmed)) {
      final sms = smsParser.parse(trimmed, learnedRules: learnedRules);
      if (sms != null) {
        return BrainDumpDraftItem(
          id: 'draft_$index',
          kind: sms.isIncome
              ? BrainDumpItemKind.income
              : BrainDumpItemKind.expense,
          title: sms.merchantTitle,
          rawClause: trimmed,
          amount: sms.amount,
          categoryKey: sms.categoryKey,
          paymentMode: sms.paymentMode,
          targetDate: sms.parsedDate ?? refNow,
          matchedLearnedRule: sms.matchedLearnedRule,
        );
      }
    }

    // 2. IOU detection ("lent 500 to Rahul", "borrowed 800 from Priya")
    final lentMatch = _iouLentRegex.firstMatch(trimmed);
    if (lentMatch != null) {
      final amt = double.tryParse(lentMatch.group(1)!.replaceAll(',', ''));
      final person = _capitalizeWords(lentMatch.group(2)!.trim());
      if (amt != null && amt > 0 && person.isNotEmpty) {
        return BrainDumpDraftItem(
          id: 'draft_$index',
          kind: BrainDumpItemKind.iou,
          title: 'Lent to $person',
          rawClause: trimmed,
          amount: amt,
          iouPerson: person,
          iouIsLent: true,
          targetDate: refNow,
        );
      }
    }

    final borrowedMatch = _iouBorrowedRegex.firstMatch(trimmed);
    if (borrowedMatch != null) {
      final amt = double.tryParse(borrowedMatch.group(1)!.replaceAll(',', ''));
      final person = _capitalizeWords(borrowedMatch.group(2)!.trim());
      if (amt != null && amt > 0 && person.isNotEmpty) {
        return BrainDumpDraftItem(
          id: 'draft_$index',
          kind: BrainDumpItemKind.iou,
          title: 'Borrowed from $person',
          rawClause: trimmed,
          amount: amt,
          iouPerson: person,
          iouIsLent: false,
          targetDate: refNow,
        );
      }
    }

    // 3. Standard single-clause NLP + natural relative date + learned merchant
    final base = singleParser.parse(trimmed);
    final lower = trimmed.toLowerCase();

    // Guard: "remind me to pay electricity bill 2400 tomorrow" is a REMINDER,
    // not an already-paid expense!
    final explicitReminderLead = RegExp(
      r'^(?:remind(?:\s+me)?|todo|task|schedule|call|meet|send|email)\b',
      caseSensitive: false,
    ).hasMatch(trimmed);

    final hasPaymentToken = RegExp(
      r'\b(?:upi|gpay|phonepe|paytm|card|credit|debit|cash|neft|imps)\b',
      caseSensitive: false,
    ).hasMatch(trimmed);
    final hasExpenseNoun = RegExp(
      r'\b(?:lunch|dinner|breakfast|coffee|tea|snack|uber|ola|cab|auto|metro|petrol|fuel|grocer(?:y|ies)|rent|electricity|wifi|bill|swiggy|zomato|amazon|flipkart|medicine|pharmacy)\b',
      caseSensitive: false,
    ).hasMatch(trimmed);
    final bareAmountMatch = RegExp(
      r'(?:₹|rs\.?\s*|\$|€|£)?\b(\d+(?:,\d{3})*(?:\.\d{1,2})?)\b',
      caseSensitive: false,
    ).firstMatch(trimmed);
    final hasShorthandExpense =
        !explicitReminderLead &&
        (base.extractedAmount != null || bareAmountMatch != null) &&
        (hasPaymentToken || hasExpenseNoun);

    final effectiveIntent = explicitReminderLead
        ? DetectedIntent.reminder
        : (hasShorthandExpense ? DetectedIntent.expense : base.detectedIntent);

    final resolvedSchedule = _resolveRelativeDateTime(
      trimmed,
      refNow: refNow,
      fallbackTime: base.extractedTime,
      isTomorrowFlag: base.isTomorrow,
    );

    if (effectiveIntent == DetectedIntent.expense) {
      final rawAmt =
          base.extractedAmount ??
          bareAmountMatch?.group(1)?.replaceAll(',', '');
      final amount = double.tryParse(rawAmt ?? '');
      final cleanTitle = _cleanExpenseTitle(trimmed);
      final normalized = BankSmsTransactionParser.normalizeMerchantKey(
        cleanTitle,
      );
      MerchantRuleMemory? rule = learnedRules[normalized];
      if (rule == null) {
        for (final entry in learnedRules.entries) {
          if (entry.key.length >= 3 && lower.contains(entry.key)) {
            rule = entry.value;
            break;
          }
        }
      }

      return BrainDumpDraftItem(
        id: 'draft_$index',
        kind: (base.isIncome ?? false)
            ? BrainDumpItemKind.income
            : BrainDumpItemKind.expense,
        title: rule?.displayTitle ?? cleanTitle,
        rawClause: trimmed,
        amount: amount,
        categoryKey:
            rule?.categoryKey ??
            base.expenseCategory ??
            _inferShorthandCategory(lower),
        paymentMode:
            rule?.defaultMode ??
            base.paymentMode ??
            _inferShorthandPaymentMode(lower),
        targetDate: resolvedSchedule.date,
        matchedLearnedRule: rule != null,
      );
    }

    if (effectiveIntent == DetectedIntent.habit) {
      final clean = trimmed
          .replaceFirst(
            RegExp(
              r'^(?:add\s+habit|new\s+habit|habit|routine)\s*[:\-]?\s*',
              caseSensitive: false,
            ),
            '',
          )
          .trim();
      return BrainDumpDraftItem(
        id: 'draft_$index',
        kind: BrainDumpItemKind.habit,
        title: _capitalizeFirst(clean.isEmpty ? trimmed : clean),
        rawClause: trimmed,
      );
    }

    if (effectiveIntent == DetectedIntent.note) {
      final clean = trimmed
          .replaceFirst(
            RegExp(
              r'^(?:add\s+note|note|idea)\s*[:\-]?\s*',
              caseSensitive: false,
            ),
            '',
          )
          .trim();
      final customTag = RegExp(r'@(\w+)').firstMatch(trimmed);
      final tag =
          base.noteTag ??
          (customTag != null
              ? '@${_capitalizeFirst(customTag.group(1)!)}'
              : null);
      return BrainDumpDraftItem(
        id: 'draft_$index',
        kind: BrainDumpItemKind.note,
        title: _capitalizeFirst(clean.isEmpty ? trimmed : clean),
        rawClause: trimmed,
        noteTag: tag,
      );
    }

    // Reminder default
    final cleanReminder = trimmed
        .replaceFirst(
          RegExp(
            r'^(?:remind\s+me\s+to|remind\s+to|remind\s+me|remind|todo|task)\s*[:\-]?\s*',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
    return BrainDumpDraftItem(
      id: 'draft_$index',
      kind: BrainDumpItemKind.reminder,
      title: _capitalizeFirst(cleanReminder.isEmpty ? trimmed : cleanReminder),
      rawClause: trimmed,
      amount: double.tryParse(base.extractedAmount ?? ''),
      targetDate: resolvedSchedule.date,
      timeLabel: resolvedSchedule.timeLabel,
      priority: base.reminderPriority ?? 'medium',
    );
  }

  ({DateTime date, String timeLabel}) _resolveRelativeDateTime(
    String raw, {
    required DateTime refNow,
    String? fallbackTime,
    bool? isTomorrowFlag,
  }) {
    var targetDate = DateTime(refNow.year, refNow.month, refNow.day);
    var timeLabel = fallbackTime ?? '09:00 AM';

    final inHours = _inHoursRegex.firstMatch(raw);
    if (inHours != null) {
      final hrs = int.tryParse(inHours.group(1)!) ?? 1;
      final dt = refNow.add(Duration(hours: hrs));
      targetDate = DateTime(dt.year, dt.month, dt.day);
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      final h12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
      timeLabel =
          '${h12.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period';
      return (date: targetDate, timeLabel: timeLabel);
    }

    final inDays = _inDaysRegex.firstMatch(raw);
    if (inDays != null) {
      final days = int.tryParse(inDays.group(1)!) ?? 1;
      targetDate = targetDate.add(Duration(days: days));
      return (date: targetDate, timeLabel: timeLabel);
    }

    if (isTomorrowFlag == true) {
      targetDate = targetDate.add(const Duration(days: 1));
      return (date: targetDate, timeLabel: timeLabel);
    }

    final wdMatch = _nextWeekdayRegex.firstMatch(raw);
    if (wdMatch != null) {
      final desired = _weekdayMap[wdMatch.group(1)!.toLowerCase()];
      if (desired != null) {
        var delta = (desired - refNow.weekday) % 7;
        if (delta <= 0) delta += 7;
        targetDate = targetDate.add(Duration(days: delta));
      }
    }

    return (date: targetDate, timeLabel: timeLabel);
  }

  String _cleanExpenseTitle(String raw) {
    final cleaned = raw
        .replaceFirst(
          RegExp(
            r'^(?:spent|paid|bought|earned|received|cost)\s+',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(
          RegExp(
            r'(?:₹|rs\.?\s*|\$|€|£)?\d+(?:,\d{3})*(?:\.\d{1,2})?\s*',
            caseSensitive: false,
          ),
          '',
        )
        .replaceFirst(
          RegExp(r'^(?:on|for|at|from|via|by)\s+', caseSensitive: false),
          '',
        )
        .replaceAll(
          RegExp(
            r'\b(?:(?:via|by)\s+)?(?:upi|gpay|phonepe|paytm|cash|card|bank|neft|imps)\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return _capitalizeFirst(cleaned.isEmpty ? raw : cleaned);
  }

  static String _inferShorthandCategory(String lower) {
    if (RegExp(
      r'\b(?:lunch|dinner|breakfast|coffee|tea|snack|food|swiggy|zomato|grocer(?:y|ies))\b',
    ).hasMatch(lower)) {
      return 'food';
    }
    if (RegExp(
      r'\b(?:uber|ola|cab|auto|metro|petrol|fuel|bus|train|flight)\b',
    ).hasMatch(lower)) {
      return 'transport';
    }
    if (RegExp(
      r'\b(?:rent|electricity|wifi|broadband|bill|recharge|water)\b',
    ).hasMatch(lower)) {
      return 'bills';
    }
    if (RegExp(r'\b(?:amazon|flipkart|mall|clothes|shoes)\b').hasMatch(lower)) {
      return 'shopping';
    }
    if (RegExp(r'\b(?:medicine|pharmacy|doctor|clinic)\b').hasMatch(lower)) {
      return 'health';
    }
    return 'other';
  }

  static String _inferShorthandPaymentMode(String lower) {
    if (RegExp(r'\b(?:card|credit|debit)\b').hasMatch(lower)) return 'Card';
    if (RegExp(r'\bcash\b').hasMatch(lower)) return 'Cash';
    return 'UPI';
  }

  static String _capitalizeFirst(String s) {
    if (s.isEmpty) return s;
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  static String _capitalizeWords(String s) {
    return s
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map(_capitalizeFirst)
        .join(' ');
  }
}
