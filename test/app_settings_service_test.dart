import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexora_3018/services/app_settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppSettingsService', () {
    late AppSettingsService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      service = AppSettingsService();
    });

    test('Default theme is dark mode', () async {
      final result = await service.getDarkMode();

      expect(result, true);
    });

    test('Can save dark mode preference', () async {
      await service.setDarkMode(true);

      final result = await service.getDarkMode();

      expect(result, true);
    });

    test('Can change dark mode back to light mode', () async {
      await service.setDarkMode(true);
      await service.setDarkMode(false);

      final result = await service.getDarkMode();

      expect(result, false);
    });

    test('Welcome completion persists between launches', () async {
      expect(await service.getWelcomeCompleted(), false);

      await service.setWelcomeCompleted(true);

      expect(await service.getWelcomeCompleted(), true);
    });
  });
}
