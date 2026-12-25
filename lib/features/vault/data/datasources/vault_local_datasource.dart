import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/security/vault_crypto_service.dart';
import '../models/vault_item_model.dart';

abstract class VaultLocalDataSource {
  Future<List<VaultPasswordModel>> getPasswords({bool isDecoy = false});
  Future<List<VaultDocumentModel>> getDocuments({bool isDecoy = false});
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

/// Encrypted Drift-backed Vault storage using AES-256-GCM.
/// Contains ZERO hardcoded mock credentials.
class VaultLocalDataSourceImpl implements VaultLocalDataSource {
  final AppDatabase _db;
  final VaultCryptoService _crypto;

  VaultLocalDataSourceImpl(this._db, {VaultCryptoService? crypto})
    : _crypto = crypto ?? VaultCryptoService();

  @override
  Future<List<VaultPasswordModel>> getPasswords({bool isDecoy = false}) async {
    final rows =
        await (_db.select(_db.vaultItems)
              ..where(
                (t) =>
                    t.itemType.equals('password') &
                    t.isDecoy.equals(isDecoy) &
                    t.deletedAtMs.isNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAtMs)]))
            .get();

    final results = <VaultPasswordModel>[];
    for (final row in rows) {
      String username = '';
      try {
        final payload = await _crypto.decryptJson(row.encryptedPayload);
        username = (payload['username'] as String?) ?? '';
      } catch (_) {
        username = 'Encrypted entry';
      }
      results.add(
        VaultPasswordModel(
          id: row.id,
          title: row.title,
          username: username,
          category: row.category,
          iconCodePoint: row.iconCodePoint,
        ),
      );
    }
    return results;
  }

  @override
  Future<List<VaultDocumentModel>> getDocuments({bool isDecoy = false}) async {
    final rows =
        await (_db.select(_db.vaultItems)
              ..where(
                (t) =>
                    t.itemType.equals('document') &
                    t.isDecoy.equals(isDecoy) &
                    t.deletedAtMs.isNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAtMs)]))
            .get();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final results = <VaultDocumentModel>[];

    for (final row in rows) {
      String expiryLabel = row.expiryDateIso ?? 'No expiry set';
      bool expiringSoon = row.isExpiringSoon;
      try {
        final payload = await _crypto.decryptJson(row.encryptedPayload);
        final savedLabel = (payload['expiryLabel'] as String?)?.trim();
        if (savedLabel != null && savedLabel.isNotEmpty) {
          expiryLabel = savedLabel;
        }
      } catch (_) {
        // Keep metadata label fallback.
      }
      if (row.expiryDateIso != null && row.expiryDateIso!.isNotEmpty) {
        final parsed = DateTime.tryParse(row.expiryDateIso!);
        if (parsed != null) {
          final daysLeft = DateTime(
            parsed.year,
            parsed.month,
            parsed.day,
          ).difference(today).inDays;
          expiringSoon = daysLeft >= 0 && daysLeft <= 30;
        }
      }
      results.add(
        VaultDocumentModel(
          id: row.id,
          title: row.title,
          category: row.category,
          expiry: expiryLabel,
          isExpiringSoon: expiringSoon,
          hasReminder: row.hasReminder,
          iconCodePoint: row.iconCodePoint,
        ),
      );
    }
    return results;
  }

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
  }) async {
    final encrypted = await _crypto.encryptJson({
      'username': username,
      'password': password,
      'notes': notes,
      'url': url,
      'totpSecret': totpSecret,
    });
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    return _db
        .into(_db.vaultItems)
        .insert(
          VaultItemsCompanion.insert(
            itemType: 'password',
            title: title.trim(),
            category: category.trim(),
            iconCodePoint: iconCodePoint ?? Icons.key_rounded.codePoint,
            encryptedPayload: encrypted,
            isDecoy: Value(isDecoy),
            updatedAtMs: Value(nowMs),
            syncDirty: const Value(true),
          ),
        );
  }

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
  }) async {
    final encrypted = await _crypto.encryptJson({
      'expiryLabel': expiry,
      'notes': notes,
    });
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    bool isExpiringSoon = false;
    if (expiryDateIso != null && expiryDateIso.isNotEmpty) {
      final parsed = DateTime.tryParse(expiryDateIso);
      if (parsed != null) {
        final now = DateTime.now();
        final daysLeft = DateTime(
          parsed.year,
          parsed.month,
          parsed.day,
        ).difference(DateTime(now.year, now.month, now.day)).inDays;
        isExpiringSoon = daysLeft >= 0 && daysLeft <= 30;
      }
    }
    return _db
        .into(_db.vaultItems)
        .insert(
          VaultItemsCompanion.insert(
            itemType: 'document',
            title: title.trim(),
            category: category.trim(),
            iconCodePoint: iconCodePoint ?? Icons.description_rounded.codePoint,
            encryptedPayload: encrypted,
            expiryDateIso: Value(expiryDateIso),
            isExpiringSoon: Value(isExpiringSoon),
            hasReminder: Value(hasReminder),
            isDecoy: Value(isDecoy),
            updatedAtMs: Value(nowMs),
            syncDirty: const Value(true),
          ),
        );
  }

  @override
  Future<Map<String, dynamic>> decryptItemPayload(int id) async {
    final row = await (_db.select(
      _db.vaultItems,
    )..where((t) => t.id.equals(id))).getSingle();
    return _crypto.decryptJson(row.encryptedPayload);
  }

  @override
  Future<void> deleteItem(int id) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(_db.vaultItems)..where((t) => t.id.equals(id))).write(
      VaultItemsCompanion(
        deletedAtMs: Value(nowMs),
        updatedAtMs: Value(nowMs),
        syncDirty: const Value(true),
      ),
    );
  }
}
