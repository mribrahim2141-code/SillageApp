import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_app/data/datasources/sillage_database.dart';
import 'package:sillage_app/data/repositories/sillage_repository_impl.dart';
import 'package:sillage_app/domain/entities/enums.dart';
import 'package:sillage_app/domain/entities/layering_recipe.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late SillageDatabase db;
  late SillageRepositoryImpl repo;

  setUp(() async {
    db = SillageDatabase(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    repo = SillageRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('SQLite Offline-First Repository', () {
    test('Seeds 16 iconic fragrances covering all 8 olfactory families and 5 concentrations', () async {
      final perfumes = await repo.getAllPerfumes();
      expect(perfumes.length, 16);

      final families = perfumes.map((p) => p.family).toSet();
      expect(families.length, OlfactoryFamily.values.length);

      final concentrations = perfumes.map((p) => p.concentration).toSet();
      expect(concentrations.length, PerfumeConcentration.values.length);

      // Default preferences: Arabic RTL & Dark Glass
      expect(await repo.getLocaleCode(), 'ar');
      expect(await repo.getIsDarkMode(), isTrue);
    });

    test('logWear atomically deducts 0.1 ml per spray and stores WearLog', () async {
      final perfumes = await repo.getAllPerfumes();
      final target = perfumes.first;
      final beforeMl = target.remainingMl;

      final updated = await repo.logWear(
        perfumeId: target.id!,
        spraysUsed: 5,
        tempCelsius: 28,
        occasion: ScentOccasion.work.code,
      );

      expect(updated.remainingMl, closeTo(beforeMl - 0.5, 0.01));

      final logs = await repo.getWearLogsForPerfume(target.id!);
      expect(logs.length, 1);
      expect(logs.first.spraysUsed, 5);
      expect(logs.first.mlDeducted, closeTo(0.5, 0.01));
    });

    test('Persists saved layering recipes and exports valid JSON backup', () async {
      final perfumes = await repo.getAllPerfumes();
      final recipe = LayeringRecipe(
        basePerfumeId: perfumes[0].id!,
        topPerfumeId: perfumes[1].id!,
        compatibilityScore: 91,
        baseSprays: 2,
        topSprays: 3,
        rationaleEn: 'Balanced amber-oud fusion.',
        rationaleAr: 'دمج متناغم بين العود والعنبر.',
        weatherTag: 'Mild (24°C)',
        userRating: 5.0,
        longevityHours: 12,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

      final saved = await repo.insertRecipe(recipe);
      expect(saved.id, isNotNull);

      final allRecipes = await repo.getAllRecipes();
      expect(allRecipes.length, 1);
      expect(allRecipes.first.compatibilityScore, 91);

      final jsonString = await repo.exportWardrobeJson();
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      expect((decoded['perfumes'] as List).length, 16);
      expect((decoded['layeringRecipes'] as List).length, 1);
    });
  });
}
