import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../domain/entities/layering_recipe.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/wear_log.dart';
import '../../domain/repositories/sillage_repository.dart';
import '../datasources/sillage_database.dart';

/// SQLite-backed implementation of [SillageRepository].
class SillageRepositoryImpl implements SillageRepository {
  SillageRepositoryImpl(this._dbProvider);

  final SillageDatabase _dbProvider;

  @override
  Future<List<Perfume>> getAllPerfumes() async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      SillageDatabase.tablePerfumes,
      orderBy: 'is_favorite DESC, id ASC',
    );
    return rows.map(Perfume.fromMap).toList(growable: false);
  }

  @override
  Future<Perfume> insertPerfume(Perfume perfume) async {
    final db = await _dbProvider.database;
    final id = await db.insert(
      SillageDatabase.tablePerfumes,
      perfume.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return perfume.copyWith(id: id);
  }

  @override
  Future<void> updatePerfume(Perfume perfume) async {
    if (perfume.id == null) return;
    final db = await _dbProvider.database;
    await db.update(
      SillageDatabase.tablePerfumes,
      perfume.toMap(),
      where: 'id = ?',
      whereArgs: [perfume.id],
    );
  }

  @override
  Future<void> deletePerfume(int id) async {
    final db = await _dbProvider.database;
    await db.delete(
      SillageDatabase.tablePerfumes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<Perfume> toggleFavorite(int id) async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      SillageDatabase.tablePerfumes,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('Perfume with id=$id not found');
    }
    final current = Perfume.fromMap(rows.first);
    final updated = current.copyWith(isFavorite: !current.isFavorite);
    await db.update(
      SillageDatabase.tablePerfumes,
      {'is_favorite': updated.isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    return updated;
  }

  @override
  Future<Perfume> logWear({
    required int perfumeId,
    int? recipeId,
    required int spraysUsed,
    required int tempCelsius,
    required String occasion,
  }) async {
    final db = await _dbProvider.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        SillageDatabase.tablePerfumes,
        where: 'id = ?',
        whereArgs: [perfumeId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw StateError('Perfume with id=$perfumeId not found');
      }

      final perfume = Perfume.fromMap(rows.first);
      final deduction = spraysUsed * 0.1;
      final newRemaining = double.parse(
        (perfume.remainingMl - deduction)
            .clamp(0.0, perfume.bottleSizeMl.toDouble())
            .toStringAsFixed(2),
      );

      await txn.update(
        SillageDatabase.tablePerfumes,
        {'remaining_ml': newRemaining},
        where: 'id = ?',
        whereArgs: [perfumeId],
      );

      final log = WearLog(
        perfumeId: perfumeId,
        recipeId: recipeId,
        spraysUsed: spraysUsed,
        tempCelsius: tempCelsius,
        occasion: occasion,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      await txn.insert(SillageDatabase.tableWearLogs, log.toMap());

      return perfume.copyWith(remainingMl: newRemaining);
    });
  }

  @override
  Future<List<LayeringRecipe>> getAllRecipes() async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      SillageDatabase.tableRecipes,
      orderBy: 'created_at DESC',
    );
    return rows.map(LayeringRecipe.fromMap).toList(growable: false);
  }

  @override
  Future<LayeringRecipe> insertRecipe(LayeringRecipe recipe) async {
    final db = await _dbProvider.database;
    final id = await db.insert(
      SillageDatabase.tableRecipes,
      recipe.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return recipe.copyWith(id: id);
  }

  @override
  Future<void> deleteRecipe(int id) async {
    final db = await _dbProvider.database;
    await db.delete(
      SillageDatabase.tableRecipes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<WearLog>> getAllWearLogs() async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      SillageDatabase.tableWearLogs,
      orderBy: 'timestamp DESC',
      limit: 200,
    );
    return rows.map(WearLog.fromMap).toList(growable: false);
  }

  @override
  Future<List<WearLog>> getWearLogsForPerfume(int perfumeId) async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      SillageDatabase.tableWearLogs,
      where: 'perfume_id = ?',
      whereArgs: [perfumeId],
      orderBy: 'timestamp DESC',
      limit: 30,
    );
    return rows.map(WearLog.fromMap).toList(growable: false);
  }

  @override
  Future<String> getLocaleCode() async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      SillageDatabase.tableSettings,
      where: 'setting_key = ?',
      whereArgs: ['locale_code'],
      limit: 1,
    );
    if (rows.isEmpty) return 'ar';
    return (rows.first['setting_value'] as String?) ?? 'ar';
  }

  @override
  Future<void> setLocaleCode(String code) async {
    final db = await _dbProvider.database;
    await db.insert(
      SillageDatabase.tableSettings,
      {'setting_key': 'locale_code', 'setting_value': code},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<bool> getIsDarkMode() async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      SillageDatabase.tableSettings,
      where: 'setting_key = ?',
      whereArgs: ['is_dark_mode'],
      limit: 1,
    );
    if (rows.isEmpty) return true;
    return (rows.first['setting_value'] as String?) != 'false';
  }

  @override
  Future<void> setIsDarkMode(bool isDarkMode) async {
    final db = await _dbProvider.database;
    await db.insert(
      SillageDatabase.tableSettings,
      {
        'setting_key': 'is_dark_mode',
        'setting_value': isDarkMode ? 'true' : 'false',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<String> exportWardrobeJson() async {
    final perfumes = await getAllPerfumes();
    final recipes = await getAllRecipes();
    final logs = await getAllWearLogs();

    final payload = {
      'app': 'SILLAGE (سيّاج)',
      'schemaVersion': SillageDatabase.dbVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'summary': {
        'totalBottles': perfumes.length,
        'totalRemainingMl': double.parse(
          perfumes
              .fold<double>(0.0, (sum, p) => sum + p.remainingMl)
              .toStringAsFixed(2),
        ),
        'savedRecipesCount': recipes.length,
        'wearLogsCount': logs.length,
      },
      'perfumes': perfumes.map((p) => p.toJson()).toList(growable: false),
      'layeringRecipes': recipes.map((r) => r.toJson()).toList(growable: false),
      'wearLogs': logs.map((l) => l.toJson()).toList(growable: false),
    };

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(payload);
  }

  @override
  Future<void> resetToSeedData() async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      await txn.delete(SillageDatabase.tableWearLogs);
      await txn.delete(SillageDatabase.tableRecipes);
      await txn.delete(SillageDatabase.tablePerfumes);
      await _dbProvider.seedInitialData(txn);
    });
  }
}
