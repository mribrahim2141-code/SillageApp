import 'package:flutter/material.dart';

import '../../data/services/gulf_niche_catalog_service.dart';
import '../theme/sillage_theme.dart';
import 'liquid_glass_card.dart';

/// Instant offline search sheet over ATRA's 75 Gulf & Niche fragrance catalog.
class CatalogQuickPickSheet extends StatefulWidget {
  const CatalogQuickPickSheet({
    super.key,
    required this.isArabic,
    this.initialQuery = '',
    this.initialGulfOnly = false,
  });

  final bool isArabic;
  final String initialQuery;
  final bool initialGulfOnly;

  static Future<CatalogFragrance?> show(
    BuildContext context, {
    required bool isArabic,
    String initialQuery = '',
    bool initialGulfOnly = false,
  }) {
    return showModalBottomSheet<CatalogFragrance>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CatalogQuickPickSheet(
        isArabic: isArabic,
        initialQuery: initialQuery,
        initialGulfOnly: initialGulfOnly,
      ),
    );
  }

  @override
  State<CatalogQuickPickSheet> createState() => _CatalogQuickPickSheetState();
}

class _CatalogQuickPickSheetState extends State<CatalogQuickPickSheet> {
  late final TextEditingController _searchController;
  late bool _gulfOnly;
  String? _genderFilter;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _gulfOnly = widget.initialGulfOnly;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final palette = SillageTheme.paletteOf(context);
    final results = GulfNicheCatalogService.searchCatalog(
      _searchController.text,
      gulfOnly: _gulfOnly,
      genderFilter: _genderFilter,
    );

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.55,
        builder: (context, scrollController) {
          return SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.secondaryText.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: palette.accentText,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'مكتبة عَطْرَا الجاهزة (${GulfNicheCatalogService.entries.length} عطراً)'
                              : 'ATRA Quick Library (${GulfNicheCatalogService.entries.length} Scents)',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: isAr
                          ? 'ابحث باسم العطر، الدار، أو النوتة (مثال: ريف 33، عود، ناكسوس)...'
                          : 'Search fragrance, house, or note (e.g. Reef 33, Naxos)...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.clear_rounded),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text(isAr ? 'دور خليجية فقط' : 'Gulf Houses'),
                        selected: _gulfOnly,
                        onSelected: (v) => setState(() => _gulfOnly = v),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(isAr ? 'الكل' : 'All'),
                        selected: _genderFilter == null,
                        onSelected: (_) => setState(() => _genderFilter = null),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(isAr ? 'رجالي' : 'Men'),
                        selected: _genderFilter == 'men',
                        onSelected: (_) => setState(() => _genderFilter = 'men'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(isAr ? 'نسائي' : 'Women'),
                        selected: _genderFilter == 'women',
                        onSelected: (_) =>
                            setState(() => _genderFilter = 'women'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(isAr ? 'يونيسكس' : 'Unisex'),
                        selected: _genderFilter == 'unisex',
                        onSelected: (_) =>
                            setState(() => _genderFilter = 'unisex'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: results.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              isAr
                                  ? 'لا توجد نتائج مطابقة في المكتبة المحلية.'
                                  : 'No matching fragrances found in the offline catalog.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: palette.secondaryText),
                            ),
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                          itemCount: results.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = results[index];
                            final accent = Color(item.liquidColorHex);
                            return LiquidGlassCard(
                              ambientColor: accent,
                              padding: const EdgeInsets.all(14),
                              onTap: () => Navigator.of(context).pop(item),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: accent.withValues(alpha: 0.24),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.8),
                                      ),
                                    ),
                                    child: Icon(
                                      item.concentrationCode == 'Oil'
                                          ? Icons.water_drop_rounded
                                          : Icons.local_florist_outlined,
                                      size: 20,
                                      color: palette.accentText,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.localizedName(isAr),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.localizedBrand(isAr)} • ${item.concentrationCode} • ${item.defaultSizeMl} ml',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${item.topNotes.take(2).join(', ')} • ${item.baseNotes.take(2).join(', ')}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: palette.accentText,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.chipSurface,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      item.localizedGender(isAr),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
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
      ),
    );
  }
}
