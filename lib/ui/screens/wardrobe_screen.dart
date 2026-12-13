import 'package:flutter/material.dart';

import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/add_perfume_sheet.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/perfume_bottle_painter.dart';
import 'perfume_detail_screen.dart';

/// Screen 1: Wardrobe (خزانتي) — 2-column Liquid Glass grid, family filters & add modal.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    final perfumes = controller.filteredPerfumes;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    // Scale grid card height gracefully for large accessibility text scales.
    final cardExtent = (256.0 * textScale.clamp(1.0, 1.85));

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  strings.appTitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(color: palette.accentText),
                                ),
                              ),
                              Text(
                                strings.wardrobeTitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: palette.secondaryText),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Summary Metrics Glass Card
                    LiquidGlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MetricTile(
                              icon: Icons.inventory_2_outlined,
                              value: '${controller.totalBottles}',
                              label: strings.totalBottles,
                            ),
                          ),
                          _VerticalGlassDivider(color: palette.specularBorderEnd),
                          Expanded(
                            child: _MetricTile(
                              icon: Icons.water_drop_outlined,
                              value:
                                  '${controller.totalRemainingMl.toStringAsFixed(0)} ${strings.mlUnit}',
                              label: strings.totalRemainingMl,
                            ),
                          ),
                          _VerticalGlassDivider(color: palette.specularBorderEnd),
                          Expanded(
                            child: _MetricTile(
                              icon: Icons.warning_amber_rounded,
                              value: '${controller.lowStockCount}',
                              label: strings.lowStockCount,
                              highlightWarning: controller.lowStockCount > 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Search Bar
                    TextField(
                      controller: _searchController,
                      onChanged: controller.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: strings.searchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: controller.searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: strings.cancel,
                                onPressed: () {
                                  _searchController.clear();
                                  controller.setSearchQuery('');
                                },
                                icon: const Icon(Icons.clear_rounded),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Olfactory Family Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: Text(strings.filterAll),
                            selected: controller.selectedFamily == null &&
                                !controller.favoritesOnly,
                            onSelected: (_) {
                              controller.setSelectedFamily(null);
                              controller.setFavoritesOnly(false);
                            },
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            avatar: const Icon(Icons.favorite_rounded, size: 16),
                            label: Text(strings.filterFavorites),
                            selected: controller.favoritesOnly,
                            onSelected: (v) => controller.setFavoritesOnly(v),
                          ),
                          ...OlfactoryFamily.values.map((family) {
                            return Padding(
                              padding: const EdgeInsetsDirectional.only(start: 8),
                              child: FilterChip(
                                label: Text(
                                  family.localizedLabel(strings.isArabic),
                                ),
                                selected: controller.selectedFamily == family,
                                onSelected: (selected) =>
                                    controller.setSelectedFamily(
                                  selected ? family : null,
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
            ),

            if (perfumes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      strings.noPerfumesMatch,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: palette.secondaryText),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 128),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: cardExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final perfume = perfumes[index];
                      return _PerfumeGridCard(
                        perfume: perfume,
                        onOpenDetail: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  PerfumeDetailScreen(perfumeId: perfume.id!),
                            ),
                          );
                        },
                        onToggleFavorite: () =>
                            controller.toggleFavorite(perfume.id!),
                      );
                    },
                    childCount: perfumes.length,
                  ),
                ),
              ),
          ],
        ),

        // Floating Action Button (+) placed cleanly above the floating glass nav bar
        PositionedDirectional(
          end: 20,
          bottom: 94,
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(2.0),
            child: Semantics(
              button: true,
              label: strings.addPerfume,
              child: FloatingActionButton.extended(
                heroTag: 'add_perfume_fab',
                backgroundColor: palette.accentButtonFill,
                foregroundColor: palette.onAccentButton,
                onPressed: () => _openAddPerfumeSheet(context, controller),
                icon: const Icon(Icons.add_rounded),
                label: Text(strings.addPerfume),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openAddPerfumeSheet(
    BuildContext context,
    SillageController controller,
  ) async {
    final added = await showModalBottomSheet<Perfume>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddPerfumeSheet(),
    );
    if (added != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(controller.strings.perfumeAddedMessage)),
      );
    }
  }
}

class _PerfumeGridCard extends StatelessWidget {
  const _PerfumeGridCard({
    required this.perfume,
    required this.onOpenDetail,
    required this.onToggleFavorite,
  });

  final Perfume perfume;
  final VoidCallback onOpenDetail;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    final liquidColor = Color(perfume.liquidColorHex);
    final name = perfume.localizedName(strings.isArabic);
    final brand = perfume.localizedBrand(strings.isArabic);

    return LiquidGlassCard(
      ambientColor: liquidColor,
      padding: const EdgeInsets.all(12),
      onTap: onOpenDetail,
      semanticLabel:
          '$name, $brand, ${perfume.concentration.localizedShort(strings.isArabic)}, ${perfume.remainingPercent}%${perfume.isLowStock ? ', ${strings.lowStockLabel}' : ''}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top row: Concentration badge + Accessible 48x48 favorite button
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.chipSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: palette.specularBorderStart,
                  ),
                ),
                child: Text(
                  perfume.concentration.localizedShort(strings.isArabic),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: perfume.isFavorite
                      ? strings.favoriteRemove
                      : strings.favoriteAdd,
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    perfume.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                    color: perfume.isFavorite
                        ? palette.primaryAccent
                        : palette.secondaryText,
                  ),
                ),
              ),
            ],
          ),

          // Stylized Bottle Silhouette
          Expanded(
            child: Center(
              child: PerfumeBottleWidget(
                fillRatio: perfume.remainingRatio,
                liquidColor: liquidColor,
                concentration: perfume.concentration,
                width: 58,
                height: 86,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Brand & Fragrance Name
          Text(
            brand,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: palette.secondaryText,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  height: 1.2,
                ),
          ),
          const SizedBox(height: 6),

          // Remaining volume + Low-Stock indicator (Icon + Text, never color-only)
          Row(
            children: [
              if (perfume.isLowStock) ...[
                Icon(
                  Icons.warning_amber_rounded,
                  size: 14,
                  color: palette.warningColor,
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  perfume.isLowStock
                      ? '${strings.lowStockLabel} • ${perfume.remainingPercent}%'
                      : '${perfume.remainingMl.toStringAsFixed(0)}/${perfume.bottleSizeMl} ${strings.mlUnit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: perfume.isLowStock
                            ? palette.warningColor
                            : palette.accentText,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
    this.highlightWarning = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool highlightWarning;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final accent = highlightWarning ? palette.warningColor : palette.accentText;
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: highlightWarning
                      ? palette.warningColor
                      : palette.primaryText,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _VerticalGlassDivider extends StatelessWidget {
  const _VerticalGlassDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 1,
        height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        color: color,
      ),
    );
  }
}
