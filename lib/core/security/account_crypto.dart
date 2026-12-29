import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'vault_crypto_service.dart';

/// Cryptographic keys derived deterministically from a user's recovery code.
///
/// - [resetProofHex] is sent once to the server during registration and password
///   reset (the server stores only a scrypt hash of it).
/// - [backupKeyBytes] NEVER leaves this device; it encrypts and decrypts
///   workspace backups using AES-256-GCM.
class AccountDerivedKeys {
  final String resetProofHex;
  final Uint8List backupKeyBytes;

  const AccountDerivedKeys({
    required this.resetProofHex,
    required this.backupKeyBytes,
  });

  String get backupKeyBase64 => base64Encode(backupKeyBytes);
}

/// Zero-knowledge key derivation and AES-256-GCM backup encryption helpers for
/// optional local-server accounts.
class AccountCrypto {
  AccountCrypto._();

  static final RegExp _hex64Regex = RegExp(r'^[0-9A-F]{64}$');
  static final List<int> _hkdfSalt = utf8.encode('dailylifeos.account.hkdf.v1');
  static final List<int> _resetProofInfo = utf8.encode('reset-proof');
  static final List<int> _backupKeyInfo = utf8.encode('backup-aes-256-gcm');

  /// Generates a 256-bit recovery code formatted as 16 uppercase 4-char hex
  /// groups (`XXXX-XXXX-...`).
  static String generateRecoveryCode() =>
      VaultCryptoService.generateRecoveryKeyHex();

  /// Normalizes user input (strips hyphens/whitespace and uppercases) and
  /// returns a 64-character hex string, or `null` if the code is invalid.
  static String? normalizeRecoveryCode(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
    if (!_hex64Regex.hasMatch(cleaned)) return null;
    return cleaned;
  }

  /// Formats a valid recovery code into hyphenated 4-character groups.
  static String formatRecoveryCode(String raw) {
    final normalized = normalizeRecoveryCode(raw);
    if (normalized == null) return raw.trim();
    final groups = <String>[];
    for (var i = 0; i < normalized.length; i += 4) {
      groups.add(normalized.substring(i, i + 4));
    }
    return groups.join('-');
  }

  /// Splits [recoveryCode] into two cryptographically independent 256-bit keys
  /// using HKDF-SHA256 with distinct domain-separation `info` labels.
  static Future<AccountDerivedKeys> deriveKeys(String recoveryCode) async {
    final normalized = normalizeRecoveryCode(recoveryCode);
    if (normalized == null) {
      throw const FormatException(
        'Enter all 64 letters and numbers from your recovery code.',
      );
    }

    final ikm = _hexToBytes(normalized);
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

    final resetSecret = await hkdf.deriveKey(
      secretKey: SecretKey(ikm),
      nonce: _hkdfSalt,
      info: _resetProofInfo,
    );
    final backupSecret = await hkdf.deriveKey(
      secretKey: SecretKey(ikm),
      nonce: _hkdfSalt,
      info: _backupKeyInfo,
    );

    final resetBytes = await resetSecret.extractBytes();
    final backupBytes = await backupSecret.extractBytes();

    return AccountDerivedKeys(
      resetProofHex: _bytesToHex(resetBytes),
      backupKeyBytes: Uint8List.fromList(backupBytes),
    );
  }

  /// Encrypts [plaintextBytes] into an opaque UTF-8 JSON AES-256-GCM envelope
  /// suitable for upload as `application/octet-stream`.
  static Future<Uint8List> encryptBackupBytes(
    Uint8List plaintextBytes, {
    required List<int> backupKeyBytes,
  }) async {
    final vault = VaultCryptoService.withKeyBytes(backupKeyBytes);
    final envelope = await vault.encryptBytes(plaintextBytes);
    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  /// Decrypts an encrypted workspace backup blob produced by
  /// [encryptBackupBytes]. Throws on wrong key or corrupted ciphertext.
  static Future<Uint8List> decryptBackupBytes(
    Uint8List ciphertextBytes, {
    required List<int> backupKeyBytes,
  }) async {
    final decoded = jsonDecode(utf8.decode(ciphertextBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup file format is not recognized.');
    }
    final vault = VaultCryptoService.withKeyBytes(backupKeyBytes);
    final clear = await vault.decryptBytes(decoded);
    return Uint8List.fromList(clear);
  }

  static Uint8List _hexToBytes(String hex) {
    final out = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return out;
  }

  static String _bytesToHex(List<int> bytes) {
    final buffer = StringBuffer();
    for (final b in bytes) {
      buffer.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
