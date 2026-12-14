import 'package:flutter/material.dart';

import '../../domain/entities/perfume.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/perfume_bottle_painter.dart';
import 'perfume_detail_screen.dart';

class _MoodOption {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final List<String> keywords;

  const _MoodOption({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    required this.keywords,
  });
}

class _OutfitOption {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final List<String> keywords;
  final String placementAr;
  final String placementEn;

  const _OutfitOption({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    required this.keywords,
    required this.placementAr,
    required this.placementEn,
  });
}

class _FitScoredPerfume {
  final Perfume perfume;
  final int fitScore;
  final String reasonAr;
  final String reasonEn;

  const _FitScoredPerfume({
    required this.perfume,
    required this.fitScore,
    required this.reasonAr,
    required this.reasonEn,
  });
}

/// Screen for Mood & Fit Check (مستشار الإطلالة والمزاج)
/// Matches user's wardrobe perfumes & layering pairs to outfit style, mood, and live climate.
class MoodFitScreen extends StatefulWidget {
  const MoodFitScreen({super.key});

  @override
  State<MoodFitScreen> createState() => _MoodFitScreenState();
}

class _MoodFitScreenState extends State<MoodFitScreen> {
  static const List<_MoodOption> _moods = [
    _MoodOption(
      id: 'confident',
      labelAr: 'واثق وقيادي',
      labelEn: 'Confident & Bold',
      icon: Icons.bolt_rounded,
      keywords: [
        'wood',
        'oud',
        'leather',
        'cedar',
        'vetiver',
        'bergamot',
        'pepper',
        'tobacco',
        'aromatic',
      ],
    ),
    _MoodOption(
      id: 'royal',
      labelAr: 'ملكي وفخم',
      labelEn: 'Royal & Opulent',
      icon: Icons.workspace_premium_rounded,
      keywords: [
        'oud',
        'amber',
        'saffron',
        'rose',
        'incense',
        'oriental',
        'spicy',
        'sandalwood',
        'resin',
      ],
    ),
    _MoodOption(
      id: 'calm',
      labelAr: 'هادئ ومتزن',
      labelEn: 'Calm & Serene',
      icon: Icons.spa_outlined,
      keywords: [
        'musk',
        'iris',
        'lavender',
        'sandalwood',
        'vanilla',
        'tea',
        'tonka',
        'powdery',
      ],
    ),
    _MoodOption(
      id: 'fresh',
      labelAr: 'منعش وحيوي',
      labelEn: 'Fresh & Crisp',
      icon: Icons.air_rounded,
      keywords: [
        'citrus',
        'fresh',
        'bergamot',
        'lemon',
        'neroli',
        'aquatic',
        'green',
        'mint',
        'mandarin',
      ],
    ),
    _MoodOption(
      id: 'mysterious',
      labelAr: 'غامض وجذاب',
      labelEn: 'Mysterious & Deep',
      icon: Icons.nights_stay_outlined,
      keywords: [
        'smok',
        'leather',
        'patchouli',
        'incense',
        'oud',
        'dark',
        'cardamom',
        'amber',
        'vanilla',
      ],
    ),
  ];

  static const List<_OutfitOption> _outfits = [
    _OutfitOption(
      id: 'thobe_formal',
      labelAr: 'ثوب رسمي / بشت',
      labelEn: 'Formal Thobe / Bisht',
      icon: Icons.diamond_outlined,
      keywords: [
        'oud',
        'rose',
        'saffron',
        'amber',
        'sandalwood',
        'incense',
        'musk',
        'oriental',
      ],
      placementAr: 'رشّتان على الأكتاف ورشّة خفيفة على طرف الغترة أو الشماغ لثبات ملكي.',
      placementEn: 'Apply 2 sprays on shoulders and 1 light mist on the edge of your ghutra.',
    ),
    _OutfitOption(
      id: 'smart_casual',
      labelAr: 'كاجوال أنيق / يومي',
      labelEn: 'Smart Casual / Daily',
      icon: Icons.style_outlined,
      keywords: [
        'bergamot',
        'citrus',
        'musk',
        'cedar',
        'lavender',
        'tonka',
        'aromatic',
        'fresh',
      ],
      placementAr: '3 رشات متوازنة على الرقبة والمعصمين لهالة قريبة وجذابة طوال اليوم.',
      placementEn: 'Apply 3 balanced sprays on neck and wrists for a clean daytime aura.',
    ),
    _OutfitOption(
      id: 'business_suit',
      labelAr: 'بدلة عمل رسمية',
      labelEn: 'Business Suit',
      icon: Icons.business_center_outlined,
      keywords: [
        'iris',
        'vetiver',
        'cedar',
        'bergamot',
        'leather',
        'aromatic',
        'sandalwood',
      ],
      placementAr: 'رشتان خلف الأذن ورشة واحدة على ياقة السترة الداخلية لحضور احترافي.',
      placementEn: 'Apply 2 sprays behind ears and 1 inside the blazer lapel for crisp poise.',
    ),
    _OutfitOption(
      id: 'evening_gala',
      labelAr: 'سهرة / مناسبة خاصة',
      labelEn: 'Evening / Gala',
      icon: Icons.celebration_outlined,
      keywords: [
        'amber',
        'vanilla',
        'tobacco',
        'oud',
        'saffron',
        'rose',
        'spicy',
        'leather',
      ],
      placementAr: '4 رشات موزعة على الصدر والأكتاف وخلف الرقبة لفوحان مسائي لافت.',
      placementEn: 'Apply 4 sprays across chest, shoulders, and nape for high evening projection.',
    ),
    _OutfitOption(
      id: 'relaxed_sport',
      labelAr: 'إطلالة نهارية مريحة',
      labelEn: 'Relaxed / Sporty',
      icon: Icons.wb_sunny_outlined,
      keywords: [
        'citrus',
        'fresh',
        'aquatic',
        'lemon',
        'mint',
        'green',
        'neroli',
        'musk',
      ],
      placementAr: 'رشتان على نقاط النبض ومقدمة القميص لانتعاش متجدد مع الحركة.',
      placementEn: 'Apply 2 sprays on pulse points and shirt collar for crisp movement freshness.',
    ),
  ];

