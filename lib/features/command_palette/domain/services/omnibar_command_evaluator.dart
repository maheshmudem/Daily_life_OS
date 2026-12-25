import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../money/domain/entities/money_category.dart';

enum OmnibarIntentKind {
  mathResult,
  logExpense,
  createTask,
  createNote,
  toggleHabit,
  startFocus,
  openContext,
  switchTheme,
}

@immutable
class OmnibarActionMatch {
  final OmnibarIntentKind kind;
  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData icon;
  final Color accentColor;

  // Payload fields used when executing the matched command
  final double? amount;
  final String? itemTitle;
  final String? categoryKey;
  final DateTime? targetDate;
  final String? timeLabel;
  final String? contextTag;
  final String? themeMode;
  final String? mathFormattedValue;

  const OmnibarActionMatch({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.icon,
    required this.accentColor,
    this.amount,
    this.itemTitle,
    this.categoryKey,
    this.targetDate,
    this.timeLabel,
    this.contextTag,
    this.themeMode,
    this.mathFormattedValue,
  });
}

/// Evaluates live `⌘K` Omnibar input in `<1ms` to surface instant inline math
/// calculations and slash / natural-language workspace actions.
class OmnibarCommandEvaluator {
  const OmnibarCommandEvaluator();

  static final RegExp _paySlashRegex = RegExp(
    r'^/(?:pay|expense|spend)\s+(\d+(?:\.\d{1,2})?)\s*(.*)$',
    caseSensitive: false,
  );

  static final RegExp _spentNlpRegex = RegExp(
    r'^(?:spent|paid)\s+[₹$€£]?\s*(\d+(?:\.\d{1,2})?)\s+(?:on|for)\s+(.+)$',
    caseSensitive: false,
  );

  static final RegExp _taskSlashRegex = RegExp(
    r'^/(?:task|remind|todo)\s+(.+)$',
    caseSensitive: false,
  );

  static final RegExp _noteSlashRegex = RegExp(
    r'^/note\s+(.+)$',
    caseSensitive: false,
  );

  static final RegExp _habitSlashRegex = RegExp(
    r'^/habit\s+(.+)$',
    caseSensitive: false,
  );

  static final RegExp _focusSlashRegex = RegExp(
    r'^/focus(?:\s+(\d{1,3}))?$',
    caseSensitive: false,
  );

  static final RegExp _contextRegex = RegExp(
    r'^(?:/context\s+)?(@market|@office|@home|@travel)$',
    caseSensitive: false,
  );

  static final RegExp _timeTokenRegex = RegExp(
    r'\b(\d{1,2})(?::(\d{2}))?\s*(am|pm)\b',
    caseSensitive: false,
  );

  static final RegExp _mathCandidateRegex = RegExp(
    r'^=?\s*[\d\.\+\-\*\/\%\(\)\s]+$',
  );

  OmnibarActionMatch? evaluate(String rawQuery, {DateTime? now}) {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) return null;
    final refNow = now ?? DateTime.now();
    final lower = trimmed.toLowerCase();

    // 1. Theme quick switches (/dark, /light, /system)
    if (lower == '/dark' || lower == '/light' || lower == '/system') {
      final mode = lower.substring(1);
      final label = mode[0].toUpperCase() + mode.substring(1);
      return OmnibarActionMatch(
        kind: OmnibarIntentKind.switchTheme,
        title: 'Switch appearance to $label mode',
        subtitle: 'Updates every screen and saves your preference',
        actionLabel: 'Apply',
        icon: mode == 'dark'
            ? Icons.dark_mode_rounded
            : mode == 'light'
            ? Icons.light_mode_rounded
            : Icons.brightness_auto_rounded,
        accentColor: AppColors.primary,
        themeMode: mode,
      );
    }

