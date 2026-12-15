import 'package:flutter/material.dart';

import '../../data/services/maceration_wishlist_service.dart';
import '../../data/services/wear_calendar_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/wear_log.dart';
import '../../domain/services/gulf_climate_truth_engine.dart';
import '../../l10n/note_translations.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/decant_restock_sheet.dart';
import '../widgets/edit_perfume_sheet.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/olfactory_pyramid.dart';
import '../widgets/perfume_bottle_painter.dart';
import 'wear_calendar_screen.dart';

/// Full fragrance inspection screen featuring:
/// - Edit & volume calibration modal sheet
/// - Hyper-Local Gulf Climate Truth card (Jeddah, Riyadh, Dammam, Dubai, Winter)
/// - Maceration (Resting & Maturation) countdown timer
/// - Animated interactive Olfactory Pyramid (Top / Heart / Base)
/// - Smart Bottle Tracker with 1..10 sprays wear logging (0.1 ml per spray)
/// - Low-stock alert banner & Decant/Restock concierge trigger
class PerfumeDetailScreen extends StatefulWidget {
  const PerfumeDetailScreen({
    super.key,
    required this.perfumeId,
  });

  final int perfumeId;

  @override
  State<PerfumeDetailScreen> createState() => _PerfumeDetailScreenState();
}

