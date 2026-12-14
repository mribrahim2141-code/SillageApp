import 'package:flutter/material.dart';

import '../../domain/entities/perfume.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/blend_share_sheet.dart';
import '../widgets/liquid_glass_card.dart';

class _OudOilOption {
  final String id;
  final String nameAr;
  final String nameEn;
  final String profileAr;
  final String profileEn;
  final int intensity; // 1 to 5
  final int colorHex;

  const _OudOilOption({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.profileAr,
    required this.profileEn,
    required this.intensity,
    required this.colorHex,
  });
}

class _BakhoorOption {
  final String id;
  final String nameAr;
  final String nameEn;
  final String noteAr;
  final String noteEn;
  final int smokeWeight; // 0 to 4

  const _BakhoorOption({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.noteAr,
    required this.noteEn,
    required this.smokeWeight,
  });
}

class _SprayOption {
  final String id;
  final int? perfumeId;
  final String nameAr;
  final String nameEn;
  final String brandAr;
  final String brandEn;
  final String familyKey;
  final int colorHex;

  const _SprayOption({
    required this.id,
    this.perfumeId,
    required this.nameAr,
    required this.nameEn,
    required this.brandAr,
    required this.brandEn,
    required this.familyKey,
    required this.colorHex,
  });
}

/// Specialized Gulf Perfuming Ritual Lab (مختبر التطيّب الخليجي)
/// Combines Dehn Al-Oud / Musk (Tola units), Bakhoor fumigation, and French/Niche sprays.
class GulfRitualScreen extends StatefulWidget {
  const GulfRitualScreen({super.key});

  @override
  State<GulfRitualScreen> createState() => _GulfRitualScreenState();
}

class _GulfRitualScreenState extends State<GulfRitualScreen> {
  static const List<_OudOilOption> _oils = [
    _OudOilOption(
      id: 'cambodian',
      nameAr: 'دهن عود كمبودي معتّق',
      nameEn: 'Aged Cambodian Oud',
      profileAr: 'سويتي دافئ • عميق',
      profileEn: 'Warm sweet • Deep',
      intensity: 4,
      colorHex: 0xFF6B3E17,
    ),
    _OudOilOption(
      id: 'indian',
      nameAr: 'دهن عود هندي آسام',
      nameEn: 'Indian Assam Oud',
      profileAr: 'بخوري حاد • ملكي',
      profileEn: 'Smoky bold • Royal',
      intensity: 5,
      colorHex: 0xFF4A2508,
    ),
    _OudOilOption(
      id: 'kalakassi',
      nameAr: 'دهن عود كلاكاسي',
      nameEn: 'Kalakassi Oud',
      profileAr: 'خشبي ناعم • متوازن',
      profileEn: 'Smooth woody • Balanced',
      intensity: 3,
      colorHex: 0xFF8C5828,
    ),
    _OudOilOption(
      id: 'white_musk',
      nameAr: 'مسك أبيض ملكي',
      nameEn: 'Royal White Musk',
      profileAr: 'نظيف مخملي • جسر مثالي',
      profileEn: 'Clean velvety • Universal bridge',
      intensity: 2,
      colorHex: 0xFFE6D59A,
    ),
    _OudOilOption(
      id: 'smoky_amber',
      nameAr: 'عنبر دخني ملكي',
      nameEn: 'Smoky Royal Amber',
      profileAr: 'راتنجي دافئ • مسائي',
      profileEn: 'Resinous warm • Evening',
      intensity: 4,
      colorHex: 0xFFB8864B,
    ),
    _OudOilOption(
      id: 'taif_rose',
      nameAr: 'ورد طائفي قطفة أولى',
      nameEn: 'First-Harvest Taif Rose',
      profileAr: 'زهري فخم • فوحان عالٍ',
      profileEn: 'Opulent floral • High projection',
      intensity: 3,
      colorHex: 0xFFB03A5B,
    ),
  ];