    // 2. Context Mode HUD (@Market, @Office, @Home, @Travel)
    final ctxMatch = _contextRegex.firstMatch(trimmed);
    if (ctxMatch != null) {
      final rawTag = ctxMatch.group(1)!;
      final normalized =
          '@${rawTag.substring(1, 2).toUpperCase()}${rawTag.substring(2).toLowerCase()}';
      return OmnibarActionMatch(
        kind: OmnibarIntentKind.openContext,
        title: 'Open $normalized Context Bundle',
        subtitle: 'View bundled tasks, checklists & quick expense log',
        actionLabel: 'Open HUD',
        icon: Icons.layers_rounded,
        accentColor: AppColors.moduleNotes,
        contextTag: normalized,
      );
    }

    // 3. Focus Sprint (/focus [mins])
    final focusMatch = _focusSlashRegex.firstMatch(trimmed);
    if (focusMatch != null) {
      final mins = int.tryParse(focusMatch.group(1) ?? '') ?? 25;
      return OmnibarActionMatch(
        kind: OmnibarIntentKind.startFocus,
        title: 'Open $mins-minute Focus Studio',
        subtitle: 'Jumps directly to Planner Pomodoro timer',
        actionLabel: 'Open Focus',
        icon: Icons.timer_outlined,
        accentColor: AppColors.moduleTime,
      );
    }

    // 4. Instant Expense (/pay 320 coffee OR "spent 320 on coffee")
    final payMatch =
        _paySlashRegex.firstMatch(trimmed) ??
        _spentNlpRegex.firstMatch(trimmed);
    if (payMatch != null) {
      final amount = double.tryParse(payMatch.group(1) ?? '');
      if (amount != null && amount > 0 && amount <= 1e9 && amount.isFinite) {
        final rawTitle = (payMatch.group(2) ?? '').trim();
        final cleanTitle = rawTitle.isEmpty
            ? 'Quick Expense'
            : _capitalize(rawTitle);
        final cat = _inferCategory(cleanTitle);
        return OmnibarActionMatch(
          kind: OmnibarIntentKind.logExpense,
          title: 'Log expense: $cleanTitle (${CurrencyUtils.format(amount)})',
          subtitle: 'Category: ${cat.label} · Mode: UPI · Updates Safe Spend',
          actionLabel: 'Log now',
          icon: cat.icon,
          accentColor: AppColors.moduleMoney,
          amount: amount,
          itemTitle: cleanTitle,
          categoryKey: cat.key,
        );
      }
    }

    // 5. Instant Planner Reminder (/task Call bank tomorrow 5pm)
    final taskMatch = _taskSlashRegex.firstMatch(trimmed);
    if (taskMatch != null) {
      final body = taskMatch.group(1)!.trim();
      if (body.isNotEmpty) {
        final parsed = _extractDateAndTime(body, refNow);
        final dateLabel = parsed.isTomorrow ? 'Tomorrow' : 'Today';
        return OmnibarActionMatch(
          kind: OmnibarIntentKind.createTask,
          title: 'Add reminder: ${parsed.cleanTitle}',
          subtitle: '$dateLabel at ${parsed.timeLabel} · Scheduled in Planner',
          actionLabel: 'Save task',
          icon: Icons.notifications_active_outlined,
          accentColor: AppColors.moduleTime,
          itemTitle: parsed.cleanTitle,
          targetDate: parsed.date,
          timeLabel: parsed.timeLabel,
        );
      }
    }

    // 6. Instant Note (/note Idea @Office)
    final noteMatch = _noteSlashRegex.firstMatch(trimmed);
    if (noteMatch != null) {
      final body = noteMatch.group(1)!.trim();
      if (body.isNotEmpty) {
        final tagMatch = RegExp(r'@(\w+)').firstMatch(body);
        final tag = tagMatch != null ? '@${tagMatch.group(1)}' : '';
        return OmnibarActionMatch(
          kind: OmnibarIntentKind.createNote,
          title: 'Save note: "$body"',
          subtitle: tag.isNotEmpty
              ? 'Tagged $tag in Notes & Ideas'
              : 'Saved instantly to Notes & Ideas',
          actionLabel: 'Save note',
          icon: Icons.sticky_note_2_outlined,
          accentColor: AppColors.moduleNotes,
          itemTitle: body,
          contextTag: tag,
        );
      }
    }

