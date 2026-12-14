import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsService {
  static const String _darkModeKey = 'lexora_dark_mode';
  static const String _welcomeCompletedKey = 'lexora_welcome_completed';

  // Get saved dark mode preference.
  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_darkModeKey) ?? true;
  }

  // Save dark mode preference.
  Future<void> setDarkMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_darkModeKey, isDarkMode);
  }

  Future<bool> getWelcomeCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_welcomeCompletedKey) ?? false;
  }

  Future<void> setWelcomeCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_welcomeCompletedKey, completed);
  }
}
