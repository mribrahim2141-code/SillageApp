import 'package:flutter/material.dart';

import '../../domain/entities/perfume.dart';
import '../../domain/services/layering_safety_guard.dart';
import '../../l10n/note_translations.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/blend_share_sheet.dart';
import '../widgets/compatibility_gauge.dart';
import '../widgets/decant_restock_sheet.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/olfactory_pyramid.dart';
import '../widgets/perfume_bottle_painter.dart';

/// Screen 2: Layer Lab (مختبر الدمج) — Dual glass selector slots, Smart Auto-Match,
/// live animated compatibility gauge, ATRA Social Safety Guard (Value #2),
/// one-tap wear check-in, missing-note discovery, share cards & saved recipes.
class LayerLabScreen extends StatefulWidget {
  const LayerLabScreen({super.key});

  @override
  State<LayerLabScreen> createState() => _LayerLabScreenState();
}

class _LayerLabScreenState extends State<LayerLabScreen> {
  String? _statusAnnouncement;
  bool _isLoggingWear = false;
  SocialVenue _selectedVenue = SocialVenue.majlis;
  bool _withBakhoor = false;

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);

    final first = controller.labFirstPerfume;
    final second = controller.labSecondPerfume;
    final result = controller.currentLayeringResult;

    final safetyReport = result == null
        ? null
        : LayeringSafetyGuard.evaluate(
            basePerfume: result.basePerfume,
            topPerfume: result.topPerfume,
            compatibilityScore: result.score,
            baseRecommendedSprays: result.recommendedBaseSprays,
            topRecommendedSprays: result.recommendedTopSprays,
            bridgeNotes: result.bridgeNotes,
            venue: _selectedVenue,
            tempC: controller.tempC,
            humidityPct: controller.humidityPct,
            withBakhoor: _withBakhoor,
          );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        // Header + Smart Auto-Match Button
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  strings.layerLabTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: controller.perfumes.length < 2
                  ? null
                  : () {
                      final best = controller.runSmartAutoMatch();
                      if (best != null) {
                        setState(() {
                          _statusAnnouncement = strings.isArabic
                              ? 'تم اختيار أفضل توليفة (${best.score}%): ${best.basePerfume.nameAr} + ${best.topPerfume.nameAr}'
                              : 'Auto-Matched best pair (${best.score}%): ${best.basePerfume.nameEn} + ${best.topPerfume.nameEn}';
                        });
                      }
                    },
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(strings.smartAutoMatch),
            ),
          ],
        ),

        if (_statusAnnouncement != null) ...[
          const SizedBox(height: 12),
          Semantics(
            container: true,
            liveRegion: true,
            child: LiquidGlassCard(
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
                      _statusAnnouncement!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.primaryText,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Dual Glass Selector Slots
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BottleSelectorSlot(
                title: strings.selectBase,
                perfume: first,
                isArabic: strings.isArabic,
                onTap: () => _openBottlePicker(
                  context,
                  controller,
                  isFirstSlot: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 56, left: 6, right: 6),
              child: IconButton.outlined(
                tooltip: strings.swapPair,
                onPressed: first != null || second != null
                    ? controller.swapLabPerfumes
                    : null,
                icon: const Icon(Icons.swap_horiz_rounded),
              ),
            ),
            Expanded(
              child: _BottleSelectorSlot(
                title: strings.selectTop,
                perfume: second,
                isArabic: strings.isArabic,
                onTap: () => _openBottlePicker(
                  context,
                  controller,
                  isFirstSlot: false,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Live Weather Factor Strip
        LiquidGlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.thermostat_rounded,
                    size: 18,
                    color: palette.accentText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${strings.temperatureLabel}: ${controller.tempC}°C',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Icon(
                    Icons.water_drop_outlined,
                    size: 16,
                    color: palette.accentText,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${strings.humidityLabel}: ${controller.humidityPct}%',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
              Semantics(
                label: '${strings.temperatureLabel}: ${controller.tempC}°C',
                child: Slider(
                  value: controller.tempC.toDouble(),
                  min: 5,
                  max: 48,
                  divisions: 43,
                  label: '${controller.tempC}°C',
                  onChanged: (v) => controller.updateClimate(tempC: v.round()),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (result == null)
          LiquidGlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  Icons.science_outlined,
                  size: 40,
                  color: palette.accentText,
                ),
                const SizedBox(height: 12),
                Text(
                  strings.pickTwoPrompt,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          )
        else ...[
          // Core Value #2: Risk-Free Layering & Social Presence Safety Guard
          if (safetyReport != null) ...[
            _SocialSafetyGuardCard(
              report: safetyReport,
              selectedVenue: _selectedVenue,
              withBakhoor: _withBakhoor,
              isArabic: strings.isArabic,
              baseIsOil: result.basePerfume.concentration.isOil,
              topIsOil: result.topPerfume.concentration.isOil,
              baseName: result.basePerfume.localizedName(strings.isArabic),
              topName: result.topPerfume.localizedName(strings.isArabic),
              onVenueChanged: (v) => setState(() => _selectedVenue = v),
              onBakhoorChanged: (v) => setState(() => _withBakhoor = v),
            ),
            const SizedBox(height: 16),
          ],

          // Live Compatibility Gauge + Anchor/Lift Ordering Card
          LiquidGlassCard(
            ambientColor: Color(result.basePerfume.liquidColorHex),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: CompatibilityGauge(
                    score: result.score,
                    strings: strings,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  result.localizedRationale(strings.isArabic),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),

                // Anchor vs. Lift Order Steps (calibrated by Safety Guard)
                Row(
                  children: [
                    Expanded(
                      child: _OrderBadgeCard(
                        stepNumber: '1',
                        roleLabel: strings.anchorFirst,
                        perfumeName:
                            result.basePerfume.localizedName(strings.isArabic),
                        sprayText: _formatSprayBadge(
                          safetyReport?.safeBaseSprays ??
                              result.recommendedBaseSprays,
                          result.basePerfume.concentration.isOil,
                          strings.isArabic,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        strings.isArabic
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        color: palette.accentText,
                      ),
                    ),
                    Expanded(
                      child: _OrderBadgeCard(
                        stepNumber: '2',
                        roleLabel: strings.liftSecond,
                        perfumeName:
                            result.topPerfume.localizedName(strings.isArabic),
                        sprayText: _formatSprayBadge(
                          safetyReport?.safeTopSprays ??
                              result.recommendedTopSprays,
                          result.topPerfume.concentration.isOil,
                          strings.isArabic,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Golden Bridge Notes Section
                Semantics(
                  header: true,
                  child: Text(
                    strings.bridgeNotesTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: palette.accentText,
                        ),
                  ),
                ),
                const SizedBox(height: 8),
                if (result.bridgeNotes.isEmpty)
                  Text(
                    strings.noBridgeNotes,
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: result.bridgeNotes.map((note) {
                      final localized =
                          NoteTranslations.localize(note, strings.isArabic);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.primaryAccent.withValues(
                            alpha: palette.isDark ? 0.24 : 0.16,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: palette.primaryAccent,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.link_rounded,
                              size: 14,
                              color: palette.accentText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              localized,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: palette.accentText,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      );
                    }).toList(growable: false),
                  ),

                const SizedBox(height: 18),

                // Application Protocol
                Semantics(
                  header: true,
                  child: Text(
                    strings.protocolTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.glassSurfaceStrong,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: palette.specularBorderEnd),
                  ),
                  child: Text(
                    result.localizedProtocol(strings.isArabic),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.55,
                        ),
                  ),
                ),

                const SizedBox(height: 18),

                // One-Tap "Wore This Blend Today" Button
                FilledButton.icon(
                  onPressed: _isLoggingWear
                      ? null
                      : () async {
                          final baseCount = safetyReport?.safeBaseSprays ??
                              result.recommendedBaseSprays;
                          final topCount = safetyReport?.safeTopSprays ??
                              result.recommendedTopSprays;
                          setState(() => _isLoggingWear = true);
                          await controller.quickLogBlendWear(
                            basePerfume: result.basePerfume,
                            topPerfume: result.topPerfume,
                            baseSprays: baseCount,
                            topSprays: topCount,
                          );
                          if (mounted) {
                            setState(() {
                              _isLoggingWear = false;
                              _statusAnnouncement = strings.isArabic
                                  ? 'تم تسجيل الخلطة في التقويم وخصم ($baseCount + $topCount) رشات من المخزون.'
                                  : 'Blend logged to Wear Calendar & deducted ($baseCount + $topCount) sprays.';
                            });
                          }
                        },
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    strings.isArabic
                        ? 'ارتديت هذه الخلطة اليوم'
                        : 'Wore This Blend Today',
                  ),
                ),

                const SizedBox(height: 10),

                // Save Recipe & Share Blend Card Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openSaveRecipeDialog(
                          context,
                          controller,
                          result.estimatedLongevityHours,
                        ),
                        icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                        label: Text(
                          strings.saveRecipeButton,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final isAr = strings.isArabic;
                          final baseSprayText = _formatSprayBadge(
                            safetyReport?.safeBaseSprays ??
                                result.recommendedBaseSprays,
                            result.basePerfume.concentration.isOil,
                            isAr,
                          );
                          final topSprayText = _formatSprayBadge(
                            safetyReport?.safeTopSprays ??
                                result.recommendedTopSprays,
                            result.topPerfume.concentration.isOil,
                            isAr,
                          );
                          final bridgeText = result.bridgeNotes.isNotEmpty
                              ? result.bridgeNotes
                                  .map(
                                    (n) => NoteTranslations.localize(n, isAr),
                                  )
                                  .join(' • ')
                              : (isAr
                                  ? 'تناغم عطري متوازن'
                                  : 'Harmonious accord');

                          BlendShareSheet.show(
                            context,
                            isArabic: isAr,
                            badgeText: isAr ? 'توليفة عَطْرَا' : 'ATRA Blend',
                            blendTitle:
                                '${result.basePerfume.localizedName(isAr)} + ${result.topPerfume.localizedName(isAr)}',
                            subtitle:
                                '${result.basePerfume.localizedBrand(isAr)} × ${result.topPerfume.localizedBrand(isAr)} • ${result.estimatedLongevityHours}${strings.hoursShort}',
                            compatibilityScore: result.score,
                            protocolSummary: result.localizedProtocol(isAr),
                            accentTint:
                                Color(result.basePerfume.liquidColorHex),
                            layers: isAr
                                ? [
                                    '${strings.anchorFirst}: ${result.basePerfume.localizedName(true)} ($baseSprayText)',
                                    '${strings.liftSecond}: ${result.topPerfume.localizedName(true)} ($topSprayText)',
                                    '${strings.bridgeNotesTitle}: $bridgeText',
                                  ]
                                : [
                                    '${strings.anchorFirst}: ${result.basePerfume.localizedName(false)} ($baseSprayText)',
                                    '${strings.liftSecond}: ${result.topPerfume.localizedName(false)} ($topSprayText)',
                                    '${strings.bridgeNotesTitle}: $bridgeText',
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
                          strings.isArabic ? 'مشاركة البطاقة' : 'Share Card',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Merged Olfactory Pyramid
          LiquidGlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    strings.mergedPyramidTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 12),
                OlfactoryPyramidWidget(
                  topNotes: result.mergedTopNotes,
                  heartNotes: result.mergedHeartNotes,
                  baseNotes: result.mergedBaseNotes,
                  bridgeNotes: result.bridgeNotes,
                  strings: strings,
                ),
              ],
            ),
          ),
        ],

        if (controller.perfumes.isNotEmpty) ...[
          const SizedBox(height: 20),
          _MissingNoteDiscoveryCard(
            perfumes: controller.perfumes,
            isArabic: strings.isArabic,
          ),
        ],

        const SizedBox(height: 20),

        // Saved Recipes Section
        Semantics(
          header: true,
          child: Text(
            strings.savedRecipesTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 10),
        if (controller.recipes.isEmpty)
          LiquidGlassCard(
            padding: const EdgeInsets.all(18),
            child: Text(
              strings.noSavedRecipes,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        else
          ...controller.recipes.map((recipe) {
            final base = controller.perfumeById(recipe.basePerfumeId);
            final top = controller.perfumeById(recipe.topPerfumeId);
            if (base == null || top == null) return const SizedBox.shrink();

            final title =
                '${base.localizedName(strings.isArabic)} + ${top.localizedName(strings.isArabic)}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LiquidGlassCard(
                ambientColor: Color(base.liquidColorHex),
                onTap: () => controller.openPairInLab(base.id!, top.id!),
                semanticLabel: '$title — ${recipe.compatibilityScore}%',
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.primaryAccent.withValues(
                          alpha: palette.isDark ? 0.2 : 0.14,
                        ),
                        border: Border.all(color: palette.primaryAccent),
                      ),
                      child: Center(
                        child: Text(
                          '${recipe.compatibilityScore}%',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: palette.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '★ ${recipe.userRating.toStringAsFixed(1)} • ${recipe.longevityHours}${strings.hoursShort} • ${recipe.weatherTag}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: strings.isArabic
                          ? 'ارتديت هذه الخلطة اليوم'
                          : 'Wore Today',
                      onPressed: () async {
                        await controller.quickLogBlendWear(
                          basePerfume: base,
                          topPerfume: top,
                          baseSprays: recipe.baseSprays,
                          topSprays: recipe.topSprays,
                          recipeId: recipe.id,
                        );
                        if (mounted) {
                          setState(() {
                            _statusAnnouncement = strings.isArabic
                                ? 'تم تسجيل ($title) في تقويم اليوم.'
                                : 'Logged ($title) to today\'s calendar.';
                          });
                        }
                      },
                      icon: Icon(
                        Icons.check_circle_outline_rounded,
                        color: palette.successColor,
                      ),
                    ),
                    IconButton(
                      tooltip: strings.isArabic
                          ? 'مشاركة بطاقة الخلطة'
                          : 'Share Blend Card',
                      onPressed: () {
                        final isAr = strings.isArabic;
                        final baseSprayText = _formatSprayBadge(
                          recipe.baseSprays,
                          base.concentration.isOil,
                          isAr,
                        );
                        final topSprayText = _formatSprayBadge(
                          recipe.topSprays,
                          top.concentration.isOil,
                          isAr,
                        );
                        BlendShareSheet.show(
                          context,
                          isArabic: isAr,
                          badgeText: isAr ? 'وصفة عَطْرَا' : 'ATRA Recipe',
                          blendTitle: title,
                          subtitle:
                              '★ ${recipe.userRating.toStringAsFixed(1)} • ${recipe.longevityHours}${strings.hoursShort} • ${recipe.weatherTag}',
                          compatibilityScore: recipe.compatibilityScore,
                          protocolSummary:
                              isAr ? recipe.rationaleAr : recipe.rationaleEn,
                          accentTint: Color(base.liquidColorHex),
                          layers: isAr
                              ? [
                                  '${strings.anchorFirst}: ${base.localizedName(true)} ($baseSprayText)',
                                  '${strings.liftSecond}: ${top.localizedName(true)} ($topSprayText)',
                                ]
                              : [
                                  '${strings.anchorFirst}: ${base.localizedName(false)} ($baseSprayText)',
                                  '${strings.liftSecond}: ${top.localizedName(false)} ($topSprayText)',
                                ],
                        );
                      },
                      icon: Icon(
                        Icons.share_rounded,
                        color: palette.accentText,
                      ),
                    ),
                    IconButton(
                      tooltip: strings.delete,
                      onPressed: () => controller.deleteRecipe(recipe.id!),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: palette.warningColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  String _formatSprayBadge(int count, bool isOil, bool isArabic) {
    if (isArabic) {
      return isOil ? '$count مسحة' : '$count رشات';
    }
    return isOil
        ? '$count ${count == 1 ? 'dab' : 'dabs'}'
        : '$count ${count == 1 ? 'spray' : 'sprays'}';
  }

  Future<void> _openBottlePicker(
    BuildContext context,
    SillageController controller, {
    required bool isFirstSlot,
  }) async {
    final strings = controller.strings;
    final selected = await showModalBottomSheet<Perfume>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.9,
          builder: (ctx, scrollController) {
            return SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              strings.choosePerfumeSheetTitle,
                              style: Theme.of(ctx).textTheme.titleLarge,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: strings.cancel,
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: controller.perfumes.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, index) {
                        final p = controller.perfumes[index];
                        return LiquidGlassCard(
                          ambientColor: Color(p.liquidColorHex),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          onTap: () => Navigator.of(ctx).pop(p),
                          semanticLabel:
                              '${p.localizedName(strings.isArabic)} — ${p.localizedBrand(strings.isArabic)}',
                          child: Row(
                            children: [
                              PerfumeBottleWidget(
                                fillRatio: p.remainingRatio,
                                liquidColor: Color(p.liquidColorHex),
                                concentration: p.concentration,
                                width: 34,
                                height: 50,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.localizedName(strings.isArabic),
                                      style: Theme.of(ctx).textTheme.titleSmall,
                                    ),
                                    Text(
                                      '${p.localizedBrand(strings.isArabic)} • ${p.concentration.localizedShort(strings.isArabic)}',
                                      style: Theme.of(ctx).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (selected != null && selected.id != null) {
      if (isFirstSlot) {
        controller.selectLabFirstPerfume(selected.id);
      } else {
        controller.selectLabSecondPerfume(selected.id);
      }
    }
  }

  Future<void> _openSaveRecipeDialog(
    BuildContext context,
    SillageController controller,
    int defaultLongevity,
  ) async {
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    double rating = 4.5;
    int longevity = defaultLongevity;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        strings.saveRecipeButton,
                        style: Theme.of(sheetCtx).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${strings.personalRating}: ${rating.toStringAsFixed(1)} / 5.0',
                      style: Theme.of(sheetCtx).textTheme.titleSmall,
                    ),
                    Slider(
                      value: rating,
                      min: 1.0,
                      max: 5.0,
                      divisions: 8,
                      label: rating.toStringAsFixed(1),
                      onChanged: (v) => setSheetState(() => rating = v),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${strings.longevityLabel}: $longevity ${strings.hoursShort}',
                      style: Theme.of(sheetCtx).textTheme.titleSmall?.copyWith(
                            color: palette.accentText,
                          ),
                    ),
                    Slider(
                      value: longevity.toDouble(),
                      min: 2,
                      max: 16,
                      divisions: 14,
                      label: '$longevity ${strings.hoursShort}',
                      onChanged: (v) =>
                          setSheetState(() => longevity = v.round()),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(sheetCtx).pop(true),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(strings.saveRecipeButton),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      await controller.saveCurrentRecipe(
        userRating: rating,
        longevityHours: longevity,
      );
      if (mounted) {
        setState(() {
          _statusAnnouncement = strings.recipeSavedMessage;
        });
      }
    }
  }
}

class _SocialSafetyGuardCard extends StatelessWidget {
  const _SocialSafetyGuardCard({
    required this.report,
    required this.selectedVenue,
    required this.withBakhoor,
    required this.isArabic,
    required this.baseIsOil,
    required this.topIsOil,
    required this.baseName,
    required this.topName,
    required this.onVenueChanged,
    required this.onBakhoorChanged,
  });

  final LayeringSafetyReport report;
  final SocialVenue selectedVenue;
  final bool withBakhoor;
  final bool isArabic;
  final bool baseIsOil;
  final bool topIsOil;
  final String baseName;
  final String topName;
  final ValueChanged<SocialVenue> onVenueChanged;
  final ValueChanged<bool> onBakhoorChanged;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final Color statusColor;
    final IconData statusIcon;

    switch (report.status) {
      case LayerSafetyStatus.safeGreen:
        statusColor = palette.successColor;
        statusIcon = Icons.verified_user_outlined;
      case LayerSafetyStatus.cautionAmber:
        statusColor = palette.primaryAccent;
        statusIcon = Icons.gpp_maybe_outlined;
      case LayerSafetyStatus.clashRed:
        statusColor = palette.warningColor;
        statusIcon = Icons.gpp_bad_outlined;
    }

    final warnings = isArabic ? report.warningsAr : report.warningsEn;
    final steps = isArabic ? report.ritualStepsAr : report.ritualStepsEn;

    return LiquidGlassCard(
      ambientColor: statusColor,
      isHighlighted: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic
                      ? 'صمام الأمان للحضور الاجتماعي'
                      : 'Social Presence Safety Guard',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              FilterChip(
                avatar: Icon(
                  Icons.local_fire_department_outlined,
                  size: 15,
                  color: withBakhoor ? palette.accentText : palette.secondaryText,
                ),
                label: Text(
                  isArabic ? 'مع بخور' : '+ Bakhoor',
                  style: const TextStyle(fontSize: 12),
                ),
                selected: withBakhoor,
                onSelected: onBakhoorChanged,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Social Venue Selector Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: SocialVenue.values.map((venue) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(venue.localizedLabel(isArabic)),
                    selected: selectedVenue == venue,
                    onSelected: (_) => onVenueChanged(venue),
                  ),
                );
              }).toList(growable: false),
            ),
          ),

          const SizedBox(height: 12),

          // Verdict Banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: statusColor.withValues(alpha: 0.55)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? report.headlineAr : report.headlineEn,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? 'نطاق الفوحان المتوقع: ${report.sillageRadiusAr}'
                      : 'Expected Sillage Radius: ${report.sillageRadiusEn}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.primaryText,
                      ),
                ),
              ],
            ),
          ),

          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...warnings.map(
              (w) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: statusColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        w,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: palette.primaryText,
                              height: 1.4,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 10),
          Text(
            isArabic
                ? 'خطوات التطيّب الآمن لهذا المكان:'
                : 'Risk-Free Application Steps for This Venue:',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: palette.accentText,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          ...steps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                step,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.45,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BridgeCandidate {
  const _BridgeCandidate({
    required this.noteEn,
    required this.noteAr,
    required this.decantNameEn,
    required this.decantNameAr,
    required this.colorHex,
    required this.partners,
  });

  final String noteEn;
  final String noteAr;
  final String decantNameEn;
  final String decantNameAr;
  final int colorHex;
  final List<String> partners;
}

class _MissingNoteDiscoveryCard extends StatefulWidget {
  const _MissingNoteDiscoveryCard({
    required this.perfumes,
    required this.isArabic,
  });

  final List<Perfume> perfumes;
  final bool isArabic;

  @override
  State<_MissingNoteDiscoveryCard> createState() =>
      _MissingNoteDiscoveryCardState();
}

class _MissingNoteDiscoveryCardState extends State<_MissingNoteDiscoveryCard> {
  int _selectedIndex = 0;

  static const List<_BridgeCandidate> _bridgeCatalog = [
    _BridgeCandidate(
      noteEn: 'Saffron',
      noteAr: 'الزعفران',
      decantNameEn: 'Saffron & Suede Elixir Decant',
      decantNameAr: 'تقسيمة الزعفران والجلد المخملي',
      colorHex: 0xFFC84B31,
      partners: ['oud', 'rose', 'amber', 'leather', 'vanilla', 'sandalwood'],
    ),
    _BridgeCandidate(
      noteEn: 'White Musk',
      noteAr: 'المسك الأبيض',
      decantNameEn: 'Pure White Musk Layering Base',
      decantNameAr: 'تقسيمة المسك الأبيض النقي للدمج',
      colorHex: 0xFFE6D59A,
      partners: ['bergamot', 'rose', 'oud', 'jasmine', 'cedar', 'iris'],
    ),
    _BridgeCandidate(
      noteEn: 'Cardamom',
      noteAr: 'الهيل',
      decantNameEn: 'Spiced Cardamom & Tonka Decant',
      decantNameAr: 'تقسيمة الهيل وحبوب التونكا',
      colorHex: 0xFFB8864B,
      partners: ['vanilla', 'coffee', 'bergamot', 'amber', 'cedar', 'vetiver'],
    ),
    _BridgeCandidate(
      noteEn: 'Iris',
      noteAr: 'السوسن',
      decantNameEn: 'Velvet Iris & Ambrette Decant',
      decantNameAr: 'تقسيمة السوسن المخملي والأمبريت',
      colorHex: 0xFF3C5388,
      partners: ['bergamot', 'vanilla', 'leather', 'musk', 'vetiver', 'cedar'],
    ),
    _BridgeCandidate(
      noteEn: 'Vanilla',
      noteAr: 'الفانيليا',
      decantNameEn: 'Madagascar Vanilla & Benzoin Decant',
      decantNameAr: 'تقسيمة فانيليا مدغشقر والجاوي',
      colorHex: 0xFFD4AF37,
      partners: ['oud', 'tobacco', 'coffee', 'rose', 'bergamot', 'cinnamon'],
    ),
    _BridgeCandidate(
      noteEn: 'Bergamot',
      noteAr: 'البرغموت',
      decantNameEn: 'Calabrian Bergamot Lift Decant',
      decantNameAr: 'تقسيمة برغموت كالابريا المنعش',
      colorHex: 0xFF39A7B8,
      partners: ['oud', 'amber', 'vetiver', 'cedar', 'musk', 'lavender'],
    ),
    _BridgeCandidate(
      noteEn: 'Pink Pepper',
      noteAr: 'الفلفل الوردي',
      decantNameEn: 'Pink Pepper & Incense Spark Decant',
      decantNameAr: 'تقسيمة الفلفل الوردي والبخور',
      colorHex: 0xFFB03A5B,
      partners: ['rose', 'bergamot', 'patchouli', 'amber', 'cedar', 'oud'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final isAr = widget.isArabic;

    final existingNotesLower = widget.perfumes
        .expand((p) => p.allNotes)
        .map((n) => n.trim().toLowerCase())
        .toSet();

    final missingPool = _bridgeCatalog
        .where((c) => !existingNotesLower.contains(c.noteEn.toLowerCase()))
        .toList(growable: false);

    final activePool = missingPool.isNotEmpty ? missingPool : _bridgeCatalog;

    final scored = activePool.map((candidate) {
      final matchedBottles = widget.perfumes.where((p) {
        final notesStr = p.allNotes.join(' ').toLowerCase();
        return candidate.partners.any((partner) => notesStr.contains(partner));
      }).toList(growable: false);

      final effectiveMatches = matchedBottles.isNotEmpty
          ? matchedBottles
          : widget.perfumes.take(2).toList(growable: false);

      final compatibility = (88 + (effectiveMatches.length * 2)).clamp(88, 97);

      return (
        candidate: candidate,
        matchedBottles: effectiveMatches,
        compatibility: compatibility,
      );
    }).toList(growable: false)
      ..sort(
        (a, b) => b.matchedBottles.length.compareTo(a.matchedBottles.length),
      );

    final top3 = scored.take(3).toList(growable: false);
    final safeIndex = _selectedIndex % top3.length;
    final current = top3[safeIndex];
    final noteLabel =
        isAr ? current.candidate.noteAr : current.candidate.noteEn;
    final pairedNames = current.matchedBottles
        .take(3)
        .map((p) => p.localizedName(isAr))
        .join(isAr ? '، ' : ', ');

    return LiquidGlassCard(
      ambientColor: Color(current.candidate.colorHex),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.explore_outlined,
                size: 20,
                color: palette.accentText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    isAr
                        ? 'مكتشف النوتة المفقودة (توليفات جديدة)'
                        : 'Missing Note Discovery (Unlock New Blends)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: palette.accentText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.primaryAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.primaryAccent),
                ),
                child: Text(
                  '${current.compatibility}%',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: palette.accentText,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(top3.length, (idx) {
              final item = top3[idx];
              final label = isAr ? item.candidate.noteAr : item.candidate.noteEn;
              return ChoiceChip(
                label: Text('+ $label'),
                selected: idx == safeIndex,
                onSelected: (_) => setState(() => _selectedIndex = idx),
              );
            }),
          ),
          const SizedBox(height: 12),
          Text(
            isAr
                ? 'إضافة نوتة ($noteLabel) إلى خزانتك تفتح ${current.matchedBottles.length} توليفات جديدة بتناغم يصل إلى ${current.compatibility}% مع: $pairedNames.'
                : 'Adding ($noteLabel) unlocks ${current.matchedBottles.length} new layering blends up to ${current.compatibility}% harmony with: $pairedNames.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.primaryText,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              final template = widget.perfumes.first;
              final decantPerfume = Perfume(
                nameEn: current.candidate.decantNameEn,
                nameAr: current.candidate.decantNameAr,
                brandEn: 'ATRA Discovery Decant',
                brandAr: 'تقسيمات اكتشاف عَطْرَا',
                concentration: template.concentration,
                family: template.family,
                topNotes: [current.candidate.noteEn],
                heartNotes: [current.candidate.noteEn],
                baseNotes: const ['Amber', 'Musk'],
                bottleSizeMl: 5,
                remainingMl: 5.0,
                liquidColorHex: current.candidate.colorHex,
                idealSeasons: const ['Autumn', 'Winter', 'Spring'],
              );
              DecantRestockSheet.show(
                context,
                perfume: decantPerfume,
                isArabic: isAr,
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.accentText,
              side: BorderSide(
                color: palette.primaryAccent.withValues(alpha: 0.7),
              ),
            ),
            icon: const Icon(Icons.local_mall_outlined, size: 18),
            label: Text(
              isAr
                  ? 'اطلب عينة (Decant) لتجربة $noteLabel'
                  : 'Request Decant to Try $noteLabel',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottleSelectorSlot extends StatelessWidget {
  const _BottleSelectorSlot({
    required this.title,
    required this.perfume,
    required this.isArabic,
    required this.onTap,
  });

  final String title;
  final Perfume? perfume;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final selected = perfume;

    return LiquidGlassCard(
      ambientColor: selected != null ? Color(selected.liquidColorHex) : null,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      semanticLabel: selected != null
          ? '$title: ${selected.localizedName(isArabic)}'
          : title,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 158),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.accentText,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            if (selected == null) ...[
              Icon(
                Icons.add_circle_outline_rounded,
                size: 38,
                color: palette.secondaryText,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else ...[
              PerfumeBottleWidget(
                fillRatio: selected.remainingRatio,
                liquidColor: Color(selected.liquidColorHex),
                concentration: selected.concentration,
                width: 44,
                height: 66,
              ),
              const SizedBox(height: 8),
              Text(
                selected.localizedName(isArabic),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                selected.concentration.localizedShort(isArabic),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrderBadgeCard extends StatelessWidget {
  const _OrderBadgeCard({
    required this.stepNumber,
    required this.roleLabel,
    required this.perfumeName,
    required this.sprayText,
  });

  final String stepNumber;
  final String roleLabel;
  final String perfumeName;
  final String sprayText;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.glassSurfaceStrong,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.specularBorderStart),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$stepNumber. $roleLabel',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.accentText,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              perfumeName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              sprayText,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
