import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
AppDatabase._();
static final AppDatabase instance = AppDatabase._();

Database? _db;

Future<Database> get database async {
if (_db != null) return _db!;
final dbPath = await getDatabasesPath();
final fullPath = p.join(dbPath, 'code_tutor.db');

_db = await openDatabase(
  fullPath,
  version: 2,
  onCreate: (db, version) async {
    await db.execute('''
      CREATE TABLE lessons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        language TEXT NOT NULL,
        title TEXT NOT NULL,
        summary TEXT NOT NULL,
        learn_url TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE flashcards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        language TEXT NOT NULL,
        front TEXT NOT NULL,
        back TEXT NOT NULL
      )
    ''');
  },
  onUpgrade: (db, oldVersion, newVersion) async {
    if (oldVersion < 2) {
      await db.delete('flashcards');
    }
  },
);
return _db!;
}

Future<List>> getFlashcards({String? language}) async {
final db = await database;
if (language == null || language.isEmpty) {
  return db.query('flashcards', orderBy: 'id DESC');
}
return db.query(
  'flashcards',
  where: 'language = ?',
  whereArgs: [language],
  orderBy: 'id DESC',
);
}

Future<int> insertFlashcard({
required String language,
required String front,
required String back,
}) async {
final db = await database;
return db.insert('flashcards', {
  'language': language.trim(),
  'front': front.trim(),
  'back': back.trim(),
});
}

Future<int> deleteFlashcard(int id) async {
final db = await database;
return db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
}
}
