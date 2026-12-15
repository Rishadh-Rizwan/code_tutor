// SQLite offline storage (CRUD)

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/flashcard_model.dart';

// Handles local SQLite persistence so flashcards work completely offline
class LocalDbService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'syntax_card.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Create local table for offline flashcard storage
        await db.execute('''
          CREATE TABLE flashcards(
            id TEXT PRIMARY KEY,
            language TEXT,
            topic TEXT,
            codeLine TEXT,
            explanation TEXT,
            isMastered INTEGER,
            isSynced INTEGER
          )
        ''');
      },
    );
  }

  // CREATE / UPSERT local flashcard
  Future<void> saveFlashcard(Flashcard card) async {
    final db = await database;
    await db.insert(
      'flashcards',
      card.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ all local flashcards
  Future<List<Flashcard>> getFlashcards() async {
    final db = await database;
    final maps = await db.query('flashcards');
    return maps.map((map) => Flashcard.fromMap(map)).toList();
  }

  // DELETE local flashcard
  Future<void> deleteFlashcard(String id) async {
    final db = await database;
    await db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }
}
