import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/app_widgets.dart';
import 'login_page.dart';
import 'register_page.dart';

class AuthGate extends StatefulWidget {
  final AuthService authService;
  final Widget child;

  const AuthGate({super.key, required this.authService, required this.child});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  int _streamRevision = 0;

  void _retry() => setState(() => _streamRevision++);

  @override
  Widget build(BuildContext context) {
    if (!widget.authService.isConfigured) return widget.child;

    return StreamBuilder<User?>(
      key: ValueKey(_streamRevision),
      stream: widget.authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: LoadingState(message: 'Checking your account...'),
            ),
          );
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is FirebaseAuthException
              ? AuthService.messageForError(error)
              : 'Could not verify your account. Check your connection and retry.';
          return _AuthStreamError(message: message, onRetry: _retry);
        }

        if (snapshot.data == null) {
          return _AuthEntryPage(authService: widget.authService);
        }

        return widget.child;
      },
    );
  }
}

class _AuthEntryPage extends StatelessWidget {
  final AuthService authService;

  const _AuthEntryPage({required this.authService});

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LoginPage(authService: authService)),
    );
  }

  void _openRegister(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RegisterPage(authService: authService)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandMark(size: 62),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome to LEXORA.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Sign in or create an account to continue.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 27),
                  AppActionButton(
                    label: 'Login',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => _openLogin(context),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _openRegister(context),
                    child: const Text('Create account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthStreamError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _AuthStreamError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorState(message: message, onRetry: onRetry),
            ),
          ),
        ),
      ),
    );
  }
}
