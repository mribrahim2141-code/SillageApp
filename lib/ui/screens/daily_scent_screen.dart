import 'package:flutter/material.dart';

import '../../data/services/weather_service.dart';
import '../../domain/entities/enums.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/perfume_bottle_painter.dart';
import 'gulf_ritual_screen.dart';
import 'mood_fit_screen.dart';
import 'perfume_detail_screen.dart';
import 'wear_calendar_screen.dart';

/// Screen 3: Daily Scent & Weather Advisor (توصية اليوم)
/// Gulf Ritual Lab + Wear Calendar + Mood & Fit Check + Live Open-Meteo weather sync ->
/// Ranks Top 3 Single Perfumes + Top 2 Layering Combos.
class DailyScentScreen extends StatefulWidget {
  const DailyScentScreen({super.key});

  @override
  State<DailyScentScreen> createState() => _DailyScentScreenState();
}

class _DailyScentScreenState extends State<DailyScentScreen> {
  WeatherCity _selectedCity = WeatherService.cities.first;
  bool _isFetchingWeather = false;
  String? _weatherStatusMessage;
  bool _weatherFetchSuccess = false;
  bool _didAutoFetch = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didAutoFetch) {
      _didAutoFetch = true;
      final controller = SillageScope.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _syncLiveWeather(controller, controller.strings.isArabic);
        }
      });
    }
  }

  Future<void> _syncLiveWeather(
    SillageController controller,
    bool isArabic,
  ) async {
    if (_isFetchingWeather) return;
    setState(() {
      _isFetchingWeather = true;
    });

    final data = await WeatherService.fetchCurrentWeather(_selectedCity);
    if (!mounted) return;

    if (data != null) {
      final safeTemp = data.temperatureC.clamp(5, 48);
      final safeHumidity = data.humidityPct.clamp(10, 95);
      controller.updateClimate(
        tempC: safeTemp,
        humidityPct: safeHumidity,
      );
      setState(() {
        _isFetchingWeather = false;
        _weatherFetchSuccess = true;
        _weatherStatusMessage = isArabic
            ? 'طقس ${data.cityNameAr} المباشر: ${data.temperatureC}°C • رطوبة ${data.humidityPct}%'
            : 'Live ${data.cityNameEn}: ${data.temperatureC}°C • ${data.humidityPct}% humidity';
      });
    } else {
      setState(() {
        _isFetchingWeather = false;
        _weatherFetchSuccess = false;
        _weatherStatusMessage = isArabic
            ? 'تعذّر تحديث الطقس الحي — يمكنك الضبط يدوياً أدناه'
            : 'Live weather unavailable — adjust manually below';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);

    final topSingles = controller.dailySingleRecommendations;
    final topLayerings = controller.dailyLayeringRecommendations;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        Semantics(
          header: true,
          child: Text(
            strings.dailyScentTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 12),

        // Quick-Access Luxury Modules Row (Gulf Ritual Lab + Wear Calendar)
        Row(
          children: [
            Expanded(
              child: LiquidGlassCard(
                ambientColor: const Color(0xFF6B3E17),
                padding: const EdgeInsets.all(14),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GulfRitualScreen(),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.primaryAccent.withValues(alpha: 0.18),
                        border: Border.all(
                          color: palette.primaryAccent.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 20,
                        color: palette.accentText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      strings.isArabic ? 'التطيّب الخليجي' : 'Gulf Ritual Lab',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: palette.accentText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.isArabic
                          ? 'دهن العود والبخور والتولة'
                          : 'Oud, Bakhoor & Tola',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LiquidGlassCard(
                ambientColor: const Color(0xFFD4AF37),
                padding: const EdgeInsets.all(14),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WearCalendarScreen(),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.primaryAccent.withValues(alpha: 0.18),
                        border: Border.all(
                          color: palette.primaryAccent.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Icon(
                        Icons.calendar_month_rounded,
                        size: 20,
                        color: palette.accentText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      strings.isArabic ? 'تقويم الاستخدام' : 'Wear Calendar',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: palette.accentText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.isArabic
                          ? 'سجل التطيّب والإحصائيات'
                          : 'Daily logs & top scents',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Mood & Fit Check Banner (Phase 3)
        LiquidGlassCard(
          ambientColor: const Color(0xFF3C5388),
          padding: const EdgeInsets.all(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MoodFitScreen(),
              ),
            );
          },
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.primaryAccent.withValues(alpha: 0.18),
                  border: Border.all(
                    color: palette.primaryAccent.withValues(alpha: 0.5),
                  ),
                ),
                child: Icon(
                  Icons.checkroom_rounded,
                  size: 20,
                  color: palette.accentText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.isArabic
                          ? 'مستشار الإطلالة والمزاج'
                          : 'Mood & Fit Check',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: palette.accentText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.isArabic
                          ? 'اختر لبسك ومزاجك لترشيح العطر وطريقة الرش الأنسب'
                          : 'Match your outfit & aura to the ideal scent and spray map',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: palette.accentText,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Weather & Occasion Input Card
        LiquidGlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Live Weather Sync Row
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: palette.accentText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<WeatherCity>(
                        value: _selectedCity,
                        isDense: true,
                        dropdownColor: palette.isDark
                            ? const Color(0xFF16161D)
                            : const Color(0xFFF7F4EE),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                        items: WeatherService.cities.map((city) {
                          return DropdownMenuItem<WeatherCity>(
                            value: city,
                            child: Text(
                              strings.isArabic ? city.nameAr : city.nameEn,
                            ),
                          );
                        }).toList(growable: false),
                        onChanged: (city) {
                          if (city != null) {
                            setState(() => _selectedCity = city);
                            _syncLiveWeather(controller, strings.isArabic);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _isFetchingWeather
                        ? null
                        : () => _syncLiveWeather(controller, strings.isArabic),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      side: BorderSide(
                        color: palette.primaryAccent.withValues(alpha: 0.6),
                      ),
                    ),
                    icon: _isFetchingWeather
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: palette.accentText,
                            ),
                          )
                        : Icon(
                            Icons.sync_rounded,
                            size: 16,
                            color: palette.accentText,
                          ),
                    label: Text(
                      strings.isArabic ? 'طقس حي' : 'Live Sync',
                      style: TextStyle(
                        color: palette.accentText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (_weatherStatusMessage != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: (_weatherFetchSuccess
                            ? palette.primaryAccent
                            : palette.secondaryText)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _weatherFetchSuccess
                            ? Icons.cloud_done_outlined
                            : Icons.cloud_off_outlined,
                        size: 16,
                        color: _weatherFetchSuccess
                            ? palette.accentText
                            : palette.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _weatherStatusMessage!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(
                  strings.climatePresets,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: palette.accentText,
                      ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ClimatePreset.defaults.map((preset) {
                    final selected = controller.tempC == preset.tempC &&
                        controller.humidityPct == preset.humidityPct;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(
                          '${preset.localizedName(strings.isArabic)} (${preset.tempC}°C)',
                        ),
                        selected: selected,
                        onSelected: (_) => controller.applyClimatePreset(preset),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ),
              const SizedBox(height: 16),

              // Temperature Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.thermostat_rounded,
                        size: 18,
                        color: palette.accentText,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        strings.temperatureLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  Text(
                    '${controller.tempC}°C',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: palette.accentText,
                          fontWeight: FontWeight.w700,
                        ),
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

              // Humidity Slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 18,
                        color: palette.accentText,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        strings.humidityLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  Text(
                    '${controller.humidityPct}%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: palette.accentText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              Semantics(
                label: '${strings.humidityLabel}: ${controller.humidityPct}%',
                child: Slider(
                  value: controller.humidityPct.toDouble(),
                  min: 10,
                  max: 95,
                  divisions: 17,
                  label: '${controller.humidityPct}%',
                  onChanged: (v) =>
                      controller.updateClimate(humidityPct: v.round()),
                ),
              ),

              const SizedBox(height: 10),
              Text(
                strings.occasionLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ScentOccasion.values.map((occ) {
                  return ChoiceChip(
                    label: Text(occ.localizedLabel(strings.isArabic)),
                    selected: controller.occasion == occ,
                    onSelected: (_) => controller.updateClimate(occasion: occ),
                  );
                }).toList(growable: false),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Top 3 Single Perfumes Section
        Semantics(
          header: true,
          child: Text(
            strings.topSinglePerfumes,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(topSingles.length, (index) {
          final rec = topSingles[index];
          final p = rec.perfume;
          final name = p.localizedName(strings.isArabic);
          final brand = p.localizedBrand(strings.isArabic);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LiquidGlassCard(
              ambientColor: Color(p.liquidColorHex),
              padding: const EdgeInsets.all(14),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PerfumeDetailScreen(perfumeId: p.id!),
                  ),
                );
              },
              semanticLabel:
                  '#${index + 1} $name, $brand — ${strings.matchLabel} ${rec.matchScore}%',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.primaryAccent.withValues(
                        alpha: palette.isDark ? 0.22 : 0.16,
                      ),
                      border: Border.all(color: palette.primaryAccent),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: palette.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  PerfumeBottleWidget(
                    fillRatio: p.remainingRatio,
                    liquidColor: Color(p.liquidColorHex),
                    concentration: p.concentration,
                    width: 38,
                    height: 56,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.primaryAccent.withValues(
                                  alpha: palette.isDark ? 0.2 : 0.14,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${rec.matchScore}%',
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
                        const SizedBox(height: 2),
                        Text(
                          '$brand • ${p.concentration.localizedShort(strings.isArabic)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rec.localizedReason(strings.isArabic),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: palette.primaryText,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 14),

        // Top 2 Layering Combos Section
        Semantics(
          header: true,
          child: Text(
            strings.topLayeringPairs,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        ...topLayerings.map((combo) {
          final base = combo.result.basePerfume;
          final top = combo.result.topPerfume;
          final title =
              '${base.localizedName(strings.isArabic)} + ${top.localizedName(strings.isArabic)}';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LiquidGlassCard(
              ambientColor: Color(base.liquidColorHex),
              padding: const EdgeInsets.all(16),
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
                          color: palette.primaryAccent.withValues(
                            alpha: palette.isDark ? 0.22 : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: palette.primaryAccent.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          combo.isFromSavedRecipe
                              ? strings.savedBadge
                              : strings.aiPickBadge,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: palette.accentText),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${strings.matchLabel} ${combo.occasionAdjustedScore}%',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: palette.accentText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    combo.localizedReason(strings.isArabic),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.primaryText,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (base.id != null && top.id != null) {
                          controller.openPairInLab(base.id!, top.id!);
                        }
                      },
                      icon: const Icon(Icons.science_outlined, size: 18),
                      label: Text(strings.openInLab),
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
}
