import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/word_entry.dart';

abstract interface class VocabularyDatabase {
  Future<bool> insertWord(WordEntry word);
  Future<List<WordEntry>> getSavedWords();
  Future<void> deleteWord(String word);
  Future<void> updatePersonalNote(String word, String note);
  Future<String> getPersonalNote(String word);
}

class LocalDatabaseService implements VocabularyDatabase {
  static const String _databaseName = 'lexora_database.db';
  static const String _tableName = 'saved_words';
  static const int _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            word TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            personal_note TEXT NOT NULL DEFAULT '',
            saved_at TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  // Insert a vocabulary word.
  @override
  Future<bool> insertWord(WordEntry word) async {
    final db = await database;

    final result = await db.insert(_tableName, {
      'word': word.word.trim().toLowerCase(),
      'data': jsonEncode(word.toJson()),
      'personal_note': '',
      'saved_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    return result > 0;
  }

  // Retrieve all saved vocabulary.
  @override
  Future<List<WordEntry>> getSavedWords() async {
    final db = await database;

    final result = await db.query(_tableName, orderBy: 'saved_at DESC');

    return result.map((row) {
      final json = jsonDecode(row['data'] as String);

      return WordEntry.fromJson(Map<String, dynamic>.from(json));
    }).toList();
  }

  // Delete a vocabulary word.
  @override
  Future<void> deleteWord(String word) async {
    final db = await database;

    await db.delete(
      _tableName,
      where: 'word = ?',
      whereArgs: [word.trim().toLowerCase()],
    );
  }

  // Save a personal note for a vocabulary word.
  @override
  Future<void> updatePersonalNote(String word, String note) async {
    final db = await database;

    await db.update(
      _tableName,
      {'personal_note': note},
      where: 'word = ?',
      whereArgs: [word.trim().toLowerCase()],
    );
  }

  // Retrieve a personal note.
  @override
  Future<String> getPersonalNote(String word) async {
    final db = await database;

    final result = await db.query(
      _tableName,
      columns: ['personal_note'],
      where: 'word = ?',
      whereArgs: [word.trim().toLowerCase()],
      limit: 1,
    );

    if (result.isEmpty) {
      return '';
    }

    return result.first['personal_note'] as String? ?? '';
  }

  // Close the database connection.
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
