import '../entities/transaction_entity.dart';
import '../repositories/money_repository.dart';

class AddTransactionUseCase {
  final MoneyRepository _repository;

  const AddTransactionUseCase(this._repository);

  Future<void> call({
    required String title,
    required String category,
    required double amount,
    required String mode,
    required int iconCodePoint,
    String type = 'expense',
    DateTime? date,
    String? note,
    int? accountId,
  }) => _repository.addTransaction(
    title: title,
    category: category,
    amount: amount,
    mode: mode,
    iconCodePoint: iconCodePoint,
    type: type,
    date: date,
    note: note,
    accountId: accountId,
  );
}

class UpdateBudgetUseCase {
  final MoneyRepository _repository;

  const UpdateBudgetUseCase(this._repository);

  Future<void> call(double monthlyBudget, double fixedBills) =>
      _repository.updateBudget(monthlyBudget, fixedBills);
}

class UpdateTransactionUseCase {
  final MoneyRepository _repository;

  const UpdateTransactionUseCase(this._repository);

  Future<void> call(TransactionEntity transaction) =>
      _repository.updateTransaction(transaction);
}

class DeleteTransactionUseCase {
  final MoneyRepository _repository;

  const DeleteTransactionUseCase(this._repository);

  Future<void> call(int id) => _repository.deleteTransaction(id);
}
