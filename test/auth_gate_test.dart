import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexora_3018/pages/auth/auth_gate.dart';
import 'package:lexora_3018/services/auth_service.dart';

void main() {
  testWidgets('a configured signed-out user cannot open protected pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          authService: _SignedOutAuthService(),
          child: const Text('Protected vocabulary'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to LEXORA.'), findsOneWidget);
    expect(find.text('Protected vocabulary'), findsNothing);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back.'), findsOneWidget);
  });
}

class _SignedOutAuthService extends AuthService {
  @override
  bool get isConfigured => true;

  @override
  Stream<User?> get authStateChanges => Stream<User?>.value(null);
}
