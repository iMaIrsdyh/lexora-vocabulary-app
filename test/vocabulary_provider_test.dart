import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lexora_3018/models/word_entry.dart';
import 'package:lexora_3018/providers/vocabulary_provider.dart';
import 'package:lexora_3018/services/dictionary_service.dart';
import 'package:lexora_3018/services/local_database_service.dart';

void main() {
  group('VocabularyProvider search state', () {
    late _ControlledDictionaryService dictionaryService;
    late _MemoryVocabularyDatabase databaseService;
    late VocabularyProvider provider;

    setUp(() {
      dictionaryService = _ControlledDictionaryService();
      databaseService = _MemoryVocabularyDatabase();
      provider = VocabularyProvider(
        dictionaryService: dictionaryService,
        databaseService: databaseService,
      );
    });

    tearDown(() {
      dictionaryService.dispose();
      provider.dispose();
    });

    test('keeps only the latest submitted search result', () async {
      final olderSearch = provider.searchWord('first');
      final newerSearch = provider.searchWord('second');

      dictionaryService.requests['second']!.complete(_word('second'));
      await newerSearch;
      dictionaryService.requests['first']!.complete(_word('first'));
      await olderSearch;

      expect(provider.searchQuery, 'second');
      expect(provider.currentWord?.word, 'second');
      expect(provider.isLoading, isFalse);
    });

    test('clearing search invalidates an in-flight response', () async {
      final pendingSearch = provider.searchWord('first');
      provider.clearSearch();

      dictionaryService.requests['first']!.complete(_word('first'));
      await pendingSearch;

      expect(provider.searchQuery, isEmpty);
      expect(provider.currentWord, isNull);
      expect(provider.isLoading, isFalse);
    });

    test('saved words and notes survive provider recreation', () async {
      final word = _word('serendipity');
      await provider.loadSavedWords();
      await provider.saveWord(word);
      await provider.savePersonalNote(' SERENDIPITY ', 'A lucky discovery.');

      final restartedProvider = VocabularyProvider(
        dictionaryService: _ControlledDictionaryService(),
        databaseService: databaseService,
      );
      await restartedProvider.loadSavedWords();

      expect(restartedProvider.savedWords.single.word, 'serendipity');
      expect(restartedProvider.isSaved(' SERENDIPITY '), isTrue);
      expect(
        await restartedProvider.getPersonalNote('SERENDIPITY'),
        'A lucky discovery.',
      );

      await restartedProvider.removeWord(' Serendipity ');
      expect(restartedProvider.savedWords, isEmpty);
      await provider.loadSavedWords();
      expect(provider.savedWords, isEmpty);
      restartedProvider.dispose();
    });

    test(
      'a read racing with a save reloads the updated database snapshot',
      () async {
        databaseService.delayNextRead();
        final load = provider.loadSavedWords();
        await databaseService.readStarted.future;

        await provider.saveWord(_word('serendipity'));
        databaseService.releaseRead.complete();
        await load;

        expect(provider.savedWords.map((word) => word.word), ['serendipity']);
      },
    );

    test('read errors are exposed and a later load can retry', () async {
      databaseService.failNextRead = true;
      await provider.loadSavedWords();
      expect(provider.savedWordsError, isNotNull);

      await provider.loadSavedWords();
      expect(provider.savedWordsError, isNull);
    });
  });
}

WordEntry _word(String value) =>
    WordEntry(word: value, meanings: const [], sourceUrls: const []);

class _ControlledDictionaryService extends DictionaryService {
  _ControlledDictionaryService()
    : super(client: MockClient((_) async => http.Response('', 500)));

  final Map<String, Completer<WordEntry>> requests = {};

  @override
  Future<WordEntry> searchWord(String word) {
    final request = Completer<WordEntry>();
    requests[word] = request;
    return request.future;
  }
}

class _MemoryVocabularyDatabase implements VocabularyDatabase {
  final Map<String, WordEntry> _words = {};
  final Map<String, String> _notes = {};
  bool _delayRead = false;
  bool failNextRead = false;
  final readStarted = Completer<void>();
  final releaseRead = Completer<void>();

  void delayNextRead() => _delayRead = true;

  @override
  Future<bool> insertWord(WordEntry word) async {
    final key = word.word.trim().toLowerCase();
    if (_words.containsKey(key)) return false;
    _words[key] = word;
    _notes[key] = '';
    return true;
  }

  @override
  Future<List<WordEntry>> getSavedWords() async {
    final snapshot = _words.values.toList();
    if (failNextRead) {
      failNextRead = false;
      throw StateError('Test read failure');
    }
    if (_delayRead) {
      _delayRead = false;
      readStarted.complete();
      await releaseRead.future;
    }
    return snapshot;
  }

  @override
  Future<void> deleteWord(String word) async {
    final key = word.trim().toLowerCase();
    _words.remove(key);
    _notes.remove(key);
  }

  @override
  Future<void> updatePersonalNote(String word, String note) async {
    final key = word.trim().toLowerCase();
    if (_words.containsKey(key)) _notes[key] = note;
  }

  @override
  Future<String> getPersonalNote(String word) async =>
      _notes[word.trim().toLowerCase()] ?? '';
}
