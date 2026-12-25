import 'package:intl/intl.dart';

import '../../../../core/utils/currency_utils.dart';
import '../entities/transaction_entity.dart';

/// Generates clean monthly financial statement CSV and plain-text summaries
/// ready for sharing, printing, or spreadsheet import.
class FinancialStatementExporter {
  const FinancialStatementExporter();

  static String toCsv(List<TransactionEntity> transactions) {
    final buf = StringBuffer()
      ..writeln('Date,Title,Type,Category,PaymentMode,Amount,Note');
    String esc(String? s) {
      final clean = (s ?? '').replaceAll('"', '""');
      return '"$clean"';
    }

    for (final tx in transactions) {
      final date = DateFormat('yyyy-MM-dd').format(tx.dateTime);
      buf.writeln(
        '$date,${esc(tx.title)},${tx.type},${esc(tx.category)},${esc(tx.mode)},${tx.amount.toStringAsFixed(2)},${esc(tx.note)}',
      );
    }
    return buf.toString();
  }

  static String toSummaryReport({
    required String monthLabel,
    required List<TransactionEntity> transactions,
  }) {
    final totalIncome = transactions
        .where((t) => t.isIncome)
        .fold<double>(0, (s, t) => s + t.amount);
    final totalExpense = transactions
        .where((t) => t.isExpense)
        .fold<double>(0, (s, t) => s + t.amount);
    final net = totalIncome - totalExpense;

    final byCategory = <String, double>{};
    for (final tx in transactions.where((t) => t.isExpense)) {
      byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amount;
    }
    final sortedCats = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final buf = StringBuffer()
      ..writeln('Daily Life OS — Monthly Statement ($monthLabel)')
      ..writeln('Income:  ${CurrencyUtils.format(totalIncome, decimals: 2)}')
      ..writeln('Spent:   ${CurrencyUtils.format(totalExpense, decimals: 2)}')
      ..writeln('Net:     ${CurrencyUtils.format(net, decimals: 2)}')
      ..writeln('')
      ..writeln('Top Categories:');
    for (final entry in sortedCats.take(6)) {
      buf.writeln(
        '- ${entry.key}: ${CurrencyUtils.format(entry.value, decimals: 2)}',
      );
    }
    return buf.toString();
  }
}
