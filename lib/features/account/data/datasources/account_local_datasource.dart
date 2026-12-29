import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/account_models.dart';

abstract class AccountLocalDataSource {
  Future<String?> getServerUrl();
  Future<void> saveServerUrl(String url);

  Future<String?> getJoinCode();
  Future<void> saveJoinCode(String joinCode);

  Future<String> getOrCreateDeviceId();

  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });
  Future<void> clearTokens();

  Future<Uint8List?> getBackupKeyBytes();
  Future<void> saveBackupKeyBytes(Uint8List keyBytes);
  Future<void> clearBackupKey();

  Future<AccountUserModel?> getCachedUser();
  Future<void> saveCachedUser(AccountUserModel user);
  Future<void> clearCachedUser();

  Future<int?> getLastBackupAtMs();
  Future<void> saveLastBackupAtMs(int timestampMs);

  /// Clears sign-in credentials and cached user while keeping local workspace
  /// data untouched.
  Future<void> clearSession({bool clearBackupKey = false});
}

class AccountLocalDataSourceImpl implements AccountLocalDataSource {
  final FlutterSecureStorage _secureStorage;

  AccountLocalDataSourceImpl({required this._secureStorage});

  @override
  Future<String?> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(AppConstants.accountServerUrlKey);
    if (url == null || url.trim().isEmpty) return null;
    return url.trim();
  }

  @override
  Future<void> saveServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.accountServerUrlKey, url.trim());
  }

  @override
  Future<String?> getJoinCode() async {
    try {
      final code = await _secureStorage.read(
        key: AppConstants.accountJoinCodeKey,
      );
      if (code == null || code.trim().isEmpty) return null;
      return code.trim();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveJoinCode(String joinCode) async {
    await _secureStorage.write(
      key: AppConstants.accountJoinCodeKey,
      value: joinCode.trim().toUpperCase(),
    );
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    try {
      final existing = await _secureStorage.read(
        key: AppConstants.accountDeviceIdKey,
      );
      if (existing != null && existing.trim().length >= 8) {
        return existing.trim();
      }
    } catch (_) {
      // Regenerate below if secure storage read fails.
    }

    final rng = Random.secure();
    final bytes = List<int>.generate(12, (_) => rng.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final id = 'dev-$hex';
    try {
      await _secureStorage.write(
        key: AppConstants.accountDeviceIdKey,
        value: id,
      );
    } catch (_) {
      // Non-fatal in constrained test environments.
    }
    return id;
  }

  @override
  Future<String?> getAccessToken() async {
    try {
      final token = await _secureStorage.read(
        key: AppConstants.accountAccessTokenKey,
      );
      return (token != null && token.isNotEmpty) ? token : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      final token = await _secureStorage.read(
        key: AppConstants.accountRefreshTokenKey,
      );
      return (token != null && token.isNotEmpty) ? token : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secureStorage.write(
      key: AppConstants.accountAccessTokenKey,
      value: accessToken,
    );
    await _secureStorage.write(
      key: AppConstants.accountRefreshTokenKey,
      value: refreshToken,
    );
  }

  @override
  Future<void> clearTokens() async {
    await _secureStorage.delete(key: AppConstants.accountAccessTokenKey);
    await _secureStorage.delete(key: AppConstants.accountRefreshTokenKey);
  }

  @override
  Future<Uint8List?> getBackupKeyBytes() async {
    try {
      final raw = await _secureStorage.read(
        key: AppConstants.accountBackupKeyKey,
      );
      if (raw == null || raw.isEmpty) return null;
      final decoded = base64Decode(raw);
      return decoded.length == 32 ? Uint8List.fromList(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveBackupKeyBytes(Uint8List keyBytes) async {
    await _secureStorage.write(
      key: AppConstants.accountBackupKeyKey,
      value: base64Encode(keyBytes),
    );
  }

  @override
  Future<void> clearBackupKey() async {
    await _secureStorage.delete(key: AppConstants.accountBackupKeyKey);
  }

  @override
  Future<AccountUserModel?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.accountCachedUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return AccountUserModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveCachedUser(AccountUserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.accountCachedUserKey,
      jsonEncode(user.toJson()),
    );
    if (user.lastBackupAtMs != null) {
      await prefs.setInt(
        AppConstants.accountLastBackupMsKey,
        user.lastBackupAtMs!,
      );
    }
  }

  @override
  Future<void> clearCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.accountCachedUserKey);
  }

  @override
  Future<int?> getLastBackupAtMs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(AppConstants.accountLastBackupMsKey);
  }

  @override
  Future<void> saveLastBackupAtMs(int timestampMs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.accountLastBackupMsKey, timestampMs);
  }

  @override
  Future<void> clearSession({bool clearBackupKey = false}) async {
    await clearTokens();
    await clearCachedUser();
    if (clearBackupKey) {
      await this.clearBackupKey();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.accountLastBackupMsKey);
    }
  }
}
