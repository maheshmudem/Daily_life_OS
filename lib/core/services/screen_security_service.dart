import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Controls OS-level screenshot & app-switcher privacy protection (`FLAG_SECURE`
/// on Android, blur overlay on iOS when resigning active).
///
/// Silently becomes a no-op on platforms without a native handler (Web, desktop,
/// and unit tests).
class ScreenSecurityService {
  static const MethodChannel _channel = MethodChannel(
    'com.dailylifeos.app/security',
  );

  bool _isSecure = false;
  bool get isSecure => _isSecure;

  Future<void> setSecure(bool enabled) async {
    if (_isSecure == enabled) return;
    _isSecure = enabled;
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('setSecureScreen', {
        'enabled': enabled,
      });
    } on MissingPluginException {
      // Unsupported platform or unit test harness.
    } on PlatformException {
      // Best-effort hardening; never block UI flow.
    }
  }
}
