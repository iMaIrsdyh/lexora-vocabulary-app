import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexora_3018/main.dart';
import 'package:lexora_3018/models/word_entry.dart';
import 'package:lexora_3018/providers/app_settings_provider.dart';
import 'package:lexora_3018/providers/vocabulary_provider.dart';
import 'package:lexora_3018/services/app_settings_service.dart';
import 'package:lexora_3018/services/dictionary_service.dart';
import 'package:lexora_3018/services/local_database_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Welcome leads into the main app destinations', (
    WidgetTester tester,
  ) async {
    final settingsProvider = AppSettingsProvider(
      settingsService: AppSettingsService(),
    );

    await settingsProvider.loadSettings();
    final vocabularyProvider = VocabularyProvider(
      dictionaryService: _FakeDictionaryService(),
      databaseService: LocalDatabaseService(),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppSettingsProvider>.value(
            value: settingsProvider,
          ),
          ChangeNotifierProvider<VocabularyProvider>.value(
            value: vocabularyProvider,
          ),
        ],
        child: const LexoraApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('LEXORA'), findsOneWidget);
    expect(find.text('Discover the\nPower of Words.'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Master Every Word.'), findsOneWidget);
    final homeTheme = Theme.of(tester.element(find.text('Master Every Word.')));
    expect(homeTheme.textTheme.bodyMedium?.fontFamily, 'Inter');

    final logoFinder = find.byWidgetPredicate((widget) {
      if (widget is! Image) return false;
      final imageProvider = widget.image;
      return imageProvider is AssetImage &&
          imageProvider.assetName == 'assets/images/lexora_logo.png';
    });
    final logo = tester.widget<Image>(logoFinder);
    expect(logo.width, 42);
    expect(logo.height, 42);
    expect(logo.fit, BoxFit.contain);

    final banner = tester.widget<Image>(
      find.byKey(const ValueKey('home-educational-banner')),
    );
    expect(banner.fit, BoxFit.cover);
    expect(banner.loadingBuilder, isNotNull);
    expect(banner.errorBuilder, isNotNull);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore Vocabulary'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'serendipity');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('serendipity'), findsNWidgets(2));

    await tester.tap(find.text('serendipity').last);
    await tester.pumpAndSettle();
    expect(find.text('Word details'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Vocabulary'));
    await tester.pumpAndSettle();
    expect(find.text('My Vocabulary'), findsNWidgets(2));

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    settingsProvider.dispose();

    final returningSettingsProvider = AppSettingsProvider(
      settingsService: AppSettingsService(),
    );
    await returningSettingsProvider.loadSettings();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppSettingsProvider>.value(
            value: returningSettingsProvider,
          ),
          ChangeNotifierProvider<VocabularyProvider>.value(
            value: vocabularyProvider,
          ),
        ],
        child: const LexoraApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Master Every Word.'), findsOneWidget);
    expect(find.text('Get Started'), findsNothing);

    returningSettingsProvider.dispose();
  });
}

class _FakeDictionaryService extends DictionaryService {
  _FakeDictionaryService()
    : super(client: MockClient((_) async => http.Response('', 500)));

  @override
  Future<WordEntry> searchWord(String word) async {
    return WordEntry(
      word: word,
      phonetic: '/ˌser.ənˈdɪp.ə.ti/',
      meanings: const [
        WordMeaning(
          partOfSpeech: 'noun',
          definitions: [
            WordDefinition(
              definition: 'A fortunate discovery by chance.',
              example: 'Finding that book was pure serendipity.',
              synonyms: [],
              antonyms: [],
            ),
          ],
          synonyms: [],
          antonyms: [],
        ),
      ],
      sourceUrls: const [],
    );
  }
}
