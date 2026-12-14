import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexora_3018/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthService without Firebase configuration', () {
    late AuthService service;

    setUp(() {
      service = AuthService();
    });

    test('login reports missing configuration instead of succeeding', () {
      expect(
        service.signIn('learner@example.com', 'password'),
        throwsA(isA<AuthConfigurationException>()),
      );
    });

    test(
      'registration reports missing configuration instead of succeeding',
      () {
        expect(
          service.register('Learner', 'learner@example.com', 'password'),
          throwsA(isA<AuthConfigurationException>()),
        );
      },
    );

    test(
      'logout reports missing configuration instead of silently succeeding',
      () {
        expect(service.signOut(), throwsA(isA<AuthConfigurationException>()));
      },
    );
  });

  test('maps Firebase account errors to readable guidance', () {
    expect(
      AuthService.messageForError(
        FirebaseAuthException(code: 'email-already-in-use'),
      ),
      'An account already uses this email address.',
    );
    expect(
      AuthService.messageForError(
        FirebaseAuthException(code: 'operation-not-allowed'),
      ),
      'Email and password sign-in is not enabled for this Firebase project.',
    );
  });
}
