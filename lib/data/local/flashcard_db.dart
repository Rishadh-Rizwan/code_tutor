
import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/flashcard.dart';

class FlashcardDb {
  static final FlashcardDb instance = FlashcardDb._internal();
  FlashcardDb._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'code_tutor.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(
      'CREATE TABLE flashcards ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'remote_id TEXT, '
          'language TEXT NOT NULL, '
          'title TEXT NOT NULL, '
          'code_snippet TEXT NOT NULL, '
          'note TEXT NOT NULL, '
          'is_synced INTEGER NOT NULL DEFAULT 0, '
          'updated_at TEXT NOT NULL'
          ')',
    );
    await _createPendingDeletesTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createPendingDeletesTable(db);
    }
  }

  Future<void> _createPendingDeletesTable(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS pending_deletes ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'remote_id TEXT NOT NULL'
          ')',
    );
  }

  Future<List<Flashcard>> getAllFlashcards() async {
    final db = await database;
    final rows = await db.query('flashcards', orderBy: 'updated_at DESC');
    return rows.map((row) => Flashcard.fromMap(row)).toList();
  }

  Future<List<Flashcard>> getUnsyncedFlashcards() async {
    final db = await database;
    final rows = await db.query(
      'flashcards',
      where: 'is_synced = ?',
      whereArgs: [0],
    );
    return rows.map((row) => Flashcard.fromMap(row)).toList();
  }

  Future<int> upsertFlashcard(Flashcard card) async {
    final db = await database;
    if (card.id == null) {
      return db.insert('flashcards', card.toMap());
    }
    return db.update(
      'flashcards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<void> deleteFlashcardById(int id) async {
    final db = await database;
    await db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markAsSynced(int id, {String? remoteId}) async {
    final db = await database;
    final values = <String, Object?>{'is_synced': 1};
    if (remoteId != null && remoteId.isNotEmpty) {
      values['remote_id'] = remoteId;
    }
    await db.update('flashcards', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> addPendingDelete(String remoteId) async {
    final db = await database;
    await db.insert('pending_deletes', {'remote_id': remoteId});
  }

  Future<List<Map<String, Object?>>> getPendingDeletes() async {
    final db = await database;
    return db.query('pending_deletes', orderBy: 'id ASC');
  }

  Future<void> removePendingDelete(int queueId) async {
    final db = await database;
    await db.delete(
      'pending_deletes',
      where: 'id = ?',
      whereArgs: [queueId],
    );
  }
}
