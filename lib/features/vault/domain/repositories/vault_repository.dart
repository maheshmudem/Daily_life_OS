import '../entities/vault_item_entity.dart';

abstract class VaultRepository {
  Future<List<VaultPasswordEntity>> getPasswords({bool isDecoy = false});
  Future<List<VaultDocumentEntity>> getDocuments({bool isDecoy = false});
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
  });
  Future<int> saveDocument({
    required String title,
    required String category,
    required String expiry,
    String? expiryDateIso,
    bool hasReminder = false,
    String notes = '',
    int? iconCodePoint,
    bool isDecoy = false,
  });
  Future<Map<String, dynamic>> decryptItemPayload(int id);
  Future<void> deleteItem(int id);
}
