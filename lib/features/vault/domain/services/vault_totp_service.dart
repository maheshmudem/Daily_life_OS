import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Pure-Dart RFC 6238 TOTP 2FA authenticator (6-digit, 30-second HMAC-SHA1).
class VaultTotpService {
  const VaultTotpService();

  static const String _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  /// Generates a 6-digit TOTP code for [base32Secret] at [time].
  static String generateCode(
    String base32Secret, {
    DateTime? time,
    int periodSeconds = 30,
    int digits = 6,
  }) {
    final key = decodeBase32(base32Secret);
    if (key.isEmpty) {
      throw const FormatException('Invalid Base32 authenticator secret.');
    }
    final unixSeconds =
        (time ?? DateTime.now().toUtc()).millisecondsSinceEpoch ~/ 1000;
    final counter = unixSeconds ~/ periodSeconds;
    final msg = ByteData(8)..setUint64(0, counter, Endian.big);

    final hmac = Hmac(sha1, key);
    final digest = hmac.convert(msg.buffer.asUint8List()).bytes;

    final offset = digest[digest.length - 1] & 0x0F;
    final binary =
        ((digest[offset] & 0x7F) << 24) |
        ((digest[offset + 1] & 0xFF) << 16) |
        ((digest[offset + 2] & 0xFF) << 8) |
        (digest[offset + 3] & 0xFF);

    final modulo = _pow10(digits);
    return (binary % modulo).toString().padLeft(digits, '0');
  }

  /// Seconds remaining in the active 30s TOTP window.
  static int secondsRemaining({DateTime? time, int periodSeconds = 30}) {
    final unixSeconds =
        (time ?? DateTime.now().toUtc()).millisecondsSinceEpoch ~/ 1000;
    return periodSeconds - (unixSeconds % periodSeconds);
  }

  static List<int> decodeBase32(String input) {
    final cleaned = input.toUpperCase().replaceAll(RegExp(r'[\s=-]'), '');
    if (cleaned.isEmpty) return const [];
    var bits = 0;
    var value = 0;
    final output = <int>[];

    for (var i = 0; i < cleaned.length; i++) {
      final idx = _base32Alphabet.indexOf(cleaned[i]);
      if (idx < 0) return const [];
      value = (value << 5) | idx;
      bits += 5;
      if (bits >= 8) {
        output.add((value >> (bits - 8)) & 0xFF);
        bits -= 8;
      }
    }
    return output;
  }

  static int _pow10(int exp) {
    var result = 1;
    for (var i = 0; i < exp; i++) {
      result *= 10;
    }
    return result;
  }
}
