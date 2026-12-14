import 'package:flutter/widgets.dart';

import '../../data/services/backup_service.dart';
import '../../data/services/wear_calendar_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/layering_recipe.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/wear_log.dart';
import '../../domain/repositories/sillage_repository.dart';
import '../../domain/services/layering_engine.dart';
import '../../l10n/app_strings.dart';
import '../../l10n/note_translations.dart';

/// Application state controller coordinating SQLite repository & [LayeringEngine].
class SillageController extends ChangeNotifier {
  SillageController({
    required SillageRepository repository,
    LayeringEngine engine = const LayeringEngine(),
  })  : _repository = repository,
        _engine = engine;

  final SillageRepository _repository;
  final LayeringEngine _engine;

  bool _isLoading = true;
  bool _isArabic = true;
  bool _isDarkMode = true;
  int _activeTabIndex = 0;

  List<Perfume> _perfumes = const [];
  List<LayeringRecipe> _recipes = const [];
  List<WearLog> _wearLogs = const [];

  // Wardrobe search/filter state
  String _searchQuery = '';
  OlfactoryFamily? _selectedFamily;
  bool _favoritesOnly = false;

  // Shared climate & occasion state
  int _tempC = 24;
  int _humidityPct = 45;
  ScentOccasion _occasion = ScentOccasion.evening;

  // Layer Lab selected perfume IDs
  int? _labFirstPerfumeId;
  int? _labSecondPerfumeId;

  // Getters
  bool get isLoading => _isLoading;
  bool get isArabic => _isArabic;
  bool get isDarkMode => _isDarkMode;
  int get activeTabIndex => _activeTabIndex;
  Locale get locale => Locale(_isArabic ? 'ar' : 'en');
  TextDirection get textDirection =>
      _isArabic ? TextDirection.rtl : TextDirection.ltr;
  AppStrings get strings => AppStrings(isArabic: _isArabic);
  LayeringEngine get engine => _engine;

  List<Perfume> get perfumes => _perfumes;
  List<LayeringRecipe> get recipes => _recipes;
  List<WearLog> get wearLogs => _wearLogs;

  String get searchQuery => _searchQuery;
  OlfactoryFamily? get selectedFamily => _selectedFamily;
  bool get favoritesOnly => _favoritesOnly;

  int get tempC => _tempC;
  int get humidityPct => _humidityPct;
  ScentOccasion get occasion => _occasion;

  int? get labFirstPerfumeId => _labFirstPerfumeId;
  int? get labSecondPerfumeId => _labSecondPerfumeId;

  Perfume? perfumeById(int? id) {
    if (id == null) return null;
    for (final p in _perfumes) {
      if (p.id == id) return p;
    }
    return null;
  }

  Perfume? get labFirstPerfume => perfumeById(_labFirstPerfumeId);
  Perfume? get labSecondPerfume => perfumeById(_labSecondPerfumeId);

  /// Top candidate perfume for One-Tap Quick Wear Check-in on the home screen.
  Perfume? get quickWearCandidate {
    final daily = dailySingleRecommendations;
    if (daily.isNotEmpty) return daily.first.perfume;
    if (_perfumes.isNotEmpty) return _perfumes.first;
    return null;
  }

  LayeringResult? get currentLayeringResult {
    final first = labFirstPerfume;
    final second = labSecondPerfume;
    if (first == null || second == null) return null;
    return _engine.evaluatePair(
      first,
      second,
      tempC: _tempC,
      humidityPct: _humidityPct,
    );
  }

  int get totalBottles => _perfumes.length;

  double get totalRemainingMl =>
      _perfumes.fold<double>(0.0, (sum, p) => sum + p.remainingMl);

  int get lowStockCount => _perfumes.where((p) => p.isLowStock).length;

