import 'package:flutter/material.dart';

import '../../data/services/maceration_wishlist_service.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/services/gulf_climate_truth_engine.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/perfume_bottle_painter.dart';
import 'perfume_detail_screen.dart';

/// ATRA Core Value #4: Hyper-Local Gulf Climate Truth.
/// Compares European/cool-climate assumptions against real Gulf city longevity,
/// humidity traps, skin vs. fabric spray counts, and active maceration alerts.
class GulfClimateTruthScreen extends StatefulWidget {
  const GulfClimateTruthScreen({super.key});

  @override
  State<GulfClimateTruthScreen> createState() => _GulfClimateTruthScreenState();
}

class _GulfClimateTruthScreenState extends State<GulfClimateTruthScreen> {
  String _selectedCityId = 'jeddah';
  final List<({Perfume perfume, MacerationPlan plan})> _activeMacerations = [];
  bool _loadedMacerations = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedMacerations) {
      _loadedMacerations = true;
      _loadMacerations();
    }
  }

  Future<void> _loadMacerations() async {
    final controller = SillageScope.of(context);
    final found = <({Perfume perfume, MacerationPlan plan})>[];
    for (final p in controller.perfumes) {
      if (p.id == null) continue;
      final plan = await MacerationWishlistService.getMacerationForPerfume(p.id!);
      if (plan != null) {
        found.add((perfume: p, plan: plan));
      }
    }
    if (mounted) {
      setState(() {
        _activeMacerations
          ..clear()
          ..addAll(found);
      });
    }
  }

  GulfCityProfile _resolveActiveCity(SillageController controller) {
    if (_selectedCityId == 'live') {
      return GulfCityProfile.fromLiveWeather(
        tempC: controller.tempC,
        humidityPct: controller.humidityPct,
      );
    }
    return GulfCityProfile.byId(_selectedCityId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final isAr = controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);

    final activeCity = _resolveActiveCity(controller);
    final ranked = GulfClimateTruthEngine.rankWardrobe(
      wardrobe: controller.perfumes,
      city: activeCity,
    );

    final idealCount =
        ranked.where((r) => r.fit == GulfClimateFit.ideal).length;
    final trapCount =
        ranked.where((r) => r.fit == GulfClimateFit.heatTrap).length;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isAr
                ? 'الحقيقة المناخية لأجواء الخليج'
                : 'Gulf Climate Performance Truth',
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            // City Climate Selector Strip
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    avatar: Icon(
                      Icons.my_location_rounded,
                      size: 16,
                      color: _selectedCityId == 'live'
                          ? palette.accentText
                          : palette.secondaryText,
                    ),
                    label: Text(
                      isAr
                          ? 'طقس اليوم (${controller.tempC}°C)'
                          : 'Live (${controller.tempC}°C)',
                    ),
                    selected: _selectedCityId == 'live',
                    onSelected: (_) => setState(() => _selectedCityId = 'live'),
                  ),
                  const SizedBox(width: 8),
                  ...GulfCityProfile.presets.map((city) {
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(
                          '${city.localizedName(isAr)} ${city.tempC}°C',
                        ),
                        selected: _selectedCityId == city.id,
                        onSelected: (_) =>
                            setState(() => _selectedCityId = city.id),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Gulf Micro-Climate Physics Card
            LiquidGlassCard(
              ambientColor: palette.primaryAccent,
              isHighlighted: true,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.wb_sunny_outlined,
                        color: palette.accentText,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${activeCity.localizedName(isAr)} — ${activeCity.localizedTag(isAr)}',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: palette.accentText,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.chipSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.specularBorderStart),
                        ),
                        child: Text(
                          '${activeCity.tempC}°C • ${activeCity.humidityPct}%',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: palette.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activeCity.localizedPhysics(isAr),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.primaryText,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ClimateStatPill(
                          label: isAr ? 'مثالي لهذا الجو' : 'Ideal Fit',
                          value: '$idealCount',
                          color: palette.successColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ClimateStatPill(
                          label: isAr ? 'احذر ثقله بالحر' : 'Heat/Humid Trap',
                          value: '$trapCount',
                          color: palette.warningColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Active Maceration Alerts Strip
            if (_activeMacerations.isNotEmpty) ...[
              const SizedBox(height: 14),
              LiquidGlassCard(
                ambientColor: palette.successColor,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 18,
                          color: palette.accentText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isAr
                                ? 'تنبيهات التعتيق النشطة (${_activeMacerations.length})'
                                : 'Active Maceration Timers (${_activeMacerations.length})',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: palette.accentText,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._activeMacerations.map((entry) {
                      final p = entry.perfume;
                      final plan = entry.plan;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: InkWell(
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PerfumeDetailScreen(perfumeId: p.id!),
                              ),
                            );
                            await _loadMacerations();
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Row(
                            children: [
                              Icon(
                                plan.isReady
                                    ? Icons.verified_rounded
                                    : Icons.schedule_rounded,
                                size: 16,
                                color: plan.isReady
                                    ? palette.successColor
                                    : palette.accentText,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  plan.isReady
                                      ? (isAr
                                          ? '${p.localizedName(true)} — اكتمل التعتيق وجاهز لذروة الثبات!'
                                          : '${p.localizedName(false)} — Maceration complete & peak ready!')
                                      : (isAr
                                          ? '${p.localizedName(true)} — متبقي ${plan.remainingDays} يوماً للجاهزية'
                                          : '${p.localizedName(false)} — ${plan.remainingDays} days left'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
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

            const SizedBox(height: 18),

            Text(
              isAr
                  ? 'أداء خزانتك الحقيقي في ${activeCity.nameAr} (${ranked.length} زجاجة):'
                  : 'Your Wardrobe Reality in ${activeCity.nameEn} (${ranked.length} bottles):',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),

            if (ranked.isEmpty)
              LiquidGlassCard(
                padding: const EdgeInsets.all(20),
                child: Text(
                  isAr
                      ? 'أضف عطورك إلى الخزانة لنحسب لك أداءها الحقيقي في أجواء الخليج.'
                      : 'Add bottles to your wardrobe to calculate real Gulf climate performance.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              ...ranked.map((truth) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _BottleClimateTruthCard(
                    truth: truth,
                    isArabic: isAr,
                    onTap: truth.perfume.id == null
                        ? null
                        : () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PerfumeDetailScreen(
                                  perfumeId: truth.perfume.id!,
                                ),
                              ),
                            );
                            await _loadMacerations();
                          },
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _ClimateStatPill extends StatelessWidget {
  const _ClimateStatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _BottleClimateTruthCard extends StatelessWidget {
  const _BottleClimateTruthCard({
    required this.truth,
    required this.isArabic,
    this.onTap,
  });

  final GulfBottleTruth truth;
  final bool isArabic;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final p = truth.perfume;

    final Color fitColor;
    switch (truth.fit) {
      case GulfClimateFit.ideal:
        fitColor = palette.successColor;
      case GulfClimateFit.manageable:
        fitColor = palette.primaryAccent;
      case GulfClimateFit.heatTrap:
        fitColor = palette.warningColor;
    }

    final dosageText = p.concentration.isOil
        ? (isArabic
            ? '${truth.skinSprays} مسحة على النبض'
            : '${truth.skinSprays} pulse dabs')
        : (isArabic
            ? '${truth.skinSprays} بشرة + ${truth.fabricSprays} ملابس'
            : '${truth.skinSprays} skin + ${truth.fabricSprays} fabric');

    return LiquidGlassCard(
      ambientColor: Color(p.liquidColorHex),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PerfumeBottleWidget(
                fillRatio: p.remainingRatio,
                liquidColor: Color(p.liquidColorHex),
                concentration: p.concentration,
                width: 34,
                height: 50,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.localizedName(isArabic),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${p.localizedBrand(isArabic)} • ${p.concentration.localizedShort(isArabic)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isArabic
                          ? truth.projectionLabelAr
                          : truth.projectionLabelEn,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: fitColor,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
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
          const SizedBox(height: 12),

          // Side-by-side European vs Real Gulf Longevity Bar
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: palette.glassSurfaceStrong,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.specularBorderEnd),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _HourMetric(
                    title: isArabic ? 'تقييم أوروبي' : 'Euro Rating',
                    value: isArabic
                        ? '${truth.europeanRatedHours} س'
                        : '${truth.europeanRatedHours}h',
                    color: palette.secondaryText,
                  ),
                ),
                Expanded(
                  child: _HourMetric(
                    title: isArabic ? 'ثبات البشرة' : 'Gulf Skin',
                    value: isArabic
                        ? '${truth.gulfSkinHours} س'
                        : '${truth.gulfSkinHours}h',
                    color: fitColor,
                  ),
                ),
                Expanded(
                  child: _HourMetric(
                    title: isArabic ? 'ثبات الملابس' : 'On Fabric',
                    value: isArabic
                        ? '${truth.gulfFabricHours} س'
                        : '${truth.gulfFabricHours}h',
                    color: palette.accentText,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.opacity_rounded,
                size: 15,
                color: palette.accentText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isArabic
                      ? 'الرش المقترح: $dosageText'
                      : 'Recommended Dosage: $dosageText',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isArabic ? truth.proTipAr : truth.proTipEn,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  height: 1.45,
                ),
          ),
        ],
      ),
    );
  }
}

class _HourMetric extends StatelessWidget {
  const _HourMetric({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}
