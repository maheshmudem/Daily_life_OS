import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../entities/money_category.dart';

/// User-learned merchant categorization preference stored in `MerchantRules`.
@immutable
class MerchantRuleMemory extends Equatable {
  final String normalizedMerchant;
  final String displayTitle;
  final String categoryKey;
  final String defaultMode;
  final int usageCount;

  const MerchantRuleMemory({
    required this.normalizedMerchant,
    required this.displayTitle,
    required this.categoryKey,
    this.defaultMode = 'UPI',
    this.usageCount = 1,
  });

  @override
  List<Object?> get props => [
    normalizedMerchant,
    displayTitle,
    categoryKey,
    defaultMode,
    usageCount,
  ];
}

/// Structured transaction extracted from a pasted bank, card, or UPI SMS alert.
@immutable
class ParsedBankSmsTransaction extends Equatable {
  final double amount;
  final bool isIncome;
  final String merchantTitle;
  final String normalizedMerchant;
  final String categoryKey;
  final String paymentMode;
  final DateTime? parsedDate;
  final bool matchedLearnedRule;
  final String rawText;

  const ParsedBankSmsTransaction({
    required this.amount,
    required this.isIncome,
    required this.merchantTitle,
    required this.normalizedMerchant,
    required this.categoryKey,
    required this.paymentMode,
    this.parsedDate,
    this.matchedLearnedRule = false,
    required this.rawText,
  });

  @override
  List<Object?> get props => [
    amount,
    isIncome,
    merchantTitle,
    normalizedMerchant,
    categoryKey,
    paymentMode,
    parsedDate,
    matchedLearnedRule,
    rawText,
  ];
}

/// Pure-Dart, offline parser for real-world Indian UPI / Bank and global card
/// transaction alert messages (HDFC, SBI, ICICI, Axis, Kotak, GPay, PhonePe,
/// Paytm, Chase, Revolut, Apple Pay, Amex).
///
/// Explicitly rejects OTP messages and marketing offers to prevent false
/// positives when parsing clipboard text.
class BankSmsTransactionParser {
  const BankSmsTransactionParser();

  static final RegExp _otpOrPromoRegex = RegExp(
    r'\b(otp|one[\s-]?time[\s-]?password|verification\s+code|do\s+not\s+share|pre-?approved|loan\s+offer|win\s+up\s*to|flat\s+\d+%\s+off|cashback\s+offer|apply\s+now)\b',
    caseSensitive: false,
  );

  static final RegExp _debitSignalRegex = RegExp(
    r'\b(debited|spent|paid|withdrawn|purchase|charged|sent\s+via|sent\s+rs|sent\s+₹|auto-?debited|txn\s+of|payment\s+of|deducted)\b',
    caseSensitive: false,
  );

  static final RegExp _creditSignalRegex = RegExp(
    r'\b(credited|received|deposited|refund(?:ed)?|salary\s+credited|reversed|cashback\s+credited|added\s+to\s+your)\b',
    caseSensitive: false,
  );

  static final RegExp _currencyAmountRegex = RegExp(
    r'(?:rs\.?|inr|₹|\$|usd|eur|€|gbp|£|aed)\s*(\d{1,3}(?:,\d{2,3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp _postAmountCurrencyRegex = RegExp(
    r'\b(\d{1,3}(?:,\d{2,3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)\s*(?:inr|rs\.?|usd|eur|gbp|aed)\b',
    caseSensitive: false,
  );

  static final RegExp _debitMerchantPrepRegex = RegExp(
    r'(?:\b(?:paid\s+to|trf\s+to|towards|to|at|vpa|merchant|info)\b\s*[:\-]?\s*)([A-Za-z0-9][A-Za-z0-9\s&._@/\-*]{1,48})',
    caseSensitive: false,
  );

  static final RegExp _creditMerchantPrepRegex = RegExp(
    r'(?:\b(?:from|by|towards|info|vpa|via)\b\s*[:\-]?\s*)([A-Za-z0-9][A-Za-z0-9\s&._@/\-*]{1,48})',
    caseSensitive: false,
  );

  static final RegExp _upiSlashPathRegex = RegExp(
    r'UPI(?:/(?:DR|CR|P2M|P2A))?/\d+/([A-Za-z0-9][A-Za-z0-9\s&._\-]{1,36})',
    caseSensitive: false,
  );

  static final RegExp _dmyNumericDateRegex = RegExp(
    r'\b(\d{1,2})[-/](\d{1,2})[-/](\d{2,4})\b',
  );

  static final RegExp _dmyMonthNameRegex = RegExp(
    r'\b(\d{1,2})[-\s](jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[-\s,]?(\d{2,4})\b',
    caseSensitive: false,
  );

