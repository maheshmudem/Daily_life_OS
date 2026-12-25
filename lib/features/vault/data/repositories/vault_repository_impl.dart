import '../../domain/entities/vault_item_entity.dart';
import '../../domain/repositories/vault_repository.dart';
import '../datasources/vault_local_datasource.dart';

class VaultRepositoryImpl implements VaultRepository {
  final VaultLocalDataSource _localDataSource;

  VaultRepositoryImpl(this._localDataSource);

  @override
  Future<List<VaultPasswordEntity>> getPasswords({bool isDecoy = false}) =>
      _localDataSource.getPasswords(isDecoy: isDecoy);

  @override
  Future<List<VaultDocumentEntity>> getDocuments({bool isDecoy = false}) =>
      _localDataSource.getDocuments(isDecoy: isDecoy);

  @override
  Future<int> savePassword({
    required String title,
    required String username,
    required String password,
    required String category,
    String notes = '',
    String url = '',
    String totpSecret = '',
    int? iconCodePoint,
    bool isDecoy = false,
  }) => _localDataSource.savePassword(
    title: title,
    username: username,
    password: password,
    category: category,
    notes: notes,
    url: url,
    totpSecret: totpSecret,
    iconCodePoint: iconCodePoint,
    isDecoy: isDecoy,
  );

  @override
  Future<int> saveDocument({
    required String title,
    required String category,
    required String expiry,
    String? expiryDateIso,
    bool hasReminder = false,
    String notes = '',
    int? iconCodePoint,
    bool isDecoy = false,
  }) => _localDataSource.saveDocument(
    title: title,
    category: category,
    expiry: expiry,
    expiryDateIso: expiryDateIso,
    hasReminder: hasReminder,
    notes: notes,
    iconCodePoint: iconCodePoint,
    isDecoy: isDecoy,
  );

  @override
  Future<Map<String, dynamic>> decryptItemPayload(int id) =>
      _localDataSource.decryptItemPayload(id);

  @override
  Future<void> deleteItem(int id) => _localDataSource.deleteItem(id);
}