  String _selectedMoodId = 'confident';
  String _selectedOutfitId = 'thobe_formal';

  List<_FitScoredPerfume> _rankWardrobe(
    SillageController controller,
    _MoodOption mood,
    _OutfitOption outfit,
  ) {
    final baseRecs = controller.dailySingleRecommendations;
    final List<_FitScoredPerfume> scored = [];

    for (final rec in baseRecs) {
      final p = rec.perfume;
      final searchable = [
        p.family.name,
        ...p.topNotes,
        ...p.heartNotes,
        ...p.baseNotes,
      ].join(' ').toLowerCase();

      int moodHits = 0;
      for (final kw in mood.keywords) {
        if (searchable.contains(kw)) moodHits++;
      }

      int outfitHits = 0;
      for (final kw in outfit.keywords) {
        if (searchable.contains(kw)) outfitHits++;
      }

      // Blend climate score (40%) + Mood/Outfit alignment (60%)
      final int moodBonus = (moodHits * 5).clamp(0, 18);
      final int outfitBonus = (outfitHits * 5).clamp(0, 18);
      final int concentrationBonus =
          (outfit.id == 'evening_gala' || outfit.id == 'thobe_formal') &&
                  p.concentration.isOil
              ? 4
              : 0;

      final int rawScore =
          (rec.matchScore * 0.62).round() + moodBonus + outfitBonus + concentrationBonus;
      final int finalScore = rawScore.clamp(65, 99);

      final topHighlight = p.topNotes.isNotEmpty ? p.topNotes.first : '';
      final baseHighlight = p.baseNotes.isNotEmpty ? p.baseNotes.first : '';

      final reasonAr =
          'يتناغم مع إطلالة (${outfit.labelAr}) ويعكس طابع (${mood.labelAr}) بفضل توازن $topHighlight مع قاعدة $baseHighlight في درجة حرارة ${controller.tempC}°C.';
      final reasonEn =
          'Tailored for ${outfit.labelEn} with a ${mood.labelEn} aura, balancing $topHighlight over $baseHighlight at ${controller.tempC}°C.';

      scored.add(
        _FitScoredPerfume(
          perfume: p,
          fitScore: finalScore,
          reasonAr: reasonAr,
          reasonEn: reasonEn,
        ),
      );
    }

    scored.sort((a, b) => b.fitScore.compareTo(a.fitScore));
    return scored;
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final isAr = controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);

    final activeMood = _moods.firstWhere((m) => m.id == _selectedMoodId);
    final activeOutfit = _outfits.firstWhere((o) => o.id == _selectedOutfitId);