  static const Map<String, int> _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// Returns `true` when [raw] looks like an authentic bank / card / UPI alert
  /// rather than an OTP, promo, or ordinary free-text note.
  bool looksLikeBankAlert(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < 12) return false;
    if (_otpOrPromoRegex.hasMatch(trimmed)) return false;
    final hasTxSignal =
        _debitSignalRegex.hasMatch(trimmed) ||
        _creditSignalRegex.hasMatch(trimmed);
    if (!hasTxSignal) return false;
    return _extractAmount(trimmed) != null;
  }

  /// Normalizes a merchant name for durable lookup in `MerchantRules`.
  static String normalizeMerchantKey(String raw) {
    final cleaned = raw
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned;
  }

  /// Parses [rawText] into a [ParsedBankSmsTransaction], or returns `null` if
  /// the text is not a valid financial alert (e.g., an OTP or empty string).
  ParsedBankSmsTransaction? parse(
    String rawText, {
    Map<String, MerchantRuleMemory> learnedRules = const {},
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty || _otpOrPromoRegex.hasMatch(trimmed)) return null;

    final hasDebit = _debitSignalRegex.hasMatch(trimmed);
    final hasCredit = _creditSignalRegex.hasMatch(trimmed);
    if (!hasDebit && !hasCredit) return null;

    final amount = _extractAmount(trimmed);
    if (amount == null || amount <= 0 || amount > 100000000) return null;

    // If both appear (e.g. "debited ... credited to VPA"), debit of user's
    // account takes precedence when "debited" appears first.
    final bool isIncome;
    if (hasCredit && !hasDebit) {
      isIncome = true;
    } else if (hasDebit && hasCredit) {
      final debitIdx = _debitSignalRegex.firstMatch(trimmed)!.start;
      final creditIdx = _creditSignalRegex.firstMatch(trimmed)!.start;
      isIncome = creditIdx < debitIdx;
    } else {
      isIncome = false;
    }

    final paymentMode = _detectMode(trimmed);
    final rawMerchant = _extractMerchant(trimmed, isIncome: isIncome);
    final cleanedTitle = _cleanMerchantTitle(rawMerchant, isIncome: isIncome);
    final normalizedKey = normalizeMerchantKey(cleanedTitle);

    // Check learned MerchantRules (exact or prefix match)
    MerchantRuleMemory? matchedRule = learnedRules[normalizedKey];
    if (matchedRule == null && normalizedKey.isNotEmpty) {
      for (final entry in learnedRules.entries) {
        if (entry.key.length >= 3 &&
            (normalizedKey.contains(entry.key) ||
                entry.key.contains(normalizedKey))) {
          matchedRule = entry.value;
          break;
        }
      }
    }

    final finalTitle = matchedRule?.displayTitle ?? cleanedTitle;
    final categoryKey =
        matchedRule?.categoryKey ??
        _inferCategoryKey(finalTitle, rawText: trimmed, isIncome: isIncome);
    final finalMode = matchedRule?.defaultMode ?? paymentMode;

    return ParsedBankSmsTransaction(
      amount: amount,
      isIncome: isIncome,
      merchantTitle: finalTitle,
      normalizedMerchant: normalizedKey,
      categoryKey: categoryKey,
      paymentMode: finalMode,
      parsedDate: _extractDate(trimmed),
      matchedLearnedRule: matchedRule != null,
      rawText: trimmed,
    );
  }

  double? _extractAmount(String text) {
    final m =
        _currencyAmountRegex.firstMatch(text) ??
        _postAmountCurrencyRegex.firstMatch(text);
    if (m == null) return null;
    final raw = m.group(1)?.replaceAll(',', '');
    return raw == null ? null : double.tryParse(raw);
  }

  String _detectMode(String text) {
    final lower = text.toLowerCase();
    if (RegExp(
      r'\b(upi|vpa|gpay|google\s*pay|phonepe|paytm|bhim|@ok|@ybl|@ibl|@axl)\b',
    ).hasMatch(lower)) {
      return 'UPI';
    }
    if (RegExp(
      r'\b(card|credit\s*card|debit\s*card|visa|mastercard|rupay|amex|pos|apple\s*pay|tap)\b',
    ).hasMatch(lower)) {
      return 'Card';
    }
    if (RegExp(
      r'\b(neft|imps|rtgs|bank|a/c|acct|account|wire|ach|salary)\b',
    ).hasMatch(lower)) {
      return 'Bank';
    }
    return 'UPI';
  }

  String _extractMerchant(String text, {required bool isIncome}) {
    // 1. Structured UPI path like UPI/DR/429812/SWIGGY/OKAXIS
    final upiPath = _upiSlashPathRegex.firstMatch(text);
    if (upiPath != null) {
      return upiPath.group(1) ?? '';
    }

    // 2. Preposition capture ("to ZOMATO on 29-12-26", "at STARBUCKS MUMBAI")
    final prepRegex = isIncome
        ? _creditMerchantPrepRegex
        : _debitMerchantPrepRegex;
    for (final match in prepRegex.allMatches(text)) {
      var candidate = (match.group(1) ?? '').trim();
      // Cut off trailing metadata tokens
      candidate = candidate
          .split(
            RegExp(
              r'\b(on|via|ref|utr|avl|avail|bal|balance|using|from|through|not\s+you|if\s+not|call|a/c|acct|xx\d+)\b',
              caseSensitive: false,
            ),
          )
          .first
          .trim();
      // Strip VPA domain suffix (swiggy@okhdfcbank -> swiggy)
      if (candidate.contains('@')) {
        candidate = candidate.split('@').first.trim();
      }
      // Reject pure account/card fragments like "A/c XX1234" or "your account"
      if (candidate.length >= 2 &&
          !RegExp(
            r'^(your|a/c|ac|acct|account|bank|card|xx+\d+|\d+)$',
            caseSensitive: false,
          ).hasMatch(candidate)) {
        return candidate;
      }
    }

    return isIncome ? 'Bank Credit' : 'Card / UPI Payment';
  }

  String _cleanMerchantTitle(String raw, {required bool isIncome}) {
    var s = raw
        .replaceAll(
          RegExp(
            r'^(?:SQ\s*\*|TST\s*\*|POS\s*\d*\s*|VPA\s*)',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'[/_\-*]+'), ' ')
        .replaceAll(
          RegExp(
            r'\b(?:pvt|ltd|private|limited|india|ind|llp|inc)\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (s.length > 32) {
      s = s.substring(0, 32).trim();
    }
    if (s.isEmpty) {
      return isIncome ? 'Bank Credit' : 'UPI Payment';
    }

    // Convert ALL-CAPS bank merchant strings ("SWIGGY INSTAMART") to Title Case
    return s
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) {
          if (w.length <= 2 && w.toUpperCase() == w) return w;
          return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  String _inferCategoryKey(
    String merchantTitle, {
    required String rawText,
    required bool isIncome,
  }) {
    final combined = '$merchantTitle $rawText'.toLowerCase();
    if (isIncome) {
      if (RegExp(r'\b(salary|payroll|stipend)\b').hasMatch(combined)) {
        return MoneyCategory.salary.key;
      }
      if (RegExp(
        r'\b(dividend|interest|mutual|zerodha|groww)\b',
      ).hasMatch(combined)) {
        return MoneyCategory.investmentReturn.key;
      }
      if (RegExp(r'\b(refund|cashback|reversal)\b').hasMatch(combined)) {
        return MoneyCategory.gift.key;
      }
      return MoneyCategory.business.key;
    }

    if (RegExp(
      r'\b(swiggy|zomato|starbucks|cafe|coffee|blinkit|zepto|bigbasket|dmart|grocery|supermarket|dominos|mcdonalds|kfc|restaurant|bakery|food|dine)\b',
    ).hasMatch(combined)) {
      return MoneyCategory.food.key;
    }
    if (RegExp(
      r'\b(uber|ola|rapido|metro|irctc|petrol|fuel|hpcl|bpcl|iocl|shell|fastag|toll|parking|cab)\b',
    ).hasMatch(combined)) {
      return MoneyCategory.transport.key;
    }
    if (RegExp(
      r'\b(airtel|jio|vi|bsnl|bescom|tata\s*power|electricity|broadband|fiber|act|water|gas|rent|emi|insurance|lic|utility|bill)\b',
    ).hasMatch(combined)) {
      return MoneyCategory.bills.key;
    }
    if (RegExp(
      r'\b(amazon|flipkart|myntra|ajio|nykaa|apple|croma|reliance\s*digital|ikea|decathlon|mall|store)\b',
    ).hasMatch(combined)) {
      return MoneyCategory.shopping.key;
    }
    if (RegExp(
      r'\b(apollo|1mg|pharmeasy|netmeds|pharmacy|hospital|clinic|doctor|diagnostic|cult|gym)\b',
    ).hasMatch(combined)) {
      return MoneyCategory.health.key;
    }
    if (RegExp(
      r'\b(netflix|spotify|youtube|prime|hotstar|bookmyshow|pvr|inox|cinema|movie|steam|playstation)\b',
    ).hasMatch(combined)) {
      return MoneyCategory.entertainment.key;
    }
    if (RegExp(
      r'\b(indigo|air\s*india|vistara|makemytrip|goibibo|airbnb|hotel|oyo|flight|booking)\b',
    ).hasMatch(combined)) {
      return MoneyCategory.travel.key;
    }
    return MoneyCategory.other.key;
  }

  DateTime? _extractDate(String text) {
    final named = _dmyMonthNameRegex.firstMatch(text);
    if (named != null) {
      final day = int.tryParse(named.group(1)!);
      final mon = _months[named.group(2)!.toLowerCase()];
      var year = int.tryParse(named.group(3)!);
      if (day != null && mon != null && year != null) {
        if (year < 100) year += 2000;
        if (day >= 1 && day <= 31) {
          return DateTime(year, mon, day);
        }
      }
    }

    final numMatch = _dmyNumericDateRegex.firstMatch(text);
    if (numMatch != null) {
      final day = int.tryParse(numMatch.group(1)!);
      final mon = int.tryParse(numMatch.group(2)!);
      var year = int.tryParse(numMatch.group(3)!);
      if (day != null && mon != null && year != null) {
        if (year < 100) year += 2000;
        if (mon >= 1 && mon <= 12 && day >= 1 && day <= 31) {
          return DateTime(year, mon, day);
        }
      }
    }
    return null;
  }
}