  static const List<_BakhoorOption> _bakhoors = [
    _BakhoorOption(
      id: 'none',
      nameAr: 'بدون بخور',
      nameEn: 'No Bakhoor',
      noteAr: 'دهن وعطر فقط',
      noteEn: 'Oil & spray only',
      smokeWeight: 0,
    ),
    _BakhoorOption(
      id: 'maroki',
      nameAr: 'عود مروكي فاخر',
      nameEn: 'Luxury Maroki Oud',
      noteAr: 'دخان هادئ وثابت للمناسبات',
      noteEn: 'Smooth persistent ceremonial smoke',
      smokeWeight: 3,
    ),
    _BakhoorOption(
      id: 'kalimantan',
      nameAr: 'عود كلمنتان',
      nameEn: 'Kalimantan Oud',
      noteAr: 'بخوري سويتي يندمج مع النيش',
      noteEn: 'Sweet woody smoke for niche blends',
      smokeWeight: 3,
    ),
    _BakhoorOption(
      id: 'dousari',
      nameAr: 'معمول دوسري ملكي',
      nameEn: 'Royal Dousari Maamoul',
      noteAr: 'غني بالزعفران والعنبر',
      noteEn: 'Rich saffron & amber accord',
      smokeWeight: 4,
    ),
    _BakhoorOption(
      id: 'hojari',
      nameAr: 'لبان حوجري عماني',
      nameEn: 'Omani Hojari Frankincense',
      noteAr: 'حمضي نقي ومنعش للنهار',
      noteEn: 'Crisp citrus-resinous daytime smoke',
      smokeWeight: 2,
    ),
  ];

  static const List<_SprayOption> _fallbackSprays = [
    _SprayOption(
      id: 'ombre_nomade',
      nameAr: 'أومبري نوماد',
      nameEn: 'Ombre Nomade',
      brandAr: 'لويس فويتون',
      brandEn: 'Louis Vuitton',
      familyKey: 'woodyOud',
      colorHex: 0xFF6B3E17,
    ),
    _SprayOption(
      id: 'br540',
      nameAr: 'باكارا روج 540',
      nameEn: 'Baccarat Rouge 540',
      brandAr: 'مايسون فرانسيس',
      brandEn: 'MFK',
      familyKey: 'amberSpicy',
      colorHex: 0xFFC84B31,
    ),
    _SprayOption(
      id: 'aventus',
      nameAr: 'أفينتوس',
      nameEn: 'Aventus',
      brandAr: 'كريد',
      brandEn: 'Creed',
      familyKey: 'freshCitrus',
      colorHex: 0xFF39A7B8,
    ),
    _SprayOption(
      id: 'sauvage_elixir',
      nameAr: 'سوفاج إليكسير',
      nameEn: 'Sauvage Elixir',
      brandAr: 'ديور',
      brandEn: 'Dior',
      familyKey: 'aromaticFougere',
      colorHex: 0xFF3C5388,
    ),
  ];

  String _selectedOilId = 'cambodian';
  String _selectedBakhoorId = 'maroki';
  String _tolaSize = 'quarter'; // full (12ml), half (6ml), quarter (3ml)
  int _swipesCount = 2; // 1 = light, 2 = balanced, 3 = royal
  String? _selectedSprayId;
  bool _isLoggingRitual = false;
  String? _ritualLoggedBanner;

  List<_SprayOption> _buildSprayOptions(SillageController controller) {
    final Map<String, _SprayOption> merged = {};
    for (final rec in controller.dailySingleRecommendations) {
      final Perfume p = rec.perfume;
      final key = 'wardrobe_${p.id ?? p.nameEn}';
      merged[key] = _SprayOption(
        id: key,
        perfumeId: p.id,
        nameAr: p.localizedName(true),
        nameEn: p.localizedName(false),
        brandAr: p.localizedBrand(true),
        brandEn: p.localizedBrand(false),
        familyKey: p.family.name,
        colorHex: p.liquidColorHex,
      );
    }
    for (final fb in _fallbackSprays) {
      merged.putIfAbsent(fb.id, () => fb);
    }
    return merged.values.toList(growable: false);
  }