    final rankedPerfumes = _rankWardrobe(controller, activeMood, activeOutfit);
    final topHero = rankedPerfumes.isNotEmpty ? rankedPerfumes.first : null;
    final runnersUp = rankedPerfumes.skip(1).take(2).toList(growable: false);
    final layerCombos = controller.dailyLayeringRecommendations;
    final topCombo = layerCombos.isNotEmpty ? layerCombos.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAr ? 'مستشار الإطلالة والمزاج' : 'Mood & Fit Check',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
        children: [
          // Step 1 & 2 Selection Card
          LiquidGlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isAr
                      ? '1. ما هو المزاج والهالة المطلوبة اليوم؟'
                      : '1. Select Your Mood & Aura',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: palette.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _moods.map((m) {
                    final selected = m.id == _selectedMoodId;
                    return ChoiceChip(
                      avatar: Icon(
                        m.icon,
                        size: 16,
                        color: selected
                            ? const Color(0xFF0A0A0D)
                            : palette.accentText,
                      ),
                      label: Text(isAr ? m.labelAr : m.labelEn),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedMoodId = m.id),
                    );
                  }).toList(growable: false),
                ),
                const SizedBox(height: 18),
                Text(
                  isAr
                      ? '2. اختر إطلالتك ونوع اللبس'
                      : '2. Select Your Outfit / Fit',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: palette.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _outfits.map((o) {
                    final selected = o.id == _selectedOutfitId;
                    return ChoiceChip(
                      avatar: Icon(
                        o.icon,
                        size: 16,
                        color: selected
                            ? const Color(0xFF0A0A0D)
                            : palette.accentText,
                      ),
                      label: Text(isAr ? o.labelAr : o.labelEn),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedOutfitId = o.id),
                    );
                  }).toList(growable: false),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // #1 Signature Fit Match Hero Card
          if (topHero != null) ...[
            Text(
              isAr
                  ? 'الاختيار الذهبي لإطلالتك'
                  : 'Signature Match for Your Fit',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            LiquidGlassCard(
              ambientColor: Color(topHero.perfume.liquidColorHex),
              padding: const EdgeInsets.all(18),
              onTap: () {
                if (topHero.perfume.id != null) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PerfumeDetailScreen(perfumeId: topHero.perfume.id!),
                    ),
                  );
                }
              },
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
                          color: palette.primaryAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: palette.primaryAccent.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          isAr
                              ? '${activeOutfit.labelAr} • ${activeMood.labelAr}'
                              : '${activeOutfit.labelEn} • ${activeMood.labelEn}',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: palette.accentText,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${topHero.fitScore}%',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: palette.accentText,
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      PerfumeBottleWidget(
                        fillRatio: topHero.perfume.remainingRatio,
                        liquidColor: Color(topHero.perfume.liquidColorHex),
                        concentration: topHero.perfume.concentration,
                        width: 52,
                        height: 76,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              topHero.perfume.localizedName(isAr),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${topHero.perfume.localizedBrand(isAr)} • ${topHero.perfume.concentration.localizedShort(isAr)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isAr ? topHero.reasonAr : topHero.reasonEn,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: palette.primaryText,
                                    height: 1.45,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.primaryAccent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.tips_and_updates_outlined,
                          size: 18,
                          color: palette.accentText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isAr
                                ? activeOutfit.placementAr
                                : activeOutfit.placementEn,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: palette.primaryText,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Runner-Up Alternatives
          if (runnersUp.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              isAr ? 'بدائل متناغمة من خزانتك' : 'Harmonious Wardrobe Alternatives',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            ...runnersUp.map((item) {
              final p = item.perfume;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LiquidGlassCard(
                  ambientColor: Color(p.liquidColorHex),
                  padding: const EdgeInsets.all(14),
                  onTap: () {
                    if (p.id != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PerfumeDetailScreen(perfumeId: p.id!),
                        ),
                      );
                    }
                  },
                  child: Row(
                    children: [
                      PerfumeBottleWidget(
                        fillRatio: p.remainingRatio,
                        liquidColor: Color(p.liquidColorHex),
                        concentration: p.concentration,
                        width: 36,
                        height: 52,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.localizedName(isAr),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              p.localizedBrand(isAr),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.primaryAccent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${item.fitScore}%',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: palette.accentText,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],

          // Signature Layering Pair for this Fit
          if (topCombo != null) ...[
            const SizedBox(height: 16),
            Text(
              isAr
                  ? 'توليفة الدمج المقترحة لهذه الإطلالة'
                  : 'Recommended Layering Pair for This Fit',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            LiquidGlassCard(
              ambientColor: Color(topCombo.result.basePerfume.liquidColorHex),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${topCombo.result.basePerfume.localizedName(isAr)} + ${topCombo.result.topPerfume.localizedName(isAr)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    topCombo.localizedReason(isAr),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.primaryText,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final baseId = topCombo.result.basePerfume.id;
                        final topId = topCombo.result.topPerfume.id;
                        if (baseId != null && topId != null) {
                          Navigator.of(context).pop();
                          controller.openPairInLab(baseId, topId);
                        }
                      },
                      icon: const Icon(Icons.science_outlined, size: 18),
                      label: Text(controller.strings.openInLab),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
