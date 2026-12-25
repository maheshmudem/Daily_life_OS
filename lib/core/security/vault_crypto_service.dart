import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Authenticated AES-256-GCM encryption & OWASP PBKDF2-HMAC-SHA256 key
/// derivation service for Vault rows, receipts, and zero-knowledge sync.
class VaultCryptoService {
  static const String _storageKey = 'vault_local_aes_key_v1';
  static const int defaultPbkdf2Iterations = 310000;

  final FlutterSecureStorage? _storage;
  final AesGcm _aesGcm = AesGcm.with256bits();
  SecretKey? _cachedKey;

  VaultCryptoService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  /// Deterministic constructor for unit tests (never touches platform keystore).
  VaultCryptoService.withKeyBytes(List<int> keyBytes) : _storage = null {
    if (keyBytes.length != 32) {
      throw ArgumentError.value(
        keyBytes.length,
        'keyBytes.length',
        'AES-256 key must be exactly 32 bytes.',
      );
    }
    _cachedKey = SecretKey(keyBytes);
  }

  /// Generates a 256-bit cryptographically secure recovery key encoded as
  /// hyphenated uppercase hex groups (`XXXX-XXXX-...`).
  static String generateRecoveryKeyHex() {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final hex = bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join();
    final groups = <String>[];
    for (var i = 0; i < hex.length; i += 4) {
      groups.add(hex.substring(i, i + 4));
    }
    return groups.join('-');
  }

  /// Derives a 256-bit zero-knowledge master key from [passphrase] +
  /// [recoveryKeyHex] using PBKDF2-HMAC-SHA256.
  static Future<SecretKey> deriveSyncMasterKey({
    required String passphrase,
    required String recoveryKeyHex,
    required List<int> salt,
    int iterations = defaultPbkdf2Iterations,
  }) async {
    final normalizedRecovery = recoveryKeyHex
        .replaceAll('-', '')
        .trim()
        .toUpperCase();
    final combinedMaterial = utf8.encode('$passphrase::$normalizedRecovery');
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(combinedMaterial),
      nonce: salt,
    );
  }

  Future<SecretKey> _getOrCreateKey() async {
    final cached = _cachedKey;
    if (cached != null) return cached;

    final storage = _storage;
    if (storage != null) {
      try {
        final existingB64 = await storage.read(key: _storageKey);
        if (existingB64 != null && existingB64.isNotEmpty) {
          final decoded = base64Decode(existingB64);
          if (decoded.length == 32) {
            _cachedKey = SecretKey(decoded);
            return _cachedKey!;
          }
        }
      } catch (_) {
        // Fallback below if storage read fails in constrained environment.
      }
    }

    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    if (storage != null) {
      try {
        await storage.write(key: _storageKey, value: base64Encode(bytes));
      } catch (_) {
        // Non-fatal in headless test environments.
      }
    }
    _cachedKey = SecretKey(bytes);
    return _cachedKey!;
  }

  /// Encrypts [plaintextBytes] with AES-256-GCM and a fresh 96-bit nonce.
  Future<Map<String, dynamic>> encryptBytes(
    List<int> plaintextBytes, {
    SecretKey? keyOverride,
  }) async {
    final key = keyOverride ?? await _getOrCreateKey();
    final nonce = _aesGcm.newNonce();
    final secretBox = await _aesGcm.encrypt(
      plaintextBytes,
      secretKey: key,
      nonce: nonce,
    );
    return {
      'v': 1,
      'iv': base64Encode(secretBox.nonce),
      'ct': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
  }

  /// Decrypts an AES-256-GCM envelope produced by [encryptBytes].
  Future<List<int>> decryptBytes(
    Map<String, dynamic> envelope, {
    SecretKey? keyOverride,
  }) async {
    final key = keyOverride ?? await _getOrCreateKey();
    final secretBox = SecretBox(
      base64Decode(envelope['ct'] as String),
      nonce: base64Decode(envelope['iv'] as String),
      mac: Mac(base64Decode(envelope['mac'] as String)),
    );
    return _aesGcm.decrypt(secretBox, secretKey: key);
  }

  /// Encrypts a UTF-8 JSON map into a compact serialized AES-256-GCM envelope.
  Future<String> encryptJson(
    Map<String, dynamic> data, {
    SecretKey? keyOverride,
  }) async {
    final envelope = await encryptBytes(
      utf8.encode(jsonEncode(data)),
      keyOverride: keyOverride,
    );
    return jsonEncode(envelope);
  }

  /// Decrypts a serialized AES-256-GCM envelope back into a JSON map.
  Future<Map<String, dynamic>> decryptJson(
    String serializedEnvelope, {
    SecretKey? keyOverride,
  }) async {
    final decoded = jsonDecode(serializedEnvelope) as Map<String, dynamic>;
    final clearBytes = await decryptBytes(decoded, keyOverride: keyOverride);
    return jsonDecode(utf8.decode(clearBytes)) as Map<String, dynamic>;
  }
}
