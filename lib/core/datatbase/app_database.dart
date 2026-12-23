import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._() : _testDatabase = null;

  static final AppDatabase instance = AppDatabase._();

  AppDatabase.forTesting(Database testDatabase) : _testDatabase = testDatabase;

  final Database? _testDatabase;

  static const String _databaseName = 'wordloom.db';
  static const int _databaseVersion = 1;

  Database? _database;

  // Future<Database> get database async {
  //   if (_database != null) return _database!;

  //   final dbPath = await getDatabasesPath();
  //   final path = p.join(dbPath, _databaseName);

  //   _database = await openDatabase(
  //     path,
  //     version: _databaseVersion,
  //     onConfigure: (db) async {
  //       await db.execute('PRAGMA foreign_keys = ON');
  //     },
  //     onCreate: _onCreate,
  //     onUpgrade: _onUpgrade,
  //   );

  //   return _database!;
  // }

  Future<Database> get database async {
    if (_testDatabase != null) {
      return _testDatabase;
    }

    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        word TEXT NOT NULL,
        normalized_word TEXT NOT NULL UNIQUE,
        meaning TEXT NOT NULL,
        example TEXT NOT NULL,
        date_added INTEGER NOT NULL,
        next_review_at INTEGER,
        interval_stage INTEGER NOT NULL DEFAULT 0,
        mastered INTEGER NOT NULL DEFAULT 0,
        last_reviewed_at INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE revision_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        word_id INTEGER NOT NULL,
        reviewed_at INTEGER NOT NULL,
        outcome TEXT NOT NULL
          CHECK (outcome IN ('remembered', 'forgot')),
        interval_before_days INTEGER,
        interval_after_days INTEGER,
        FOREIGN KEY (word_id)
          REFERENCES words(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_words_next_review
      ON words(mastered, next_review_at)
    ''');

    await db.execute('''
      CREATE INDEX idx_words_date_added
      ON words(date_added DESC)
    ''');

    await db.execute('''
      CREATE INDEX idx_revision_history_reviewed_at
      ON revision_history(reviewed_at)
    ''');

    await db.execute('''
      CREATE INDEX idx_revision_history_word_id
      ON revision_history(word_id)
    ''');

    final now = DateTime.now().millisecondsSinceEpoch;

    await db.insert('app_settings', {
      'key': 'revision_reminder_enabled',
      'value': 'true',
      'updated_at': now,
    });

    await db.insert('app_settings', {
      'key': 'revision_reminder_minutes',
      'value': '1200',
      'updated_at': now,
    });

    await db.insert('app_settings', {
      'key': 'new_word_reminder_enabled',
      'value': 'true',
      'updated_at': now,
    });

    await db.insert('app_settings', {
      'key': 'new_word_reminder_minutes',
      'value': '1080',
      'updated_at': now,
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Add version-specific migrations here as the schema evolves.
    // Example:
    // if (oldVersion < 2) {
    //   await db.execute('ALTER TABLE words ADD COLUMN ...');
    // }
  }

  // Future<void> close() async {
  //   await _database?.close();
  //   _database = null;
  // }
  Future<void> close() async {
    if (_testDatabase != null) {
      return;
    }

    await _database?.close();
    _database = null;
  }
}
