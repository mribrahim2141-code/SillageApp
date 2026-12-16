import 'package:flutter/material.dart';

import '../../data/models/taste_profile.dart';
import '../../data/services/taste_engine_service.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/atra_five_nav_bar.dart';
import 'barcode_scanner_screen.dart';
import 'daily_scent_screen.dart';
import 'diary_and_you_screens.dart';
import 'discover_hub_screen.dart';
import 'enhanced_perfume_detail_screen.dart';
import 'layer_lab_screen.dart';
import 'seasonal_wardrobe_view.dart';
import 'settings_screen.dart';
import 'taste_onboarding_wizard.dart';
import 'wardrobe_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final TasteEngineService _tasteEngine = TasteEngineService();
  TasteProfile _profile = const TasteProfile();
  List _diaryEntries = const [];
  bool _tasteLoaded = false;
  bool _forceShowWizard = false;
  int _selectedIndex = 2;
  bool _showLegacyWardrobe = false;

  static const List<DiscoverCatalogItem> _defaultDiscoverCatalog = [
    DiscoverCatalogItem(
      id: 'reef_33',
      name: 'ريف 33 | Reef 33',
      brand: 'ريف للعطور • Reef Perfumes',
      family: 'عود وزعفران',
      familyKey: 'oud',
      notes: ['Saffron', 'Oud', 'Rosemary', 'Amber'],
      sillageKey: 'strong',
      occasionTag: 'evening',
    ),
    DiscoverCatalogItem(
      id: 'kalemat',
      name: 'كلمات | Kalemat',
      brand: 'العربية للعود • Arabian Oud',
      family: 'عنبر وعود',
      familyKey: 'vanilla',
      notes: ['Anise', 'Bilberry', 'Cashmere Wood', 'Amber', 'Honey'],
      sillageKey: 'strong',
      occasionTag: 'wedding',
    ),
    DiscoverCatalogItem(
      id: 'blue_oud',
      name: 'العود الأزرق | Blue Oud',
      brand: 'إبراهيم القرشي • Ibrahim Al Qurashi',
      family: 'خشبي وعود',
      familyKey: 'woody',
      notes: ['Oud', 'Bergamot', 'Musk', 'Sandalwood'],
      sillageKey: 'strong',
      occasionTag: 'wedding',
    ),
    DiscoverCatalogItem(
      id: 'sauvage_edp',
      name: 'سوفاج أو دي بارفان | Sauvage EDP',
      brand: 'ديور • Dior',
      family: 'حمضيات وأخشاب',
      familyKey: 'citrus',
      notes: ['Bergamot', 'Pepper', 'Lavender', 'Ambroxan', 'Vanilla'],
      sillageKey: 'moderate',
      occasionTag: 'work',
    ),
    DiscoverCatalogItem(
      id: 'naxos',
      name: 'ناكسوس | XJ 1861 Naxos',
      brand: 'زيرجوف • Xerjoff',
      family: 'توابل وفانيليا',
      familyKey: 'spicy',
      notes: ['Bergamot', 'Lavender', 'Honey', 'Cinnamon', 'Tobacco', 'Vanilla'],
      sillageKey: 'strong',
      occasionTag: 'evening',
    ),
    DiscoverCatalogItem(
      id: 'layton',
      name: 'لايتون | Layton',
      brand: 'بارفان دو مارلي • Parfums de Marly',
      family: 'توابل وأخشاب',
      familyKey: 'spicy',
      notes: ['Apple', 'Bergamot', 'Cardamom', 'Vanilla', 'Sandalwood'],
      sillageKey: 'strong',
      occasionTag: 'evening',
    ),
    DiscoverCatalogItem(
      id: 'acqua_di_gio',
      name: 'أكوا دي جيو | Acqua di Giò',
      brand: 'جورجيو أرماني • Giorgio Armani',
      family: 'حمضيات ونسيم البحر',
      familyKey: 'citrus',
      notes: ['Bergamot', 'Marine', 'Jasmine', 'Cedar', 'Musk'],
      sillageKey: 'light',
      occasionTag: 'vacation',
    ),
    DiscoverCatalogItem(
      id: 'safari_extreme',
      name: 'سفاري إكستريم | Safari Extreme',
      brand: 'عبدالصمد القرشي • ASQ',
      family: 'عود وفانيليا',
      familyKey: 'oud',
      notes: ['Oud', 'Vanilla', 'Bergamot', 'Nutmeg', 'Sandalwood'],
      sillageKey: 'strong',
      occasionTag: 'wedding',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initTasteAndDiary();
  }

  Future<void> _initTasteAndDiary() async {
    final loadedProfile = await _tasteEngine.loadProfile();
    final loadedEntries = await _tasteEngine.loadDiaryEntries();
    if (!mounted) return;
    setState(() {
      _profile = loadedProfile;
      _diaryEntries = loadedEntries;
      _tasteLoaded = true;
    });
  }

  Future<void> _updateProfile(TasteProfile updated) async {
    await _tasteEngine.saveProfile(updated);
    if (!mounted) return;
    setState(() => _profile = updated);
  }

  Future<void> _addDiaryEntry(DiaryEntry entry) async {
    await _tasteEngine.addDiaryEntry(entry);
    final refreshed = await _tasteEngine.loadDiaryEntries();
    if (!mounted) return;
    setState(() => _diaryEntries = refreshed);
  }

  Future<void> _resetTasteAndDiary() async {
    await _tasteEngine.resetTasteAndDiary();
    if (!mounted) return;
    setState(() {
      _profile = const TasteProfile();
      _diaryEntries = const [];
      _forceShowWizard = true;
    });
  }

  void _openScanner(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
  }

  void _openLayerLab(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LayerLabScreen()),
    );
  }

  void _openLegacySettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  List _buildSimilarListFor(DiscoverCatalogItem item) {
    final catalogMaps = _defaultDiscoverCatalog
        .map((c) => {
              'id': c.id,
              'name': c.name,
              'brand': c.brand,
              'family': c.family,
              'familyKey': c.familyKey,
              'notes': c.notes,
              'sillageKey': c.sillageKey,
            })
        .toList();

    return _tasteEngine.findSimilarPerfumes(
      currentId: item.id,
      currentFamilyKey: item.familyKey,
      currentNotes: item.notes,
      currentSillage: item.sillageKey,
      catalogMaps: catalogMaps,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final palette = SillageTheme.paletteOf(context);

    if (controller.isLoading || !_tasteLoaded) {
      return Scaffold(
        body: Center(
          child: Semantics(
            label: controller.strings.appTitle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.strings.appTitle,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(color: palette.accentText),
                ),
                const SizedBox(height: 18),
                CircularProgressIndicator(color: palette.primaryAccent),
              ],
            ),
          ),
        ),
      );
    }

    if (!_profile.onboardingCompleted || _forceShowWizard) {
      return TasteOnboardingWizard(
        initialProfile: _profile,
        onCompleted: () async {
          final refreshed = await _tasteEngine.loadProfile();
          if (!mounted) return;
          setState(() {
            _profile = refreshed;
            _forceShowWizard = false;
          });
        },
      );
    }

    return Scaffold(
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.7, -0.9),
                      radius: 1.2,
                      colors: [
                        palette.primaryAccent.withValues(
                          alpha: palette.isDark ? 0.12 : 0.08,
                        ),
                        palette.background,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1.0),
                child: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    Stack(
                      children: [
                        const DailyScentScreen(),
                        Positioned(
                          top: 10,
                          left: 16,
                          child: ActionChip(
                            avatar: Icon(Icons.science_outlined, size: 16, color: palette.primaryAccent),
                            label: const Text('مختبر الدمج والعود'),
                            onPressed: () => _openLayerLab(context),
                          ),
                        ),
                      ],
                    ),
                    DiscoverHubScreen(
                      profile: _profile,
                      catalog: _defaultDiscoverCatalog,
                      onOpenCameraScanner: () => _openScanner(context),
                      onEditPreferences: () => setState(() => _forceShowWizard = true),
                      onSelectCatalogItem: (item) {
                        final similars = _buildSimilarListFor(item);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EnhancedPerfumeDetailScreen(
                              name: item.name,
                              brand: item.brand,
                              family: item.family,
                              sillageKey: item.sillageKey,
                              topNotes: item.notes.take(2).toList(),
                              baseNotes: item.notes.skip(2).toList(),
                              similarBottles: similars,
                              profile: _profile,
                              history: _diaryEntries,
                              onAddToShelf: () => Navigator.pop(context),
                              onToggleWishlist: () {},
                            ),
                          ),
                        );
                      },
                    ),
                    Stack(
                      children: [
                        if (_showLegacyWardrobe)
                          const WardrobeScreen()
                        else
                          SeasonalWardrobeView(
                            items: const [],
                            onScanBottle: () => _openScanner(context),
                            onSearchByName: () => setState(() => _selectedIndex = 1),
                            onOpenDiscover: () => setState(() => _selectedIndex = 1),
                            onSelectBottle: (bottle) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => EnhancedPerfumeDetailScreen(
                                    name: bottle.name,
                                    brand: bottle.brand,
                                    family: bottle.family,
                                    topNotes: bottle.notes.take(2).toList(),
                                    baseNotes: bottle.notes.skip(2).toList(),
                                    profile: _profile,
                                    history: _diaryEntries,
                                    onAddToShelf: () => Navigator.pop(context),
                                    onToggleWishlist: () {},
                                  ),
                                ),
                              );
                            },
                          ),
                        Positioned(
                          bottom: 84,
                          left: 16,
                          child: FloatingActionButton.small(
                            heroTag: 'toggle_wardrobe_view',
                            tooltip: 'تبديل عرض الخزانة',
                            onPressed: () => setState(() => _showLegacyWardrobe = !_showLegacyWardrobe),
                            child: Icon(_showLegacyWardrobe ? Icons.grid_view : Icons.list_alt),
                          ),
                        ),
                      ],
                    ),
                    DiaryLogScreen(
                      entries: List<DiaryEntry>.from(_diaryEntries),
                      onOpenToday: () => setState(() => _selectedIndex = 0),
                      onAddEntry: _addDiaryEntry,
                    ),
                    YouProfileScreen(
                      profile: _profile,
                      entries: List<DiaryEntry>.from(_diaryEntries),
                      onUpdateProfile: _updateProfile,
                      onEditWizard: () => setState(() => _forceShowWizard = true),
                      onOpenVaultBackup: () => _openLegacySettings(context),
                      onResetAll: _resetTasteAndDiary,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(3.0),
                child: AtraFiveNavBar(
                  currentIndex: _selectedIndex,
                  onTap: (index) => setState(() => _selectedIndex = index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
