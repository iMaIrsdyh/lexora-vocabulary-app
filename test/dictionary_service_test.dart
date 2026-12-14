import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lexora_3018/models/word_entry.dart';
import 'package:lexora_3018/services/dictionary_service.dart';

void main() {
  group('DictionaryService', () {
    // Test 1: Berhasil mengambil data kata dari API
    test('Berhasil mengambil data kata dari API', () async {
      final client = MockClient((request) async {
        const responseBody = '''
        [
          {
            "word": "hello",
            "phonetic": "/həˈloʊ/",
            "phonetics": [],
            "meanings": [
              {
                "partOfSpeech": "exclamation",
                "definitions": [
                  {
                    "definition": "Used as a greeting.",
                    "example": "Hello, how are you?"
                  }
                ]
              }
            ],
            "sourceUrls": []
          }
        ]
        ''';

        return http.Response.bytes(
          utf8.encode(responseBody),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = DictionaryService(client: client);

      final result = await service.searchWord('hello');

      expect(result.word, 'hello');
      expect(result.phonetic, '/həˈloʊ/');
      expect(result.meanings.first.partOfSpeech, 'exclamation');
      expect(
        result.meanings.first.definitions.first.definition,
        'Used as a greeting.',
      );

      service.dispose();
    });

    // Test 2: Kata tidak ditemukan
    test('Menampilkan error ketika kata tidak ditemukan', () async {
      final client = MockClient((request) async {
        return http.Response(
          '{"title":"No Definitions Found"}',
          404,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = DictionaryService(client: client);

      await expectLater(
        service.searchWord('unknownword'),
        throwsA(isA<DictionaryException>()),
      );

      service.dispose();
    });

    // Test 3: Mengubah JSON menjadi WordEntry
    test('Mengubah JSON menjadi WordEntry', () {
      final json = {
        'word': 'study',
        'phonetic': '/ˈstʌdi/',
        'meanings': [
          {
            'partOfSpeech': 'verb',
            'definitions': [
              {
                'definition': 'To learn about something.',
                'example': 'I study English every day.',
              },
            ],
            'synonyms': ['learn'],
            'antonyms': [],
          },
        ],
        'sourceUrls': [],
      };

      final result = WordEntry.fromJson(json);

      expect(result.word, 'study');
      expect(result.phonetic, '/ˈstʌdi/');
      expect(
        result.meanings.first.definitions.first.definition,
        'To learn about something.',
      );
      expect(result.meanings.first.synonyms, contains('learn'));
    });

    test('ignores malformed optional fields from dictionary responses', () {
      final result = WordEntry.fromJson({
        'word': 'sound',
        'phonetic': 12,
        'phonetics': [
          null,
          {'text': false, 'audio': 12},
          {'text': '/saʊnd/', 'audio': 'https://example.test/sound.mp3'},
        ],
        'meanings': [
          {
            'partOfSpeech': 7,
            'definitions': [
              {
                'definition': false,
                'example': 42,
                'synonyms': ['tone', 4],
                'antonyms': null,
              },
            ],
            'synonyms': ['noise', 4],
            'antonyms': 'not-a-list',
          },
        ],
        'sourceUrls': [1, 'https://example.test'],
      });

      expect(result.phonetic, '/saʊnd/');
      expect(result.audio, 'https://example.test/sound.mp3');
      expect(result.meanings.single.partOfSpeech, isEmpty);
      expect(result.meanings.single.definitions.single.definition, isEmpty);
      expect(result.meanings.single.definitions.single.example, isNull);
      expect(result.meanings.single.synonyms, ['noise']);
      expect(result.meanings.single.antonyms, isEmpty);
      expect(result.sourceUrls, ['https://example.test']);
    });

    test('allows absent optional dictionary data but requires the word', () {
      final result = WordEntry.fromJson({'word': 'focus'});

      expect(result.phonetic, isNull);
      expect(result.audio, isNull);
      expect(result.meanings, isEmpty);
      expect(result.sourceUrls, isEmpty);
      expect(() => WordEntry.fromJson({'meanings': []}), throwsFormatException);
    });
  });
}
