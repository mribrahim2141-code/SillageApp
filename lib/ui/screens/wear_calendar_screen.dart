import 'package:flutter/material.dart';

import '../../data/services/wear_calendar_service.dart';
import '../../domain/entities/perfume.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/liquid_glass_card.dart';

/// Interactive Monthly Wear Calendar & Consumption Analytics (تقويم الاستخدام اليومي)
class WearCalendarScreen extends StatefulWidget {
  const WearCalendarScreen({super.key});

  @override
  State<WearCalendarScreen> createState() => _WearCalendarScreenState();
}

class _WearCalendarScreenState extends State<WearCalendarScreen> {
  List<WearLogEntry> _entries = [];
  bool _isLoading = true;
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  static const List<String> _monthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final loaded = await WearCalendarService.loadAll();
    if (mounted) {
      setState(() {
        _entries = loaded;
        _isLoading = false;
      });
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
    });
  }

  Future<void> _openLogSheet(SillageController controller, bool isAr) async {
    final wardrobePerfumes = controller.dailySingleRecommendations
        .map((r) => r.perfume)
        .toList(growable: false);

    Perfume? selectedPerfume =
        wardrobePerfumes.isNotEmpty ? wardrobePerfumes.first : null;
    final customNameController = TextEditingController();
    final noteController = TextEditingController();
    int sprays = 3;
    bool useCustomName = wardrobePerfumes.isEmpty;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141419),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isAr
                          ? 'تسجيل عطر يوم ${WearCalendarService.formatDateKey(_selectedDate)}'
                          : 'Log Scent for ${WearCalendarService.formatDateKey(_selectedDate)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFF5F2EB),
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (wardrobePerfumes.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isAr ? 'اختر من خزانتك:' : 'Pick from wardrobe:',
                            style: const TextStyle(
                              color: Color(0xFFD4AF37),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                useCustomName = !useCustomName;
                              });
                            },
                            child: Text(
                              useCustomName
                                  ? (isAr ? 'اختيار من الخزانة' : 'Use Wardrobe')
                                  : (isAr ? 'كتابة اسم يدوي' : 'Custom Name'),
                              style: const TextStyle(color: Color(0xFFD4AF37)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                    if (!useCustomName && wardrobePerfumes.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: wardrobePerfumes.map((p) {
                          final active = selectedPerfume?.id == p.id;
                          return ChoiceChip(
                            label: Text(p.localizedName(isAr)),
                            selected: active,
                            selectedColor: const Color(0xFFD4AF37),
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.08),
                            labelStyle: TextStyle(
                              color: active
                                  ? const Color(0xFF0A0A0D)
                                  : const Color(0xFFF5F2EB),
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) {
                              setSheetState(() => selectedPerfume = p);
                            },
                          );
                        }).toList(growable: false),
                      )
                    else
                      TextField(
                        controller: customNameController,
                        style: const TextStyle(color: Color(0xFFF5F2EB)),
                        decoration: InputDecoration(
                          labelText: isAr
                              ? 'اسم العطر أو الخلطة'
                              : 'Perfume or Layering Name',
                          labelStyle:
                              const TextStyle(color: Color(0xFFA39E93)),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isAr ? 'عدد الرشات:' : 'Sprays Applied:',
                          style: const TextStyle(
                            color: Color(0xFFF5F2EB),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          isAr ? '$sprays رشات' : '$sprays sprays',
                          style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: sprays.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      activeColor: const Color(0xFFD4AF37),
                      onChanged: (v) => setSheetState(() => sprays = v.round()),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      style: const TextStyle(color: Color(0xFFF5F2EB)),
                      decoration: InputDecoration(
                        labelText: isAr
                            ? 'ملاحظة أو مناسبة (اختياري)'
                            : 'Occasion or note (optional)',
                        labelStyle: const TextStyle(color: Color(0xFFA39E93)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.06),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () async {
                        final custom = customNameController.text.trim();
                        if (useCustomName && custom.isEmpty) return;
                        if (!useCustomName && selectedPerfume == null) return;

                        final entry = WearLogEntry(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          dateKey:
                              WearCalendarService.formatDateKey(_selectedDate),
                          perfumeId: useCustomName ? null : selectedPerfume?.id,
                          nameAr: useCustomName
                              ? custom
                              : selectedPerfume!.localizedName(true),
                          nameEn: useCustomName
                              ? custom
                              : selectedPerfume!.localizedName(false),
                          brandAr: useCustomName
                              ? 'توليفة خاصة'
                              : selectedPerfume!.localizedBrand(true),
                          brandEn: useCustomName
                              ? 'Custom Blend'
                              : selectedPerfume!.localizedBrand(false),
                          colorHex: useCustomName
                              ? 0xFFD4AF37
                              : selectedPerfume!.liquidColorHex,
                          sprays: sprays,
                          note: noteController.text.trim(),
                        );

                        final updated =
                            await WearCalendarService.addEntry(entry);
                        if (mounted) {
                          setState(() => _entries = updated);
                        }
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop(true);
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: const Color(0xFF0A0A0D),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        isAr ? 'حفظ في التقويم' : 'Save to Calendar',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    customNameController.dispose();
    noteController.dispose();

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAr
                ? 'تم تسجيل عطر اليوم في التقويم'
                : 'Scent logged to your calendar',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final isAr = controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);
    final stats = WearCalendarService.computeStats(_entries, _focusedMonth);

    // Group entries by dateKey for fast calendar rendering
    final Map<String, List<WearLogEntry>> byDate = {};
    for (final e in _entries) {
      byDate.putIfAbsent(e.dateKey, () => []).add(e);
    }

    final selectedKey = WearCalendarService.formatDateKey(_selectedDate);
    final selectedDayLogs = byDate[selectedKey] ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAr ? 'تقويم الاستخدام اليومي' : 'Daily Wear Calendar',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
              children: [
                // Top Analytics Summary Card
                LiquidGlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          value: '${stats.totalWears}',
                          label: isAr ? 'إجمالي التطيّب' : 'Total Wears',
                          accent: palette.accentText,
                        ),
                      ),
                      Expanded(
                        child: _StatTile(
                          value: '${stats.monthActiveDays}',
                          label: isAr ? 'أيام هذا الشهر' : 'Days This Month',
                          accent: palette.accentText,
                        ),
                      ),
                      Expanded(
                        child: _StatTile(
                          value: '${stats.currentStreak}',
                          label: isAr ? 'أيام متتالية' : 'Day Streak',
                          accent: palette.accentText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Interactive Monthly Calendar Card
                LiquidGlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _changeMonth(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                            color: palette.accentText,
                          ),
                          Text(
                            isAr
                                ? '${_monthsAr[_focusedMonth.month - 1]} ${_focusedMonth.year}'
                                : '${_monthsEn[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: palette.accentText,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          IconButton(
                            onPressed: () => _changeMonth(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                            color: palette.accentText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildWeekdayHeaders(isAr, palette),
                      const SizedBox(height: 8),
                      _buildCalendarGrid(byDate, palette),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Selected Date Header + Log Button
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isAr ? 'سجل يوم $selectedKey' : 'Logs for $selectedKey',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openLogSheet(controller, isAr),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.primaryAccent,
                        foregroundColor: const Color(0xFF0A0A0D),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        isAr ? 'سجّل عطر اليوم' : 'Log Scent',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                if (selectedDayLogs.isEmpty)
                  LiquidGlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      isAr
                          ? 'لم تسجّل أي عطر في هذا اليوم بعد. اضغط "سجّل عطر اليوم" لتوثيق اختيارك.'
                          : 'No scent logged for this date yet. Tap "Log Scent" to record your choice.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                else
                  ...selectedDayLogs.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LiquidGlassCard(
                        ambientColor: Color(entry.colorHex),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Color(entry.colorHex),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isAr ? entry.nameAr : entry.nameEn,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isAr
                                        ? '${entry.brandAr} • ${entry.sprays} رشات'
                                        : '${entry.brandEn} • ${entry.sprays} sprays',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  if (entry.note.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      entry.note,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: palette.accentText,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: isAr ? 'حذف' : 'Delete',
                              onPressed: () async {
                                final updated =
                                    await WearCalendarService.deleteEntry(
                                  entry.id,
                                );
                                if (mounted) {
                                  setState(() => _entries = updated);
                                }
                              },
                              icon: const Icon(Icons.delete_outline_rounded),
                              color: palette.secondaryText,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                // Most Worn Fragrances Ranking
                if (stats.topRanking.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    isAr
                        ? 'أكثر عطورك استخداماً'
                        : 'Most Worn Signature Scents',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  LiquidGlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: stats.topRanking.map((item) {
                        final maxCount = stats.topRanking.first.wearCount;
                        final ratio =
                            maxCount > 0 ? item.wearCount / maxCount : 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      isAr ? item.nameAr : item.nameEn,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  Text(
                                    isAr
                                        ? '${item.wearCount} مرات (${item.totalSprays} رشة)'
                                        : '${item.wearCount}x (${item.totalSprays} sprays)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: palette.accentText),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 7,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.08),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(item.colorHex),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(growable: false),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildWeekdayHeaders(bool isAr, dynamic palette) {
    final labels = isAr
        ? const ['أحد', 'اثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت']
        : const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Row(
      children: labels
          .map(
            (d) => Expanded(
              child: Text(
                d,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.secondaryText,
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }

  Widget _buildCalendarGrid(
    Map<String, List<WearLogEntry>> byDate,
    dynamic palette,
  ) {
    final firstWeekday = _focusedMonth.weekday % 7; // Sunday = 0
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final totalCells = firstWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final now = DateTime.now();
    final todayKey = WearCalendarService.formatDateKey(now);
    final selectedKey = WearCalendarService.formatDateKey(_selectedDate);

    return Column(
      children: List.generate(rows, (rowIndex) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: List.generate(7, (colIndex) {
              final cellIndex = rowIndex * 7 + colIndex;
              final dayNum = cellIndex - firstWeekday + 1;
              if (dayNum < 1 || dayNum > daysInMonth) {
                return const Expanded(child: SizedBox(height: 44));
              }

              final cellDate =
                  DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
              final cellKey = WearCalendarService.formatDateKey(cellDate);
              final dayLogs = byDate[cellKey] ?? const [];
              final isSelected = cellKey == selectedKey;
              final isToday = cellKey == todayKey;

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDate = cellDate),
                  child: Container(
                    height: 44,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? palette.primaryAccent.withValues(alpha: 0.26)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? palette.primaryAccent
                            : isToday
                                ? palette.primaryAccent.withValues(alpha: 0.5)
                                : Colors.transparent,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNum',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? palette.accentText
                                : palette.primaryText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (dayLogs.isNotEmpty)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: dayLogs.take(3).map((e) {
                              return Container(
                                width: 6,
                                height: 6,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(e.colorHex),
                                ),
                              );
                            }).toList(growable: false),
                          )
                        else
                          const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;

  const _StatTile({
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