  List<Perfume> get filteredPerfumes {
    final q = _searchQuery.trim().toLowerCase();
    return _perfumes.where((p) {
      if (_favoritesOnly && !p.isFavorite) return false;
      if (_selectedFamily != null && p.family != _selectedFamily) return false;
      if (q.isEmpty) return true;
      final haystack = [
        p.nameEn,
        p.nameAr,
        p.brandEn,
        p.brandAr,
        p.concentration.code,
        p.family.labelEn,
        p.family.labelAr,
        ...p.allNotes,
        ...p.allNotes.map((n) => NoteTranslations.localize(n, true)),
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList(growable: false);
  }

  List<DailySingleRecommendation> get dailySingleRecommendations =>
      _engine.recommendDailySingles(
        _perfumes,
        tempC: _tempC,
        humidityPct: _humidityPct,
        occasion: _occasion,
        limit: 3,
      );

  List<DailyLayeringRecommendation> get dailyLayeringRecommendations =>
      _engine.recommendDailyLayerings(
        _perfumes,
        _recipes,
        tempC: _tempC,
        humidityPct: _humidityPct,
        occasion: _occasion,
        limit: 2,
      );

  /// Initializes offline SQLite data and persisted user preferences.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final localeCode = await _repository.getLocaleCode();
    _isArabic = localeCode != 'en';
    _isDarkMode = await _repository.getIsDarkMode();

    await _reloadData();

    // Pre-select a compelling default pair in the Layer Lab if available.
    if (_perfumes.length >= 2) {
      final best = _engine.findBestAutoMatch(
        _perfumes,
        tempC: _tempC,
        humidityPct: _humidityPct,
      );
      if (best != null) {
        _labFirstPerfumeId = best.basePerfume.id;
        _labSecondPerfumeId = best.topPerfume.id;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _reloadData() async {
    _perfumes = await _repository.getAllPerfumes();
    _recipes = await _repository.getAllRecipes();
    _wearLogs = await _repository.getAllWearLogs();

    // Ensure selected Lab IDs still exist.
    if (perfumeById(_labFirstPerfumeId) == null) {
      _labFirstPerfumeId = null;
    }
    if (perfumeById(_labSecondPerfumeId) == null) {
      _labSecondPerfumeId = null;
    }
  }

  void setActiveTab(int index) {
    if (index == _activeTabIndex) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedFamily(OlfactoryFamily? family) {
    _selectedFamily = family;
    _favoritesOnly = false;
    notifyListeners();
  }

  void setFavoritesOnly(bool enabled) {
    _favoritesOnly = enabled;
    if (enabled) _selectedFamily = null;
    notifyListeners();
  }

  void updateClimate({int? tempC, int? humidityPct, ScentOccasion? occasion}) {
    if (tempC != null) _tempC = tempC.clamp(5, 48);
    if (humidityPct != null) _humidityPct = humidityPct.clamp(10, 95);
    if (occasion != null) _occasion = occasion;
    notifyListeners();
  }

  void applyClimatePreset(ClimatePreset preset) {
    _tempC = preset.tempC;
    _humidityPct = preset.humidityPct;
    _occasion = preset.defaultOccasion;
    notifyListeners();
  }

  void selectLabFirstPerfume(int? id) {
    _labFirstPerfumeId = id;
    notifyListeners();
  }

  void selectLabSecondPerfume(int? id) {
    _labSecondPerfumeId = id;
    notifyListeners();
  }

  void swapLabPerfumes() {
    final tmp = _labFirstPerfumeId;
    _labFirstPerfumeId = _labSecondPerfumeId;
    _labSecondPerfumeId = tmp;
    notifyListeners();
  }

  void openPairInLab(int baseId, int topId) {
    _labFirstPerfumeId = baseId;
    _labSecondPerfumeId = topId;
    _activeTabIndex = 1;
    notifyListeners();
  }

  /// Runs deterministic Auto-Match across the entire wardrobe for current climate.
  LayeringResult? runSmartAutoMatch() {
    final best = _engine.findBestAutoMatch(
      _perfumes,
      tempC: _tempC,
      humidityPct: _humidityPct,
    );
    if (best != null) {
      _labFirstPerfumeId = best.basePerfume.id;
      _labSecondPerfumeId = best.topPerfume.id;
      notifyListeners();
    }
    return best;
  }

  Future<Perfume> addPerfume(Perfume perfume) async {
    final inserted = await _repository.insertPerfume(perfume);
    await _reloadData();
    notifyListeners();
    return inserted;
  }

  Future<void> updatePerfume(Perfume perfume) async {
    await _repository.updatePerfume(perfume);
    await _reloadData();
    notifyListeners();
  }

  Future<void> deletePerfume(int id) async {
    await _repository.deletePerfume(id);
    await _reloadData();
    notifyListeners();
  }

  Future<void> toggleFavorite(int id) async {
    await _repository.toggleFavorite(id);
    await _reloadData();
    notifyListeners();
  }

  Future<Perfume> logWear({
    required int perfumeId,
    int? recipeId,
    required int spraysUsed,
    int? tempCelsius,
    ScentOccasion? occasion,
  }) async {
    final updated = await _repository.logWear(
      perfumeId: perfumeId,
      recipeId: recipeId,
      spraysUsed: spraysUsed,
      tempCelsius: tempCelsius ?? _tempC,
      occasion: (occasion ?? _occasion).code,
    );
    await _reloadData();
    notifyListeners();
    return updated;
  }

  /// One-tap wear check-in for a single perfume: deducts sprays & records in Wear Calendar.
  Future<void> quickLogSingleWear(
    Perfume perfume, {
    int sprays = 3,
    String note = '',
  }) async {
    if (perfume.id != null && sprays > 0) {
      await _repository.logWear(
        perfumeId: perfume.id!,
        spraysUsed: sprays,
        tempCelsius: _tempC,
        occasion: _occasion.code,
      );
    }

    final now = DateTime.now();
    await WearCalendarService.addEntry(
      WearLogEntry(
        id: 'quick_${now.millisecondsSinceEpoch}',
        dateKey: WearCalendarService.formatDateKey(now),
        perfumeId: perfume.id,
        nameAr: perfume.localizedName(true),
        nameEn: perfume.localizedName(false),
        brandAr: perfume.localizedBrand(true),
        brandEn: perfume.localizedBrand(false),
        colorHex: perfume.liquidColorHex,
        sprays: sprays,
        note: note.isNotEmpty
            ? note
            : (_isArabic ? 'تطيّب سريع بضغطة واحدة' : 'One-Tap Quick Check-in'),
      ),
    );

    await _reloadData();
    notifyListeners();
  }

  /// One-tap wear check-in for a 2-perfume layering blend from Layer Lab.
  Future<void> quickLogBlendWear({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required int baseSprays,
    required int topSprays,
    int? recipeId,
  }) async {
    if (basePerfume.id != null && baseSprays > 0) {
      await _repository.logWear(
        perfumeId: basePerfume.id!,
        recipeId: recipeId,
        spraysUsed: baseSprays,
        tempCelsius: _tempC,
        occasion: _occasion.code,
      );
    }
    if (topPerfume.id != null && topSprays > 0) {
      await _repository.logWear(
        perfumeId: topPerfume.id!,
        recipeId: recipeId,
        spraysUsed: topSprays,
        tempCelsius: _tempC,
        occasion: _occasion.code,
      );
    }

    final now = DateTime.now();
    await WearCalendarService.addEntry(
      WearLogEntry(
        id: 'blend_${now.millisecondsSinceEpoch}',
        dateKey: WearCalendarService.formatDateKey(now),
        perfumeId: basePerfume.id,
        nameAr:
            '${basePerfume.localizedName(true)} + ${topPerfume.localizedName(true)}',
        nameEn:
            '${basePerfume.localizedName(false)} + ${topPerfume.localizedName(false)}',
        brandAr:
            '${basePerfume.localizedBrand(true)} × ${topPerfume.localizedBrand(true)}',
        brandEn:
            '${basePerfume.localizedBrand(false)} × ${topPerfume.localizedBrand(false)}',
        colorHex: basePerfume.liquidColorHex,
        sprays: baseSprays + topSprays,
        note: _isArabic
            ? 'خلطة مختبر الدمج ($baseSprays أساس + $topSprays رفع)'
            : 'Layer Lab Blend ($baseSprays base + $topSprays lift)',
      ),
    );

    await _reloadData();
    notifyListeners();
  }

  /// One-tap wear check-in for Gulf Perfuming Ritual (Oud Oil + Bakhoor + Spray).
  Future<void> quickLogGulfRitualWear({
    int? sprayPerfumeId,
    required int sprays,
    required String oilNameAr,
    required String oilNameEn,
    required String bakhoorNameAr,
    required String bakhoorNameEn,
    required String sprayNameAr,
    required String sprayNameEn,
    required String sprayBrandAr,
    required String sprayBrandEn,
    required int colorHex,
  }) async {
    if (sprayPerfumeId != null && sprays > 0) {
      await _repository.logWear(
        perfumeId: sprayPerfumeId,
        spraysUsed: sprays,
        tempCelsius: _tempC,
        occasion: _occasion.code,
      );
    }

    final now = DateTime.now();
    await WearCalendarService.addEntry(
      WearLogEntry(
        id: 'gulf_${now.millisecondsSinceEpoch}',
        dateKey: WearCalendarService.formatDateKey(now),
        perfumeId: sprayPerfumeId,
        nameAr: '$oilNameAr + $sprayNameAr',
        nameEn: '$oilNameEn + $sprayNameEn',
        brandAr: sprayBrandAr,
        brandEn: sprayBrandEn,
        colorHex: colorHex,
        sprays: sprays,
        note: _isArabic
            ? 'تطيّب خليجي: $oilNameAr • $bakhoorNameAr'
            : 'Gulf Ritual: $oilNameEn • $bakhoorNameEn',
      ),
    );

    await _reloadData();
    notifyListeners();
  }

  Future<List<WearLog>> getWearLogsForPerfume(int perfumeId) {
    return _repository.getWearLogsForPerfume(perfumeId);
  }

  Future<LayeringRecipe?> saveCurrentRecipe({
    required double userRating,
    required int longevityHours,
  }) async {
    final result = currentLayeringResult;
    if (result == null ||
        result.basePerfume.id == null ||
        result.topPerfume.id == null) {
      return null;
    }

    final recipe = LayeringRecipe(
      basePerfumeId: result.basePerfume.id!,
      topPerfumeId: result.topPerfume.id!,
      compatibilityScore: result.score,
      baseSprays: result.recommendedBaseSprays,
      topSprays: result.recommendedTopSprays,
      rationaleEn: result.rationaleEn,
      rationaleAr: result.rationaleAr,
      weatherTag: result.weatherTag,
      userRating: userRating,
      longevityHours: longevityHours,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    final saved = await _repository.insertRecipe(recipe);
    await _reloadData();
    notifyListeners();
    return saved;
  }

  Future<void> deleteRecipe(int id) async {
    await _repository.deleteRecipe(id);
    await _reloadData();
    notifyListeners();
  }

  Future<void> setLanguage({required bool arabic}) async {
    if (_isArabic == arabic) return;
    _isArabic = arabic;
    await _repository.setLocaleCode(arabic ? 'ar' : 'en');
    notifyListeners();
  }

  Future<void> setDarkMode(bool isDark) async {
    if (_isDarkMode == isDark) return;
    _isDarkMode = isDark;
    await _repository.setIsDarkMode(isDark);
    notifyListeners();
  }

  Future<String> exportWardrobeJson() => _repository.exportWardrobeJson();

  /// Restores perfumes and daily wear calendar logs from a parsed [BackupPayload].
  Future<({int perfumesRestored, int logsRestored})> restoreBackup(
    BackupPayload payload, {
    bool replaceExisting = false,
  }) async {
    if (replaceExisting) {
      final current = await _repository.getAllPerfumes();
      for (final p in current) {
        if (p.id != null) {
          await _repository.deletePerfume(p.id!);
        }
      }
    }

    final existingPerfumes = await _repository.getAllPerfumes();
    final existingKeys = existingPerfumes
        .map(
          (p) =>
              '${p.nameEn.trim().toLowerCase()}|${p.brandEn.trim().toLowerCase()}',
        )
        .toSet();

    int perfumesCount = 0;
    for (final p in payload.perfumes) {
      final key =
          '${p.nameEn.trim().toLowerCase()}|${p.brandEn.trim().toLowerCase()}';
      if (!replaceExisting && existingKeys.contains(key)) {
        continue;
      }
      await _repository.insertPerfume(p);
      existingKeys.add(key);
      perfumesCount++;
    }

    final existingLogs = await WearCalendarService.loadAll();
    if (replaceExisting) {
      for (final log in existingLogs) {
        await WearCalendarService.deleteEntry(log.id);
      }
    }
    final currentLogsAfter = await WearCalendarService.loadAll();
    final existingLogIds = currentLogsAfter.map((e) => e.id).toSet();

    int logsCount = 0;
    for (final log in payload.wearLogs) {
      if (!existingLogIds.contains(log.id)) {
        await WearCalendarService.addEntry(log);
        existingLogIds.add(log.id);
        logsCount++;
      }
    }

    await _reloadData();
    if (_perfumes.length >= 2 &&
        (_labFirstPerfumeId == null || _labSecondPerfumeId == null)) {
      final best = _engine.findBestAutoMatch(
        _perfumes,
        tempC: _tempC,
        humidityPct: _humidityPct,
      );
      if (best != null) {
        _labFirstPerfumeId = best.basePerfume.id;
        _labSecondPerfumeId = best.topPerfume.id;
      }
    }
    notifyListeners();
    return (perfumesRestored: perfumesCount, logsRestored: logsCount);
  }

  Future<void> resetToSeedData() async {
    await _repository.resetToSeedData();
    await _reloadData();
    if (_perfumes.length >= 2) {
      final best = _engine.findBestAutoMatch(
        _perfumes,
        tempC: _tempC,
        humidityPct: _humidityPct,
      );
      _labFirstPerfumeId = best?.basePerfume.id;
      _labSecondPerfumeId = best?.topPerfume.id;
    }
    notifyListeners();
  }
}

/// InheritedNotifier scope exposing [SillageController] cleanly down the widget tree.
class SillageScope extends InheritedNotifier<SillageController> {
  const SillageScope({
    super.key,
    required SillageController controller,
    required super.child,
  }) : super(notifier: controller);

  static SillageController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SillageScope>();
    assert(scope != null, 'SillageScope not found in widget tree');
    return scope!.notifier!;
  }
}
