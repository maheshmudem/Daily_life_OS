import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:daily_life_os/core/security/vault_crypto_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VaultCryptoService (AES-256-GCM & PBKDF2)', () {
    final testKey = List<int>.generate(32, (i) => (i * 7 + 3) & 0xFF);
    final crypto = VaultCryptoService.withKeyBytes(testKey);

    test(
      'encryptJson / decryptJson round-trips without leaking plaintext',
      () async {
        final secret = {
          'username': 'mahesh@example.com',
          'password': 'SuperSecret!Password99',
          'notes': 'Recovery PIN 991822',
        };
        final encrypted = await crypto.encryptJson(secret);

        expect(encrypted.contains('SuperSecret!Password99'), isFalse);
        expect(encrypted.contains('Recovery PIN'), isFalse);

        final parsed = jsonDecode(encrypted) as Map<String, dynamic>;
        expect(parsed['v'], 1);
        expect(parsed.containsKey('iv'), isTrue);
        expect(parsed.containsKey('ct'), isTrue);
        expect(parsed.containsKey('mac'), isTrue);

        final decrypted = await crypto.decryptJson(encrypted);
        expect(decrypted, secret);
      },
    );

    test('rejects tampered ciphertext via GCM authentication tag', () async {
      final encrypted = await crypto.encryptJson({'password': 'alpha'});
      final map = jsonDecode(encrypted) as Map<String, dynamic>;
      final ctBytes = base64Decode(map['ct'] as String);
      ctBytes[0] ^= 0xFF;
      map['ct'] = base64Encode(ctBytes);

      expect(
        () => crypto.decryptJson(jsonEncode(map)),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    });

    test('generateRecoveryKeyHex produces 256-bit grouped uppercase hex', () {
      final keyA = VaultCryptoService.generateRecoveryKeyHex();
      final keyB = VaultCryptoService.generateRecoveryKeyHex();
      expect(keyA, isNot(equals(keyB)));
      final hexOnly = keyA.replaceAll('-', '');
      expect(hexOnly.length, 64);
      expect(RegExp(r'^[0-9A-F]{64}$').hasMatch(hexOnly), isTrue);
    });

    test('deriveSyncMasterKey produces deterministic 256-bit key', () async {
      const recovery = 'ABCD-EF01-2345-6789';
      final salt = List<int>.filled(16, 42);
      final k1 = await VaultCryptoService.deriveSyncMasterKey(
        passphrase: 'correct horse battery staple',
        recoveryKeyHex: recovery,
        salt: salt,
        iterations: 1000,
      );
      final k2 = await VaultCryptoService.deriveSyncMasterKey(
        passphrase: 'correct horse battery staple',
        recoveryKeyHex: recovery,
        salt: salt,
        iterations: 1000,
      );
      final k1Bytes = await k1.extractBytes();
      final k2Bytes = await k2.extractBytes();
      expect(k1Bytes.length, 32);
      expect(k1Bytes, k2Bytes);
    });
  });
}
