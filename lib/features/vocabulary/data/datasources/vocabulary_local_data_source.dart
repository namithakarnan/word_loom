// This layer executes the actual database queries.

import 'package:sqflite/sqflite.dart';
import 'package:word_loom/core/datatbase/app_database.dart';

import '../models/vocabulary_word_model.dart';

class VocabularyLocalDataSource {
  final AppDatabase appDatabase;

  VocabularyLocalDataSource({required this.appDatabase});

  Future<int> addWord(VocabularyWordModel word) async {
    final db = await appDatabase.database;

    return db.insert(
      'words',
      word.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<VocabularyWordModel>> getAllWords() async {
    final db = await appDatabase.database;

    final maps = await db.query('words', orderBy: 'date_added DESC, id DESC');

    return maps.map(VocabularyWordModel.fromMap).toList();
  }

  Future<List<VocabularyWordModel>> searchWords(String query) async {
    final db = await appDatabase.database;
    final trimmedQuery = query.trim();

    final maps = await db.query(
      'words',
      where: 'word LIKE ?',
      whereArgs: ['%$trimmedQuery%'],
      orderBy: 'date_added DESC, id DESC',
    );

    return maps.map(VocabularyWordModel.fromMap).toList();
  }

  Future<VocabularyWordModel?> getWordById(int id) async {
    final db = await appDatabase.database;

    final maps = await db.query(
      'words',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    return VocabularyWordModel.fromMap(maps.first);
  }

  Future<void> updateWord(VocabularyWordModel word) async {
    if (word.id == null) {
      throw ArgumentError('Cannot update a word without an ID.');
    }

    final db = await appDatabase.database;

    await db.update(
      'words',
      word.toMap(),
      where: 'id = ?',
      whereArgs: [word.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> deleteWord(int id) async {
    final db = await appDatabase.database;

    await db.delete('words', where: 'id = ?', whereArgs: [id]);
  }
}
