import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/word_entry.dart';
import '../services/dictionary_service.dart';
import '../services/local_database_service.dart';

class VocabularyProvider extends ChangeNotifier {
  final DictionaryService dictionaryService;
  final VocabularyDatabase databaseService;

  VocabularyProvider({
    required this.dictionaryService,
    required this.databaseService,
  });

  // Search state
  WordEntry? _currentWord;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  int _searchGeneration = 0;

  // Saved vocabulary state
  final List<WordEntry> _savedWords = [];
  bool _isLoadingSavedWords = false;
  String? _savedWordsError;
  int _savedWordsLoadRequest = 0;
  int _savedWordsRevision = 0;
  Future<void> _mutationQueue = Future<void>.value();

  WordEntry? get currentWord => _currentWord;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<WordEntry> get savedWords => List.unmodifiable(_savedWords);

  bool get isLoadingSavedWords => _isLoadingSavedWords;
  String? get savedWordsError => _savedWordsError;
  int get savedWordsRevision => _savedWordsRevision;

  // Search word through Dictionary API.
  Future<void> searchWord(String word) async {
    final query = word.trim().toLowerCase();
    final generation = ++_searchGeneration;
    _searchQuery = query;

    if (query.isEmpty) {
      _isLoading = false;
      _errorMessage = 'Enter an English word to search.';
      _currentWord = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _currentWord = null;
    notifyListeners();

    try {
      final result = await dictionaryService.searchWord(query);
      if (generation == _searchGeneration) {
        _currentWord = result;
      }
    } on DictionaryException catch (error) {
      if (generation == _searchGeneration) {
        _errorMessage = error.message;
      }
    } catch (_) {
      if (generation == _searchGeneration) {
        _errorMessage = 'Something went wrong. Please try the search again.';
      }
    } finally {
      if (generation == _searchGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Load saved vocabulary from SQLite.
  Future<void> loadSavedWords() async {
    final request = ++_savedWordsLoadRequest;
    _isLoadingSavedWords = true;
    _savedWordsError = null;
    notifyListeners();

    try {
      await _mutationQueue;
      while (request == _savedWordsLoadRequest) {
        final revision = _savedWordsRevision;
        final words = await databaseService.getSavedWords();
        if (request != _savedWordsLoadRequest) return;
        if (revision != _savedWordsRevision) continue;

        _savedWords
          ..clear()
          ..addAll(words);
        _savedWordsRevision++;
        break;
      }
    } catch (_) {
      if (request == _savedWordsLoadRequest) {
        _savedWordsError = 'Could not load your saved words. Please retry.';
      }
    } finally {
      if (request == _savedWordsLoadRequest) {
        _isLoadingSavedWords = false;
        notifyListeners();
      }
    }
  }

  // Save vocabulary into SQLite.
  Future<void> saveWord(WordEntry word) {
    return _serializeMutation(() async {
      if (isSaved(word.word)) return;

      final inserted = await databaseService.insertWord(word);
      _savedWordsRevision++;
      if (inserted) {
        _savedWords.add(word);
      } else {
        final savedWords = await databaseService.getSavedWords();
        _savedWords
          ..clear()
          ..addAll(savedWords);
      }
      _savedWordsError = null;
      notifyListeners();
    });
  }

  // Delete vocabulary from SQLite.
  Future<void> removeWord(String word) {
    return _serializeMutation(() async {
      await databaseService.deleteWord(word);
      _savedWordsRevision++;
      _savedWords.removeWhere(
        (item) => item.word.trim().toLowerCase() == word.trim().toLowerCase(),
      );
      _savedWordsError = null;
      notifyListeners();
    });
  }

  // Check whether a word has been saved.
  bool isSaved(String word) {
    final normalizedWord = word.trim().toLowerCase();
    return _savedWords.any(
      (item) => item.word.trim().toLowerCase() == normalizedWord,
    );
  }

  // Save personal note.
  Future<void> savePersonalNote(String word, String note) {
    return _serializeMutation(
      () => databaseService.updatePersonalNote(word, note),
    );
  }

  // Retrieve personal note.
  Future<String> getPersonalNote(String word) async {
    await _mutationQueue;
    return databaseService.getPersonalNote(word);
  }

  Future<void> _serializeMutation(Future<void> Function() mutation) {
    final result = Completer<void>();
    _mutationQueue = _mutationQueue.then((_) async {
      try {
        await mutation();
        result.complete();
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }

  // Clear current search.
  void clearSearch() {
    _searchGeneration++;
    _searchQuery = '';
    _isLoading = false;
    _currentWord = null;
    _errorMessage = null;
    notifyListeners();
  }
}
