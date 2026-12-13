import '../entities/layering_recipe.dart';
import '../entities/perfume.dart';
import '../entities/wear_log.dart';

/// Clean Architecture repository contract for offline SILLAGE data persistence.
abstract class SillageRepository {
  Future<List<Perfume>> getAllPerfumes();
  Future<Perfume> insertPerfume(Perfume perfume);
  Future<void> updatePerfume(Perfume perfume);
  Future<void> deletePerfume(int id);
  Future<Perfume> toggleFavorite(int id);

  /// Atomically deducts `spraysUsed * 0.1` ml from the perfume and writes a [WearLog].
  Future<Perfume> logWear({
    required int perfumeId,
    int? recipeId,
    required int spraysUsed,
    required int tempCelsius,
    required String occasion,
  });

  Future<List<LayeringRecipe>> getAllRecipes();
  Future<LayeringRecipe> insertRecipe(LayeringRecipe recipe);
  Future<void> deleteRecipe(int id);

  Future<List<WearLog>> getAllWearLogs();
  Future<List<WearLog>> getWearLogsForPerfume(int perfumeId);

  Future<String> getLocaleCode();
  Future<void> setLocaleCode(String code);

  Future<bool> getIsDarkMode();
  Future<void> setIsDarkMode(bool isDarkMode);

  Future<String> exportWardrobeJson();
  Future<void> resetToSeedData();
}
