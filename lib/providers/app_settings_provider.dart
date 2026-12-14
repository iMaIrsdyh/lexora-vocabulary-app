import 'package:flutter/foundation.dart';

import '../services/app_settings_service.dart';

class AppSettingsProvider extends ChangeNotifier {
  final AppSettingsService settingsService;

  AppSettingsProvider({required this.settingsService});

  bool _isDarkMode = true;
  bool _isLoading = true;
  bool _welcomeCompleted = false;

  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  bool get welcomeCompleted => _welcomeCompleted;

  // Load saved settings.
  Future<void> loadSettings() async {
    try {
      _isDarkMode = await settingsService.getDarkMode();
      _welcomeCompleted = await settingsService.getWelcomeCompleted();
    } catch (_) {
      _isDarkMode = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update and save theme preference.
  Future<void> setDarkMode(bool value) async {
    final previousValue = _isDarkMode;

    _isDarkMode = value;
    notifyListeners();

    try {
      await settingsService.setDarkMode(value);
    } catch (_) {
      _isDarkMode = previousValue;
      notifyListeners();
      rethrow;
    }
  }

  // Toggle theme.
  Future<void> toggleDarkMode() async {
    await setDarkMode(!_isDarkMode);
  }

  Future<void> completeWelcome() async {
    if (_welcomeCompleted) return;
    await settingsService.setWelcomeCompleted(true);
    _welcomeCompleted = true;
    notifyListeners();
  }
}