  ({
    int harmonyScore,
    String longevityRangeAr,
    String longevityRangeEn,
    int recommendedSprays,
    String tipAr,
    String tipEn,
  }) _calculateProtocol(
    _OudOilOption oil,
    _BakhoorOption bakhoor,
    _SprayOption spray,
  ) {
    int score = 84;
    final fam = spray.familyKey.toLowerCase();
    final isRichWarm = fam.contains('wood') ||
        fam.contains('oud') ||
        fam.contains('amber') ||
        fam.contains('oriental') ||
        fam.contains('spicy') ||
        fam.contains('leather') ||
        fam.contains('smok');
    final isFreshCitrus = fam.contains('citrus') ||
        fam.contains('fresh') ||
        fam.contains('aquatic') ||
        fam.contains('green');

    if (oil.id == 'white_musk' || oil.id == 'taif_rose') {
      score += 8;
    } else if (isRichWarm) {
      score += 7;
    } else if (isFreshCitrus && oil.intensity >= 5) {
      score -= 8;
    }

    if (bakhoor.id == 'hojari' && isFreshCitrus) {
      score += 6;
    } else if (bakhoor.smokeWeight >= 3 && isRichWarm) {
      score += 5;
    }

    if (_swipesCount == 3 && oil.intensity >= 5 && bakhoor.smokeWeight >= 3) {
      score -= 5;
    }

    score = score.clamp(68, 99);

    final totalWeight = oil.intensity + bakhoor.smokeWeight + _swipesCount;
    final minHours = (8 + totalWeight).clamp(10, 18);
    final maxHours = minHours + 4;

    final int sprays = totalWeight >= 9
        ? 2
        : totalWeight >= 6
            ? 3
            : 4;

    final String tipAr;
    final String tipEn;
    if (oil.id == 'indian' && isFreshCitrus) {
      tipAr =
          'العود الهندي حاد بطبعه؛ اكتفِ بمسحة خفيفة خلف الأذن واتركها تبرد 3 دقائق قبل رش العطر الحمضي.';
      tipEn =
          'Indian Oud is bold; apply a light swipe behind the ears and let it settle 3 mins before citrus spray.';
    } else if (bakhoor.id == 'none') {
      tipAr =
          'توليفة نظيفة وعملية؛ وزّع الدهن على المعصمين ثم رش العطر على الأكتاف لخلق هالة متوازنة.';
      tipEn =
          'Clean daily ritual; apply oil to wrists then mist spray over shoulders for a balanced sillage halo.';
    } else {
      tipAr =
          'بخّر الثوب أو الغترة وهي رطبة قليلاً ليمسك الدخان، ثم اختم برش العطر على الأطراف لتعزيز الفوحان.';
      tipEn =
          'Fumigate garments while slightly damp to lock in the smoke, then finish with sprays on outer edges.';
    }

    return (
      harmonyScore: score,
      longevityRangeAr: '$minHours - $maxHours ساعة',
      longevityRangeEn: '$minHours - $maxHours hrs',
      recommendedSprays: sprays,
      tipAr: tipAr,
      tipEn: tipEn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final isAr = controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);

    final sprayOptions = _buildSprayOptions(controller);
    final activeSpray = sprayOptions.firstWhere(
      (s) => s.id == _selectedSprayId,
      orElse: () => sprayOptions.first,
    );
    final activeOil = _oils.firstWhere((o) => o.id == _selectedOilId);
    final activeBakhoor =
        _bakhoors.firstWhere((b) => b.id == _selectedBakhoorId);

    final protocol =
        _calculateProtocol(activeOil, activeBakhoor, activeSpray);

    final double tolaMl = _tolaSize == 'full'
        ? 12.0
        : _tolaSize == 'half'
            ? 6.0
            : 3.0;
    final int estimatedUses = ((tolaMl * 18) / _swipesCount).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAr ? 'مختبر التطيّب الخليجي' : 'Gulf Perfuming Ritual Lab',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          if (_ritualLoggedBanner != null) ...[
            LiquidGlassCard(
              isHighlighted: true,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: palette.accentText,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _ritualLoggedBanner!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.primaryText,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Protocol Summary Card
          LiquidGlassCard(
            ambientColor: Color(activeOil.colorHex),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: palette.primaryAccent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: palette.primaryAccent.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        isAr ? 'بروتوكول التطيّب الملكي' : 'Royal Ritual Score',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: palette.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${protocol.harmonyScore}%',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: palette.accentText,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  isAr
                      ? '${activeOil.nameAr} + ${activeBakhoor.nameAr} + ${activeSpray.nameAr}'
                      : '${activeOil.nameEn} + ${activeBakhoor.nameEn} + ${activeSpray.nameEn}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _MetricPill(
                        icon: Icons.schedule_rounded,
                        label: isAr ? 'الثبات المتوقع' : 'Longevity',
                        value: isAr
                            ? protocol.longevityRangeAr
                            : protocol.longevityRangeEn,
                        accentColor: palette.accentText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricPill(
                        icon: Icons.air_rounded,
                        label: isAr ? 'رشات الختام' : 'Finishing Sprays',
                        value: isAr
                            ? '${protocol.recommendedSprays} رشات'
                            : '${protocol.recommendedSprays} sprays',
                        accentColor: palette.accentText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  isAr ? protocol.tipAr : protocol.tipEn,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.primaryText,
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _isLoggingRitual
                      ? null
                      : () async {
                          setState(() => _isLoggingRitual = true);
                          await controller.quickLogGulfRitualWear(
                            sprayPerfumeId: activeSpray.perfumeId,
                            sprays: protocol.recommendedSprays,
                            oilNameAr: activeOil.nameAr,
                            oilNameEn: activeOil.nameEn,
                            bakhoorNameAr: activeBakhoor.nameAr,
                            bakhoorNameEn: activeBakhoor.nameEn,
                            sprayNameAr: activeSpray.nameAr,
                            sprayNameEn: activeSpray.nameEn,
                            sprayBrandAr: activeSpray.brandAr,
                            sprayBrandEn: activeSpray.brandEn,
                            colorHex: activeOil.colorHex,
                          );
                          if (mounted) {
                            setState(() {
                              _isLoggingRitual = false;
                              _ritualLoggedBanner = isAr
                                  ? 'تم تسجيل التطيّب الخليجي في تقويم اليوم بنجاح.'
                                  : 'Gulf perfuming ritual logged to today\'s calendar.';
                            });
                          }
                        },
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    isAr ? 'سجّل هذا التطيّب اليوم' : 'Log This Ritual Today',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    BlendShareSheet.show(
                      context,
                      isArabic: isAr,
                      badgeText: isAr ? 'تطيّب خليجي' : 'Gulf Ritual',
                      blendTitle: isAr
                          ? '${activeOil.nameAr} × ${activeSpray.nameAr}'
                          : '${activeOil.nameEn} × ${activeSpray.nameEn}',
                      subtitle: isAr
                          ? 'الثبات المتوقع: ${protocol.longevityRangeAr}'
                          : 'Longevity: ${protocol.longevityRangeEn}',
                      compatibilityScore: protocol.harmonyScore,
                      protocolSummary: isAr ? protocol.tipAr : protocol.tipEn,
                      accentTint: Color(activeOil.colorHex),
                      layers: isAr
                          ? [
                              'الأساس الزيتي: ${activeOil.nameAr} ($_swipesCount مسحات)',
                              'التبخير: ${activeBakhoor.nameAr}',
                              'الختام: ${activeSpray.nameAr} (${protocol.recommendedSprays} رشات)',
                            ]
                          : [
                              'Oil Base: ${activeOil.nameEn} ($_swipesCount swipes)',
                              'Fumigation: ${activeBakhoor.nameEn}',
                              'Finishing Spray: ${activeSpray.nameEn} (${protocol.recommendedSprays} sprays)',
                            ],
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.accentText,
                    side: BorderSide(
                      color: palette.primaryAccent.withValues(alpha: 0.65),
                    ),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(
                    isAr ? 'مشاركة بطاقة التطيّب' : 'Share Ritual Card',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Layer 1: Dehn Al-Oud / Musk & Tola Calculator
          Text(
            isAr
                ? '1. الأساس الزيتي (دهن العود والمسك)'
                : '1. Oil Base (Dehn Al-Oud & Musk)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _oils.map((oil) {
              final selected = oil.id == _selectedOilId;
              return ChoiceChip(
                label: Text(isAr ? oil.nameAr : oil.nameEn),
                selected: selected,
                onSelected: (_) => setState(() => _selectedOilId = oil.id),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: 12),
          LiquidGlassCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr
                      ? 'حاسبة التولة وجرعة المسح'
                      : 'Tola Volume & Swipe Calculator',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: palette.accentText,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(isAr ? 'ربع تولة (3 مل)' : '1/4 Tola (3ml)'),
                      selected: _tolaSize == 'quarter',
                      onSelected: (_) => setState(() => _tolaSize = 'quarter'),
                    ),
                    ChoiceChip(
                      label: Text(isAr ? 'نصف تولة (6 مل)' : '1/2 Tola (6ml)'),
                      selected: _tolaSize == 'half',
                      onSelected: (_) => setState(() => _tolaSize = 'half'),
                    ),
                    ChoiceChip(
                      label: Text(isAr ? 'تولة كاملة (12 مل)' : '1 Tola (12ml)'),
                      selected: _tolaSize == 'full',
                      onSelected: (_) => setState(() => _tolaSize = 'full'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(isAr ? 'مسحة خفيفة (1)' : 'Light (1 swipe)'),
                      selected: _swipesCount == 1,
                      onSelected: (_) => setState(() => _swipesCount = 1),
                    ),
                    ChoiceChip(
                      label: Text(isAr ? 'متوازنة (2)' : 'Balanced (2)'),
                      selected: _swipesCount == 2,
                      onSelected: (_) => setState(() => _swipesCount = 2),
                    ),
                    ChoiceChip(
                      label: Text(isAr ? 'ملكية (3)' : 'Royal (3)'),
                      selected: _swipesCount == 3,
                      onSelected: (_) => setState(() => _swipesCount = 3),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isAr
                      ? 'تكفي العبوة لحوالي $estimatedUses مرة تطيّب بهذه الجرعة'
                      : 'Estimated ~$estimatedUses applications at this dosage',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Layer 2: Bakhoor
          Text(
            isAr
                ? '2. التبخير (العود والمعمول)'
                : '2. Fumigation (Bakhoor & Agarwood)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _bakhoors.map((b) {
              return ChoiceChip(
                label: Text(isAr ? b.nameAr : b.nameEn),
                selected: b.id == _selectedBakhoorId,
                onSelected: (_) => setState(() => _selectedBakhoorId = b.id),
              );
            }).toList(growable: false),
          ),

          const SizedBox(height: 20),

          // Layer 3: French / Niche Spray
          Text(
            isAr
                ? '3. الختام بالرش (فرنسي / نيش)'
                : '3. Finishing Spray (French / Niche)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sprayOptions.map((s) {
              return ChoiceChip(
                label: Text(isAr ? s.nameAr : s.nameEn),
                selected: s.id == activeSpray.id,
                onSelected: (_) => setState(() => _selectedSprayId = s.id),
              );
            }).toList(growable: false),
          ),

          const SizedBox(height: 22),

          // Step-by-Step Timing Protocol Card
          LiquidGlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr
                      ? 'الترتيب الزمني للتطيّب (4 خطوات)'
                      : '4-Step Ritual Sequence',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: palette.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                _StepRow(
                  step: '1',
                  text: isAr
                      ? 'ضع ${activeOil.nameAr} على المعصمين وخلف الأذن بالتربيت دون فرك.'
                      : 'Dab ${activeOil.nameEn} on wrists and behind ears without rubbing.',
                ),
                _StepRow(
                  step: '2',
                  text: isAr
                      ? 'انتظر دقيقتين ليتفاعل الدهن مع حرارة الجسم وتهدأ حدّته.'
                      : 'Wait 2 minutes for the oil to warm up on your skin.',
                ),
                _StepRow(
                  step: '3',
                  text: activeBakhoor.id == 'none'
                      ? (isAr
                          ? 'تجاوز مرحلة التبخير وانتقل مباشرة للرش.'
                          : 'Skip fumigation and proceed directly to spraying.')
                      : (isAr
                          ? 'بخّر الملابس بـ ${activeBakhoor.nameAr} لمدة 30 ثانية قبل ارتدائها مباشرة.'
                          : 'Fumigate garments with ${activeBakhoor.nameEn} for 30 seconds.'),
                ),
                _StepRow(
                  step: '4',
                  text: isAr
                      ? 'اختم بـ ${protocol.recommendedSprays} رشات من ${activeSpray.nameAr} على الأكتاف وطرف الغترة/الشماغ.'
                      : 'Finish with ${protocol.recommendedSprays} sprays of ${activeSpray.nameEn} on shoulders.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _MetricPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String step;
  final String text;

  const _StepRow({required this.step, required this.text});

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.primaryAccent.withValues(alpha: 0.2),
            ),
            child: Center(
              child: Text(
                step,
                style: TextStyle(
                  color: palette.accentText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.primaryText,
                    height: 1.45,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
