import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether the user has finished first-run onboarding.
class OnboardingPreferences {
  static const String completedKey = 'onboarding_completed_v1';
  static const String startModeKey = 'onboarding_start_mode_v1';

  static Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(completedKey) ?? false;
  }

  static Future<void> markCompleted({required String startMode}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(completedKey, true);
    await prefs.setString(startModeKey, startMode);
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(completedKey);
    await prefs.remove(startModeKey);
  }
}