    // 7. Instant Habit Toggle (/habit water)
    final habitMatch = _habitSlashRegex.firstMatch(trimmed);
    if (habitMatch != null) {
      final keyword = habitMatch.group(1)!.trim();
      if (keyword.isNotEmpty) {
        return OmnibarActionMatch(
          kind: OmnibarIntentKind.toggleHabit,
          title: 'Check off habit matching "$keyword"',
          subtitle: 'Updates today\'s habit streak & Life Pulse',
          actionLabel: 'Toggle',
          icon: Icons.check_circle_outline_rounded,
          accentColor: AppColors.primary,
          itemTitle: keyword,
        );
      }
    }

    // 8. Inline Arithmetic & Bill-Split Calculator (= 1450 / 3 or 1200 + 450)
    final hasExplicitEquals = trimmed.startsWith('=');
    final hasOperator = RegExp(
      r'[\+\-\*\/\%]',
    ).hasMatch(hasExplicitEquals ? trimmed.substring(1).trim() : trimmed);
    if ((hasExplicitEquals || hasOperator) &&
        _mathCandidateRegex.hasMatch(trimmed)) {
      final expr = hasExplicitEquals ? trimmed.substring(1).trim() : trimmed;
      final value = _evaluateMath(expr);
      if (value != null && value.isFinite) {
        final formatted = (value - value.roundToDouble()).abs() < 0.00001
            ? value.round().toString()
            : value
                  .toStringAsFixed(2)
                  .replaceFirst(RegExp(r'0+$'), '')
                  .replaceFirst(RegExp(r'\.$'), '');
        return OmnibarActionMatch(
          kind: OmnibarIntentKind.mathResult,
          title: '= $formatted',
          subtitle: 'Calculator · $expr (${CurrencyUtils.format(value)})',
          actionLabel: 'Copy',
          icon: Icons.calculate_outlined,
          accentColor: AppColors.primary,
          amount: value,
          mathFormattedValue: formatted,
        );
      }
    }

    return null;
  }

  static MoneyCategory _inferCategory(String title) {
    final l = title.toLowerCase();
    if (RegExp(
      r'\b(coffee|tea|lunch|dinner|breakfast|food|pizza|burger|snack|cafe|swiggy|zomato)\b',
    ).hasMatch(l)) {
      return MoneyCategory.food;
    }
    if (RegExp(
      r'\b(cab|uber|ola|fuel|petrol|metro|bus|train|auto|parking)\b',
    ).hasMatch(l)) {
      return MoneyCategory.transport;
    }
    if (RegExp(
      r'\b(bill|rent|electricity|wifi|internet|water|recharge|gas|emi)\b',
    ).hasMatch(l)) {
      return MoneyCategory.bills;
    }
    if (RegExp(
      r'\b(doctor|medicine|pharmacy|gym|health|vitamin)\b',
    ).hasMatch(l)) {
      return MoneyCategory.health;
    }
    if (RegExp(r'\b(movie|netflix|game|spotify|concert)\b').hasMatch(l)) {
      return MoneyCategory.entertainment;
    }
    if (RegExp(r'\b(flight|hotel|trip|vacation)\b').hasMatch(l)) {
      return MoneyCategory.travel;
    }
    if (RegExp(
      r'\b(buy|shop|amazon|charger|phone|laptop|shoes|clothes|grocery|groceries)\b',
    ).hasMatch(l)) {
      return MoneyCategory.shopping;
    }
    return MoneyCategory.other;
  }

  static ({String cleanTitle, DateTime date, String timeLabel, bool isTomorrow})
  _extractDateAndTime(String raw, DateTime refNow) {
    var working = raw;
    var isTomorrow = false;
    if (RegExp(r'\btomorrow\b', caseSensitive: false).hasMatch(working)) {
      isTomorrow = true;
      working = working.replaceAll(
        RegExp(r'\btomorrow\b', caseSensitive: false),
        '',
      );
    } else {
      working = working.replaceAll(
        RegExp(r'\btoday\b', caseSensitive: false),
        '',
      );
    }

    var hour = 9;
    var minute = 0;
    final timeMatch = _timeTokenRegex.firstMatch(working);
    if (timeMatch != null) {
      var parsedHour = int.tryParse(timeMatch.group(1) ?? '9') ?? 9;
      final parsedMin = int.tryParse(timeMatch.group(2) ?? '0') ?? 0;
      final meridiem = (timeMatch.group(3) ?? 'am').toLowerCase();
      if (meridiem == 'pm' && parsedHour < 12) parsedHour += 12;
      if (meridiem == 'am' && parsedHour == 12) parsedHour = 0;
      hour = parsedHour.clamp(0, 23);
      minute = parsedMin.clamp(0, 59);
      working = working
          .replaceFirst(timeMatch.group(0)!, '')
          .replaceAll(RegExp(r'\bat\s*$', caseSensitive: false), '');
    }

    working = working.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (working.isEmpty) working = raw.trim();

    final baseDate = isTomorrow ? refNow.add(const Duration(days: 1)) : refNow;
    final date = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      hour,
      minute,
    );

    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final timeLabel =
        '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';

    return (
      cleanTitle: _capitalize(working),
      date: date,
      timeLabel: timeLabel,
      isTomorrow: isTomorrow,
    );
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  static double? _evaluateMath(String expr) {
    final parser = _SafeMathParser(expr);
    final result = parser.parseExpression();
    if (result == null || !parser.isAtEnd) return null;
    return result;
  }
}

