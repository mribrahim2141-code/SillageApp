import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../seed/seed_perfumes.dart';

/// Offline-first SQLite database manager for SILLAGE.
class SillageDatabase {
  SillageDatabase({
    DatabaseFactory? factory,
    String? customPath,
  })  : _factory = factory ?? databaseFactory,
        _customPath = customPath;

  static const String dbName = 'sillage_wardrobe.db';
  static const int dbVersion = 1;

  static const String tablePerfumes = 'perfumes';
  static const String tableRecipes = 'layering_recipes';
  static const String tableWearLogs = 'wear_logs';
  static const String tableSettings = 'app_settings';

  final DatabaseFactory _factory;
  final String? _customPath;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final String path;
    if (_customPath != null) {
      path = _customPath;
    } else {
      final dbDir = await _factory.getDatabasesPath();
      path = p.join(dbDir, dbName);
    }

    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tablePerfumes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name_en TEXT NOT NULL,
        name_ar TEXT NOT NULL,
        brand_en TEXT NOT NULL,
        brand_ar TEXT NOT NULL,
        concentration TEXT NOT NULL,
        family TEXT NOT NULL,
        top_notes TEXT NOT NULL,
        heart_notes TEXT NOT NULL,
        base_notes TEXT NOT NULL,
        bottle_size_ml INTEGER NOT NULL,
        remaining_ml REAL NOT NULL,
        liquid_color_hex INTEGER NOT NULL,
        ideal_seasons TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableRecipes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        base_perfume_id INTEGER NOT NULL,
        top_perfume_id INTEGER NOT NULL,
        compatibility_score INTEGER NOT NULL,
        base_sprays INTEGER NOT NULL,
        top_sprays INTEGER NOT NULL,
        rationale_en TEXT NOT NULL,
        rationale_ar TEXT NOT NULL,
        weather_tag TEXT NOT NULL,
        user_rating REAL NOT NULL DEFAULT 4.5,
        longevity_hours INTEGER NOT NULL DEFAULT 8,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (base_perfume_id) REFERENCES $tablePerfumes(id) ON DELETE CASCADE,
        FOREIGN KEY (top_perfume_id) REFERENCES $tablePerfumes(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableWearLogs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        perfume_id INTEGER NOT NULL,
        recipe_id INTEGER,
        sprays_used INTEGER NOT NULL,
        temp_celsius INTEGER NOT NULL,
        occasion TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        FOREIGN KEY (perfume_id) REFERENCES $tablePerfumes(id) ON DELETE CASCADE,
        FOREIGN KEY (recipe_id) REFERENCES $tableRecipes(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSettings (
        setting_key TEXT PRIMARY KEY,
        setting_value TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_wear_logs_perfume ON $tableWearLogs(perfume_id, timestamp DESC)',
    );

    await seedInitialData(db);
  }

  /// Inserts the 16 curated iconic fragrances and default bilingual dark glass settings.
  Future<void> seedInitialData(DatabaseExecutor db) async {
    final batch = db.batch();
    for (final perfume in SeedPerfumes.initialCollection) {
      batch.insert(tablePerfumes, perfume.toMap());
    }
    batch.insert(
      tableSettings,
      {'setting_key': 'locale_code', 'setting_value': 'ar'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    batch.insert(
      tableSettings,
      {'setting_key': 'is_dark_mode', 'setting_value': 'true'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
