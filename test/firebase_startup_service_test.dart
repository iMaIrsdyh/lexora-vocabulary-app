import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexora_3018/services/firebase_startup_service.dart';

void main() {
  test('Firebase initialization succeeds without an error status', () async {
    final service = FirebaseStartupService(initialize: () async {});

    expect(await service.initialize(), isNull);
  });

  test(
    'native configuration failures are returned for guest fallback',
    () async {
      final service = FirebaseStartupService(
        initialize: () async {
          throw PlatformException(code: 'firebase/no-options');
        },
      );

      expect(await service.initialize(), 'firebase/no-options');
    },
  );
}
