import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:lexora_3018/models/word_entry.dart';
import 'package:lexora_3018/pages/explore/explore_page.dart';
import 'package:lexora_3018/providers/vocabulary_provider.dart';
import 'package:lexora_3018/services/dictionary_service.dart';
import 'package:lexora_3018/services/local_database_service.dart';

void main() {
  testWidgets('Explore shows loading, error, and retry result states', (
    tester,
  ) async {
    final dictionaryService = _RecoveringDictionaryService();
    final provider = VocabularyProvider(
      dictionaryService: dictionaryService,
      databaseService: _EmptyVocabularyDatabase(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<VocabularyProvider>.value(
        value: provider,
        child: const MaterialApp(home: Scaffold(body: ExplorePage())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start with a word.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'serendipity');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.text('Looking up your word...'), findsOneWidget);

    dictionaryService.firstRequest.completeError(
      const DictionaryException('No internet connection.'),
    );
    await tester.pumpAndSettle();
    expect(find.text('No internet connection.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('serendipity'), findsNWidgets(2));
    expect(dictionaryService.requestCount, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
    dictionaryService.dispose();
  });
}

class _RecoveringDictionaryService extends DictionaryService {
  _RecoveringDictionaryService()
    : super(client: MockClient((_) async => http.Response('', 500)));

  final firstRequest = Completer<WordEntry>();
  int requestCount = 0;

  @override
  Future<WordEntry> searchWord(String word) {
    requestCount++;
    if (requestCount == 1) return firstRequest.future;
    return Future.value(
      WordEntry(
        word: word,
        meanings: const [
          WordMeaning(
            partOfSpeech: 'noun',
            definitions: [
              WordDefinition(
                definition: 'A fortunate discovery by chance.',
                synonyms: [],
                antonyms: [],
              ),
            ],
            synonyms: [],
            antonyms: [],
          ),
        ],
        sourceUrls: const [],
      ),
    );
  }
}

class _EmptyVocabularyDatabase implements VocabularyDatabase {
  @override
  Future<bool> insertWord(WordEntry word) async => true;

  @override
  Future<List<WordEntry>> getSavedWords() async => [];

  @override
  Future<void> deleteWord(String word) async {}

  @override
  Future<void> updatePersonalNote(String word, String note) async {}

  @override
  Future<String> getPersonalNote(String word) async => '';
}
