import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/vocabulary_provider.dart';
import 'providers/app_settings_provider.dart';

import 'pages/auth/auth_gate.dart';
import 'services/dictionary_service.dart';
import 'services/firebase_startup_service.dart';
import 'services/local_database_service.dart';
import 'services/app_settings_service.dart';
import 'services/auth_service.dart';
import 'utils/app_theme.dart';
import 'pages/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseInitializationError = await const FirebaseStartupService()
      .initialize();

  final authService = AuthService(
    initializationError: firebaseInitializationError,
  );
  runApp(
    MultiProvider(
      providers: [
        // Vocabulary state management.
        ChangeNotifierProvider(
          create: (_) {
            final provider = VocabularyProvider(
              dictionaryService: DictionaryService(),
              databaseService: LocalDatabaseService(),
            );

            provider.loadSavedWords();

            return provider;
          },
        ),

        // Application settings management.
        ChangeNotifierProvider(
          create: (_) {
            final provider = AppSettingsProvider(
              settingsService: AppSettingsService(),
            );

            provider.loadSettings();

            return provider;
          },
        ),
      ],
      child: LexoraApp(authService: authService),
    ),
  );
}

class LexoraApp extends StatelessWidget {
  final AuthService authService;

  const LexoraApp({super.key, this.authService = const AuthService()});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LEXORA 3018',

      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: AuthGate(
        authService: authService,
        child: MainShell(authService: authService),
      ),
    );
  }
}
