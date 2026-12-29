import 'dart:convert';
import 'dart:typed_data';

import 'package:daily_life_os/core/security/account_crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AccountCrypto — HKDF split & AES-256-GCM backup encryption', () {
    test(
      'generateRecoveryCode creates 16 hyphenated 4-char uppercase hex groups',
      () {
        final codeA = AccountCrypto.generateRecoveryCode();
        final codeB = AccountCrypto.generateRecoveryCode();
        expect(codeA, isNot(equals(codeB)));
        expect(codeA.split('-').length, 16);
        expect(AccountCrypto.normalizeRecoveryCode(codeA)?.length, 64);
      },
    );

    test(
      'HKDF split is deterministic, normalizes whitespace/case, and produces distinct resetProof vs backupKey',
      () async {
        final code = AccountCrypto.generateRecoveryCode();
        final messyInput = code.replaceAll('-', ' ').toLowerCase();

        final keysA = await AccountCrypto.deriveKeys(code);
        final keysB = await AccountCrypto.deriveKeys(messyInput);

        expect(keysA.resetProofHex, equals(keysB.resetProofHex));
        expect(keysA.backupKeyBytes, equals(keysB.backupKeyBytes));
        expect(keysA.resetProofHex.length, 64);
        expect(keysA.backupKeyBytes.length, 32);

        final backupHex = keysA.backupKeyBytes
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join();
        expect(keysA.resetProofHex, isNot(equals(backupHex)));
      },
    );

    test('rejects invalid recovery codes', () async {
      expect(AccountCrypto.normalizeRecoveryCode('too-short'), isNull);
      expect(
        () => AccountCrypto.deriveKeys('not-a-valid-hex-code'),
        throwsFormatException,
      );
    });

    test(
      'encrypts and decrypts backup bytes cleanly and fails with a wrong key',
      () async {
        final keysRight = await AccountCrypto.deriveKeys(
          AccountCrypto.generateRecoveryCode(),
        );
        final keysWrong = await AccountCrypto.deriveKeys(
          AccountCrypto.generateRecoveryCode(),
        );

        final plaintext = Uint8List.fromList(
          utf8.encode(
            '{"format":"daily_life_os_backup","secret":"salary-95k"}',
          ),
        );
        final encrypted = await AccountCrypto.encryptBackupBytes(
          plaintext,
          backupKeyBytes: keysRight.backupKeyBytes,
        );

        // Ciphertext must never contain plaintext markers.
        final wireText = utf8.decode(encrypted);
        expect(wireText, isNot(contains('salary-95k')));
        expect(wireText, isNot(contains('daily_life_os_backup')));

        final decrypted = await AccountCrypto.decryptBackupBytes(
          encrypted,
          backupKeyBytes: keysRight.backupKeyBytes,
        );
        expect(decrypted, equals(plaintext));

        // Wrong backup key must throw (GCM authentication tag fails).
        await expectLater(
          () => AccountCrypto.decryptBackupBytes(
            encrypted,
            backupKeyBytes: keysWrong.backupKeyBytes,
          ),
          throwsA(anything),
        );
      },
    );
  });
}