class _PerfumeDetailScreenState extends State<PerfumeDetailScreen> {
  List<WearLog> _history = const [];
  MacerationPlan? _macerationPlan;
  String? _liveAnnouncement;
  String _selectedGulfCityId = 'jeddah';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final controller = SillageScope.of(context);
    final logs = await controller.getWearLogsForPerfume(widget.perfumeId);
    final plan = await MacerationWishlistService.getMacerationForPerfume(
      widget.perfumeId,
    );
    if (mounted) {
      setState(() {
        _history = logs;
        _macerationPlan = plan;
      });
    }
  }

  void _openWearCalendar() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const WearCalendarScreen(),
      ),
    );
  }

  Future<void> _startMaceration(int days, bool isArabic) async {
    final plan = MacerationPlan(
      perfumeId: widget.perfumeId,
      startMillis: DateTime.now().millisecondsSinceEpoch,
      durationDays: days,
    );
    await MacerationWishlistService.setMacerationPlan(plan);
    await _loadHistory();
    if (mounted) {
      setState(() {
        _liveAnnouncement = isArabic
            ? 'تم بدء مؤقت التعتيق لمدة $days يوماً.'
            : 'Maceration timer started for $days days.';
      });
    }
  }

  Future<void> _clearMaceration(bool isArabic) async {
    await MacerationWishlistService.removeMacerationPlan(widget.perfumeId);
    await _loadHistory();
    if (mounted) {
      setState(() {
        _liveAnnouncement = isArabic
            ? 'تم إنهاء مؤقت التعتيق.'
            : 'Maceration timer cleared.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    final perfume = controller.perfumeById(widget.perfumeId);

    if (perfume == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(strings.noPerfumesMatch)),
      );
    }

    final liquidColor = Color(perfume.liquidColorHex);
    final name = perfume.localizedName(strings.isArabic);
    final brand = perfume.localizedBrand(strings.isArabic);
    final activeCity = GulfCityProfile.byId(_selectedGulfCityId);
    final gulfTruth = GulfClimateTruthEngine.evaluate(
      perfume: perfume,
      city: activeCity,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          brand,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: palette.secondaryText),
        ),
        actions: [
          IconButton(
            tooltip: strings.isArabic
                ? 'تعديل بيانات العطر'
                : 'Edit Fragrance',
            onPressed: () => _openEditSheet(context, controller, perfume),
            icon: Icon(
              Icons.edit_outlined,
              color: palette.primaryText,
            ),
          ),
          IconButton(
            tooltip: strings.isArabic
                ? 'تقويم الاستخدام اليومي'
                : 'Daily Wear Calendar',
            onPressed: _openWearCalendar,
            icon: Icon(
              Icons.calendar_month_rounded,
              color: palette.accentText,
            ),
          ),
          IconButton(
            tooltip: perfume.isFavorite
                ? strings.favoriteRemove
                : strings.favoriteAdd,
            onPressed: () => controller.toggleFavorite(perfume.id!),
            icon: Icon(
              perfume.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: perfume.isFavorite
                  ? palette.primaryAccent
                  : palette.primaryText,
            ),
          ),
          IconButton(
            tooltip: strings.deletePerfume,
            onPressed: () => _confirmDelete(context, controller, perfume),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: palette.warningColor,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.85),
                    radius: 1.1,
                    colors: [
                      liquidColor.withValues(alpha: palette.isDark ? 0.24 : 0.14),
                      palette.background,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                // Hero Bottle + Identity Glass Card
                LiquidGlassCard(
                  ambientColor: liquidColor,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      PerfumeBottleWidget(
                        fillRatio: perfume.remainingRatio,
                        liquidColor: liquidColor,
                        concentration: perfume.concentration,
                        width: 84,
                        height: 124,
                        semanticLabel: '$name — ${perfume.remainingPercent}%',
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.primaryAccent.withValues(
                                  alpha: palette.isDark ? 0.20 : 0.14,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: palette.primaryAccent
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                '${perfume.concentration.localizedShort(strings.isArabic)} • ${perfume.family.localizedLabel(strings.isArabic)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: palette.accentText),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Semantics(
                              header: true,
                              child: Text(
                                name,
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              brand,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: palette.secondaryText),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: perfume.idealSeasons.map((season) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.chipSurface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    NoteTranslations.localizeSeason(
                                      season,
                                      strings.isArabic,
                                    ),
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                );
                              }).toList(growable: false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (_liveAnnouncement != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: LiquidGlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      isHighlighted: true,
                      onTap: _openWearCalendar,
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: palette.successColor,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _liveAnnouncement!,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Icon(
                            Icons.calendar_month_rounded,
                            size: 18,
                            color: palette.accentText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Low-stock alert banner + direct Restock/Decant CTA
                if (perfume.isLowStock) ...[
                  const SizedBox(height: 14),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.warningColor.withValues(
                          alpha: palette.isDark ? 0.18 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: palette.warningColor.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: palette.warningColor,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  strings.lowStockAlertBanner,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: palette.warningColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            onPressed: () => DecantRestockSheet.show(
                              context,
                              perfume: perfume,
                              isArabic: strings.isArabic,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.warningColor,
                              foregroundColor: const Color(0xFF0A0A0D),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.shopping_bag_outlined,
                              size: 18,
                            ),
                            label: Text(
                              strings.isArabic
                                  ? 'اطلب إعادة تعبئة أو عينة الآن'
                                  : 'Order Restock or Decant Now',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                // Smart Bottle Tracker Card
                LiquidGlassCard(
                  ambientColor: liquidColor,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.water_drop_outlined,
                            color: palette.accentText,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                strings.bottleTracker,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ),
                          Text(
                            '${perfume.remainingPercent}%',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: perfume.isLowStock
                                      ? palette.warningColor
                                      : palette.accentText,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        label:
                            '${perfume.remainingMl.toStringAsFixed(1)} / ${perfume.bottleSizeMl} ${strings.mlUnit}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: perfume.remainingRatio,
                            minHeight: 10,
                            backgroundColor:
                                palette.secondaryText.withValues(alpha: 0.2),
                            color: perfume.isLowStock
                                ? palette.warningColor
                                : palette.primaryAccent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${perfume.remainingMl.toStringAsFixed(1)} ${strings.mlUnit}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '${perfume.bottleSizeMl} ${strings.mlUnit}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: perfume.remainingMl <= 0
                            ? null
                            : () => _openLogWearModal(
                                context, controller, perfume),
                        icon: const Icon(Icons.opacity_rounded),
                        label: Text(strings.logWearButton),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => DecantRestockSheet.show(
                          context,
                          perfume: perfume,
                          isArabic: strings.isArabic,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.accentText,
                          side: BorderSide(
                            color: palette.primaryAccent.withValues(alpha: 0.65),
                          ),
                        ),
                        icon: const Icon(
                          Icons.local_mall_outlined,
                          size: 18,
                        ),
                        label: Text(
                          strings.isArabic
                              ? 'طلب عينة (Decant) أو إعادة تعبئة'
                              : 'Request Decant or Restock',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Core Value #4: Hyper-Local Gulf Climate Truth Card
                _GulfClimateTruthMiniCard(
                  truth: gulfTruth,
                  selectedCityId: _selectedGulfCityId,
                  isArabic: strings.isArabic,
                  onSelectCity: (id) => setState(() => _selectedGulfCityId = id),
                ),

                const SizedBox(height: 18),

                // Maceration (Resting & Maturation) Tracker Card
                _MacerationCard(
                  plan: _macerationPlan,
                  isArabic: strings.isArabic,
                  suggestMaceration: gulfTruth.benefitsFromMaceration,
                  onStartDays: (days) =>
                      _startMaceration(days, strings.isArabic),
                  onClear: () => _clearMaceration(strings.isArabic),
                ),

                const SizedBox(height: 20),

                // Interactive Olfactory Pyramid Section
                LiquidGlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          strings.olfactoryPyramid,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.pyramidHint,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      OlfactoryPyramidWidget(
                        topNotes: perfume.topNotes,
                        heartNotes: perfume.heartNotes,
                        baseNotes: perfume.baseNotes,
                        strings: strings,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Recent Wear History Card + Calendar Link
                LiquidGlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                strings.recentWearHistory,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _openWearCalendar,
                            icon: Icon(
                              Icons.calendar_month_rounded,
                              size: 18,
                              color: palette.accentText,
                            ),
                            label: Text(
                              strings.isArabic ? 'التقويم' : 'Calendar',
                              style: TextStyle(color: palette.accentText),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_history.isEmpty)
                        Text(
                          strings.noWearHistory,
                          style: Theme.of(context).textTheme.bodySmall,
                        )
                      else
                        ..._history.take(6).map((log) {
                          final occasion =
                              ScentOccasion.fromCode(log.occasion);
                          final date = DateTime.fromMillisecondsSinceEpoch(
                            log.timestamp,
                          );
                          final dateLabel =
                              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          return MergeSemantics(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.history_rounded,
                                    size: 18,
                                    color: palette.accentText,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${occasion.localizedLabel(strings.isArabic)} • ${log.tempCelsius}°C • $dateLabel',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    '-${log.mlDeducted.toStringAsFixed(1)} ${strings.mlUnit}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: palette.accentText),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditSheet(
    BuildContext context,
    SillageController controller,
    Perfume perfume,
  ) async {
    final strings = controller.strings;
    final updated = await showModalBottomSheet<Perfume>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditPerfumeSheet(
        perfume: perfume,
        onSave: (edited) => controller.updatePerfume(edited),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _liveAnnouncement = strings.isArabic
            ? 'تم حفظ تعديلات العطر ومعايرة الكمية (${updated.remainingMl.toStringAsFixed(1)} ${strings.mlUnit}).'
            : 'Fragrance details & volume updated (${updated.remainingMl.toStringAsFixed(1)} ${strings.mlUnit}).';
      });
    }
  }

  Future<void> _openLogWearModal(
    BuildContext context,
    SillageController controller,
    Perfume perfume,
  ) async {
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    int sprays = perfume.concentration.isOil ? 2 : 4;
    ScentOccasion selectedOccasion = controller.occasion;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final deduction = (sprays * 0.1).toStringAsFixed(1);
            final unitLabel = perfume.concentration.isOil
                ? strings.dabsCount
                : strings.spraysCount;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        '${strings.logWearButton} — ${perfume.localizedName(strings.isArabic)}',
                        style: Theme.of(sheetCtx).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          unitLabel,
                          style: Theme.of(sheetCtx).textTheme.titleMedium,
                        ),
                        Row(
                          children: [
                            IconButton.outlined(
                              tooltip: '-',
                              onPressed: sprays > 1
                                  ? () => setSheetState(() => sprays--)
                                  : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                '$sprays',
                                style: Theme.of(sheetCtx)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(color: palette.accentText),
                              ),
                            ),
                            IconButton.outlined(
                              tooltip: '+',
                              onPressed: sprays < 10
                                  ? () => setSheetState(() => sprays++)
                                  : null,
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Slider(
                      value: sprays.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '$sprays',
                      onChanged: (v) =>
                          setSheetState(() => sprays = v.round()),
                    ),
                    Text(
                      '${strings.estimatedDeduction}: -$deduction ${strings.mlUnit}',
                      textAlign: TextAlign.center,
                      style: Theme.of(sheetCtx)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: palette.accentText),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.occasionLabel,
                      style: Theme.of(sheetCtx).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ScentOccasion.values.map((occ) {
                        return ChoiceChip(
                          label: Text(occ.localizedLabel(strings.isArabic)),
                          selected: selectedOccasion == occ,
                          onSelected: (_) =>
                              setSheetState(() => selectedOccasion = occ),
                        );
                      }).toList(growable: false),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(sheetCtx).pop(true),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(strings.confirmLogWear),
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
      final updated = await controller.logWear(
        perfumeId: perfume.id!,
        spraysUsed: sprays,
        occasion: selectedOccasion,
      );

      await WearCalendarService.addEntry(
        WearLogEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          dateKey: WearCalendarService.formatDateKey(DateTime.now()),
          perfumeId: perfume.id,
          nameAr: perfume.localizedName(true),
          nameEn: perfume.localizedName(false),
          brandAr: perfume.localizedBrand(true),
          brandEn: perfume.localizedBrand(false),
          colorHex: perfume.liquidColorHex,
          sprays: sprays,
          note: selectedOccasion.localizedLabel(strings.isArabic),
        ),
      );

      await _loadHistory();
      if (mounted) {
        setState(() {
          _liveAnnouncement =
              '${strings.wearLoggedSuccess} (${updated.remainingMl.toStringAsFixed(1)} ${strings.mlUnit})';
        });
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SillageController controller,
    Perfume perfume,
  ) async {
    final strings = controller.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(strings.deleteConfirmTitle),
          content: Text(strings.deleteConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(strings.delete),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await controller.deletePerfume(perfume.id!);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class _GulfClimateTruthMiniCard extends StatelessWidget {
  const _GulfClimateTruthMiniCard({
    required this.truth,
    required this.selectedCityId,
    required this.isArabic,
    required this.onSelectCity,
  });

  final GulfBottleTruth truth;
  final String selectedCityId;
  final bool isArabic;
  final ValueChanged<String> onSelectCity;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final Color fitColor;
    switch (truth.fit) {
      case GulfClimateFit.ideal:
        fitColor = palette.successColor;
      case GulfClimateFit.manageable:
        fitColor = palette.primaryAccent;
      case GulfClimateFit.heatTrap:
        fitColor = palette.warningColor;
    }

    return LiquidGlassCard(
      ambientColor: fitColor,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                size: 20,
                color: palette.accentText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    isArabic
                        ? 'أداؤه الحقيقي في أجواء الخليج'
                        : 'True Gulf Climate Performance',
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
                  color: fitColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: fitColor),
                ),
                child: Text(
                  '${truth.fitScore}%',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: fitColor,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: GulfCityProfile.presets.map((city) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ChoiceChip(
                    label: Text(city.localizedName(isArabic)),
                    selected: selectedCityId == city.id,
                    onSelected: (_) => onSelectCity(city.id),
                  ),
                );
              }).toList(growable: false),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.glassSurfaceStrong,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.specularBorderEnd),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isArabic ? 'التقييم الأوروبي' : 'Euro Rating',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        isArabic
                            ? '${truth.europeanRatedHours} س'
                            : '${truth.europeanRatedHours}h',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: palette.secondaryText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isArabic ? 'ثبات البشرة' : 'Gulf Skin',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        isArabic
                            ? '${truth.gulfSkinHours} س'
                            : '${truth.gulfSkinHours}h',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: fitColor,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isArabic ? 'ثبات الملابس' : 'On Fabric',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        isArabic
                            ? '${truth.gulfFabricHours} س'
                            : '${truth.gulfFabricHours}h',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: palette.accentText,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isArabic ? truth.realitySummaryAr : truth.realitySummaryEn,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.primaryText,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            isArabic ? '💡 ${truth.proTipAr}' : '💡 ${truth.proTipEn}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.accentText,
                  height: 1.45,
                ),
          ),
        ],
      ),
    );
  }
}

class _MacerationCard extends StatelessWidget {
  const _MacerationCard({
    required this.plan,
    required this.isArabic,
    required this.suggestMaceration,
    required this.onStartDays,
    required this.onClear,
  });

  final MacerationPlan? plan;
  final bool isArabic;
  final bool suggestMaceration;
  final ValueChanged<int> onStartDays;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final active = plan;

    return LiquidGlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.hourglass_bottom_rounded,
                size: 20,
                color: palette.accentText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    isArabic
                        ? 'مؤقت التعتيق والراحة (Maceration)'
                        : 'Maceration & Resting Timer',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: palette.accentText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              if (active != null)
                IconButton(
                  tooltip: isArabic ? 'إنهاء المؤقت' : 'Reset Timer',
                  onPressed: onClear,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: palette.secondaryText,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (active == null) ...[
            Text(
              suggestMaceration
                  ? (isArabic
                      ? 'يُوصى بشدة بتعتيق هذا العطر (30–45 يوماً) في مكان بارد ومظلم بعد أول 5 رشات ليرتفع ثباته في أجواء الخليج:'
                      : 'Strongly recommended to rest this heavy/extrait bottle (30–45 days) in a cool dark spot after initial sprays for stronger Gulf hold:')
                  : (isArabic
                      ? 'تحتاج العطور الجديدة إلى فترة راحة في مكان مظلم وبارد بعد الرش الأول ليتجانس السائل ويرتفع الثبات:'
                      : 'Newly opened fragrances benefit from resting in a cool, dark spot after first sprays to deepen longevity:'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [21, 30, 45, 60].map((days) {
                return ActionChip(
                  avatar: Icon(
                    Icons.play_arrow_rounded,
                    size: 16,
                    color: palette.accentText,
                  ),
                  label: Text(
                    isArabic ? 'تعتيق $days يوم' : '$days Days',
                  ),
                  onPressed: () => onStartDays(days),
                );
              }).toList(growable: false),
            ),
          ] else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: active.progress,
                minHeight: 8,
                backgroundColor: palette.secondaryText.withValues(alpha: 0.2),
                color: active.isReady
                    ? palette.successColor
                    : palette.primaryAccent,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  active.isReady
                      ? Icons.verified_rounded
                      : Icons.schedule_rounded,
                  size: 18,
                  color: active.isReady
                      ? palette.successColor
                      : palette.accentText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    active.isReady
                        ? (isArabic
                            ? 'اكتملت فترة التعتيق (${active.durationDays} يوماً) — العطر في ذروة نضجه وثباته!'
                            : 'Maceration complete (${active.durationDays} days) — Peak maturation reached!')
                        : (isArabic
                            ? 'مضى ${active.elapsedDays} من ${active.durationDays} يوماً • متبقي ${active.remainingDays} يوماً للجاهزية'
                            : 'Day ${active.elapsedDays} of ${active.durationDays} • ${active.remainingDays} days left'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: active.isReady
                              ? palette.successColor
                              : palette.primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