class _SafeMathParser {
  final String input;
  int _pos = 0;

  _SafeMathParser(this.input);

  bool get isAtEnd {
    _skipSpaces();
    return _pos >= input.length;
  }

  void _skipSpaces() {
    while (_pos < input.length && input.codeUnitAt(_pos) == 32) {
      _pos++;
    }
  }

  double? parseExpression() {
    final first = _parseTerm();
    if (first == null) return null;
    double left = first;
    while (true) {
      _skipSpaces();
      if (_pos >= input.length) break;
      final ch = input[_pos];
      if (ch != '+' && ch != '-') break;
      _pos++;
      final right = _parseTerm();
      if (right == null) return null;
      left = ch == '+' ? left + right : left - right;
    }
    return left;
  }

  double? _parseTerm() {
    final first = _parseFactor();
    if (first == null) return null;
    double left = first;
    while (true) {
      _skipSpaces();
      if (_pos >= input.length) break;
      final ch = input[_pos];
      if (ch != '*' && ch != '/' && ch != '%') break;
      _pos++;
      final right = _parseFactor();
      if (right == null) return null;
      if ((ch == '/' || ch == '%') && right == 0) return null;
      if (ch == '*') {
        left = left * right;
      } else if (ch == '/') {
        left = left / right;
      } else {
        left = left % right;
      }
    }
    return left;
  }

  double? _parseFactor() {
    _skipSpaces();
    if (_pos >= input.length) return null;
    final ch = input[_pos];
    if (ch == '+') {
      _pos++;
      return _parseFactor();
    }
    if (ch == '-') {
      _pos++;
      final val = _parseFactor();
      return val == null ? null : -val;
    }
    if (ch == '(') {
      _pos++;
      final inner = parseExpression();
      _skipSpaces();
      if (inner == null || _pos >= input.length || input[_pos] != ')') {
        return null;
      }
      _pos++;
      return inner;
    }
    final start = _pos;
    var hasDot = false;
    while (_pos < input.length) {
      final c = input[_pos];
      final code = c.codeUnitAt(0);
      if (code >= 48 && code <= 57) {
        _pos++;
      } else if (c == '.' && !hasDot) {
        hasDot = true;
        _pos++;
      } else {
        break;
      }
    }
    if (_pos == start) return null;
    return double.tryParse(input.substring(start, _pos));
  }
}
