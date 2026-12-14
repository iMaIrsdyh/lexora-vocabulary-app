class WordEntry {
  final String word;
  final String? phonetic;
  final String? audio;
  final List<WordMeaning> meanings;
  final List<String> sourceUrls;

  const WordEntry({
    required this.word,
    this.phonetic,
    this.audio,
    required this.meanings,
    required this.sourceUrls,
  });

  factory WordEntry.fromJson(Map<String, dynamic> json) {
    final word = json['word'];
    if (word is! String || word.trim().isEmpty) {
      throw const FormatException('Dictionary entry is missing its word.');
    }

    String? phoneticText;
    String? audioUrl;

    for (final item in _maps(json['phonetics'])) {
      phoneticText ??= _optionalString(item['text']);
      final audioCandidate = _optionalString(item['audio']);
      if (audioCandidate?.trim().isNotEmpty ?? false) {
        audioUrl ??= audioCandidate;
      }
    }

    return WordEntry(
      word: word,
      phonetic: _optionalString(json['phonetic']) ?? phoneticText,
      audio: audioUrl,
      meanings: _maps(json['meanings']).map(WordMeaning.fromJson).toList(),
      sourceUrls: _strings(json['sourceUrls']),
    );
  }

  // Convert WordEntry into JSON for SQLite storage.
  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'phonetic': phonetic,
      'phonetics': [
        {'text': phonetic, 'audio': audio},
      ],
      'meanings': meanings.map((item) => item.toJson()).toList(),
      'sourceUrls': sourceUrls,
    };
  }
}

class WordMeaning {
  final String partOfSpeech;
  final List<WordDefinition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  const WordMeaning({
    required this.partOfSpeech,
    required this.definitions,
    required this.synonyms,
    required this.antonyms,
  });

  factory WordMeaning.fromJson(Map<String, dynamic> json) {
    return WordMeaning(
      partOfSpeech: _optionalString(json['partOfSpeech']) ?? '',
      definitions: _maps(json['definitions'])
          .map(WordDefinition.fromJson)
          .toList(),
      synonyms: _strings(json['synonyms']),
      antonyms: _strings(json['antonyms']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partOfSpeech': partOfSpeech,
      'definitions': definitions.map((item) => item.toJson()).toList(),
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }
}

class WordDefinition {
  final String definition;
  final String? example;
  final List<String> synonyms;
  final List<String> antonyms;

  const WordDefinition({
    required this.definition,
    this.example,
    required this.synonyms,
    required this.antonyms,
  });

  factory WordDefinition.fromJson(Map<String, dynamic> json) {
    return WordDefinition(
      definition: _optionalString(json['definition']) ?? '',
      example: _optionalString(json['example']),
      synonyms: _strings(json['synonyms']),
      antonyms: _strings(json['antonyms']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'definition': definition,
      'example': example,
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }

}

String? _optionalString(Object? value) => value is String ? value : null;

List<String> _strings(Object? value) =>
    value is List ? value.whereType<String>().toList() : const [];

List<Map<String, dynamic>> _maps(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map(
        (item) => {
          for (final entry in item.entries)
            if (entry.key is String) entry.key as String: entry.value,
        },
      )
      .toList();
}
