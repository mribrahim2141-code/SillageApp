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

/// Root application shell hosting the 5-tab Liquid Glass architecture
/// (اليوم • اكتشف • عَطْرَا • اليوميات • أنت) and the Taste Onboarding Wizard.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final TasteEngineService _tasteEngine = TasteEngineService();
  TasteProfile _profile = const TasteProfile();
  List<DiaryEntry> _diaryEntries = const [];
  bool _tasteLoaded = false;
  bool _forceShowWizard = false;
  int _selectedIndex = 2; // يبدأ على تبويب المنتصف "عَطْرَا"
  bool _showLegacyWardrobe = false;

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

    // تحويل عطور الخزانة الحالية إلى عناصر للعرض الموسمي والرف
    final wardrobeItems = controller.wardrobe.map((p) {
      return WardrobeBottleItem(
        id: p.id,
        name: p.nameAr.isNotEmpty ? p.nameAr : p.nameEn,
        brand: p.brand,
        family: p.family.name,
        notes: [...p.topNotes, ...p.heartNotes, ...p.baseNotes],
        isDecant: p.bottleSizeMl <= 30,
        remainingMl: p.remainingMl,
        isWishlist: false,
      );
    }).toList();

    // تحويل الكتالوج المتاح لمركز الاستكشاف الموجه
    final discoverCatalog = controller.catalog.map((p) {
      return DiscoverCatalogItem(
        id: p.id,
        name: p.nameAr.isNotEmpty ? p.nameAr : p.nameEn,
        brand: p.brand,
        family: p.family.name,
        familyKey: p.family.name.toLowerCase(),
        notes: [...p.topNotes, ...p.heartNotes, ...p.baseNotes],
        sillageKey: 'moderate',
        occasionTag: 'work',
      );
    }).toList();

    return Scaffold(
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Stack(
          children: [
            // Subtle luxury ambient atmosphere backdrop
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

            // 5-Tab Content Stack
            SafeArea(
              bottom: false,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1.0),
                child: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    // 0: اليوم (ترشيح الطقس + اختصار مختبر الدمج)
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

                    // 1: اكتشف (التوافق % + المكونات + المناسبات + البحث السريع)
                    DiscoverHubScreen(
                      profile: _profile,
                      catalog: discoverCatalog,
                      onOpenCameraScanner: () => _openScanner(context),
                      onEditPreferences: () => setState(() => _forceShowWizard = true),
                      onSelectCatalogItem: (item) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EnhancedPerfumeDetailScreen(
                              name: item.name,
                              brand: item.brand,
                              family: item.family,
                              topNotes: item.notes.take(2).toList(),
                              baseNotes: item.notes.skip(2).toList(),
                              profile: _profile,
                              history: _diaryEntries,
                              onAddToShelf: () => Navigator.pop(context),
                              onToggleWishlist: () {},
                            ),
                          ),
                        );
                      },
                    ),

                    // 2: عَطْرَا (حسب الموسم • الرف • الأمنيات + التبديل للعرض الكلاسيكي)
                    Stack(
                      children: [
                        if (_showLegacyWardrobe)
                          const WardrobeScreen()
                        else
                          SeasonalWardrobeView(
                            items: wardrobeItems,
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
                            tooltip: 'تبديل طريقة عرض الخزانة',
                            onPressed: () => setState(() => _showLegacyWardrobe = !_showLegacyWardrobe),
                            child: Icon(_showLegacyWardrobe ? Icons.grid_view : Icons.list_alt),
                          ),
                        ),
                      ],
                    ),

                    // 3: اليوميات (توثيق التطيّب والمكان والشعور)
                    DiaryLogScreen(
                      entries: _diaryEntries,
                      onOpenToday: () => setState(() => _selectedIndex = 0),
                      onAddEntry: _addDiaryEntry,
                    ),

                    // 4: أنت (ذوقك حتى الآن + الإشعارات الهادئة + النسخ المشفر)
                    YouProfileScreen(
                      profile: _profile,
                      entries: _diaryEntries,
                      onUpdateProfile: _updateProfile,
                      onEditWizard: () => setState(() => _forceShowWizard = true),
                      onOpenVaultBackup: () => _openLegacySettings(context),
                      onResetAll: _resetTasteAndDiary,
                    ),
                  ],
                ),
              ),
            ),

            // 5-Tab Liquid Glass Bottom Navigation Bar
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
