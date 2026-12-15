import 'package:flutter/material.dart';

import '../../data/services/maceration_wishlist_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/add_perfume_sheet.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/perfume_bottle_painter.dart';
import '../widgets/wishlist_sheet.dart';
import 'gulf_climate_truth_screen.dart';
import 'perfume_detail_screen.dart';
import 'privacy_vault_screen.dart';
import 'wallet_guard_screen.dart';

/// Screen 1: Wardrobe (خزانتي) — ATRA (عَطْرَا) Liquid Glass grid,
/// Smart Wallet Protection ("هل أشتريه؟"), Gulf Climate Truth ("أجواء الخليج"),
/// One-Tap Quick Wear, Wishlist & Gift Guide, Encrypted Privacy Vault,
/// family filters & add modal.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final _searchController = TextEditingController();
  bool _isLoggingQuickWear = false;
  int _quickCandidateOffset = 0;
  int _wishlistCount = 0;

  @override
  void initState() {
    super.initState();
    _refreshWishlistCount();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshWishlistCount() async {
    final items = await MacerationWishlistService.getWishlist();
    if (mounted) {
      setState(() => _wishlistCount = items.length);
    }
  }

  Future<void> _openWishlist(
    BuildContext context,
    SillageController controller,
  ) async {
    await WishlistSheet.show(context, controller: controller);
    await _refreshWishlistCount();
  }

  Future<void> _openPrivacyVault(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PrivacyVaultScreen(),
      ),
    );
    await _refreshWishlistCount();
  }

  Future<void> _openWalletGuard(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const WalletGuardScreen(),
      ),
    );
    await _refreshWishlistCount();
  }

  Future<void> _openGulfClimateTruth(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GulfClimateTruthScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    final perfumes = controller.filteredPerfumes;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final candidates = controller.dailySingleRecommendations.isNotEmpty
        ? controller.dailySingleRecommendations
            .map((r) => r.perfume)
            .toList(growable: false)
        : (controller.quickWearCandidate != null
            ? <Perfume>[controller.quickWearCandidate!]
            : const <Perfume>[]);
    final Perfume? quickCandidate = candidates.isNotEmpty
        ? candidates[_quickCandidateOffset % candidates.length]
        : null;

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
                    // ATRA (عَطْرَا) Signature Editorial Header + Vault & Wishlist
                    _AtraBrandHeader(
                      isArabic: strings.isArabic,
                      wishlistCount: _wishlistCount,
                      onOpenWishlist: () => _openWishlist(context, controller),
                      onOpenPrivacyVault: () => _openPrivacyVault(context),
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
                          _VerticalGlassDivider(
                            color: palette.specularBorderEnd,
                          ),
                          Expanded(
                            child: _MetricTile(
                              icon: Icons.water_drop_outlined,
                              value:
                                  '${controller.totalRemainingMl.toStringAsFixed(0)} ${strings.mlUnit}',
                              label: strings.totalRemainingMl,
                            ),
                          ),
                          _VerticalGlassDivider(
                            color: palette.specularBorderEnd,
                          ),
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

                    const SizedBox(height: 12),

                    // Core Values #1 & #4 Quick Action Row (Wallet Guard + Gulf Climate Truth)
                    Row(
                      children: [
                        Expanded(
                          child: LiquidGlassCard(
                            ambientColor: palette.primaryAccent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            onTap: () => _openWalletGuard(context),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.shield_outlined,
                                  color: palette.accentText,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.isArabic
                                            ? 'هل أشتريه؟'
                                            : 'Buy Check',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: palette.accentText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        strings.isArabic
                                            ? 'منع التكرار'
                                            : 'Wallet Guard',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LiquidGlassCard(
                            ambientColor: const Color(0xFF39A7B8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            onTap: () => _openGulfClimateTruth(context),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.wb_sunny_outlined,
                                  color: palette.accentText,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.isArabic
                                            ? 'أجواء الخليج'
                                            : 'Gulf Climate',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: palette.accentText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        strings.isArabic
                                            ? 'حقيقة الثبات'
                                            : 'True Hold',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (quickCandidate != null) ...[
                      const SizedBox(height: 12),
                      _OneTapQuickWearCard(
                        perfume: quickCandidate,
                        isArabic: strings.isArabic,
                        canCycle: candidates.length > 1,
                        isLogging: _isLoggingQuickWear,
                        onCycleNext: () {
                          setState(() {
                            _quickCandidateOffset =
                                (_quickCandidateOffset + 1) % candidates.length;
                          });
                        },
                        onLogWear: () => _handleQuickWear(
                          context,
                          controller,
                          quickCandidate,
                        ),
                      ),
                    ],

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

  Future<void> _handleQuickWear(
    BuildContext context,
    SillageController controller,
    Perfume perfume,
  ) async {
    if (_isLoggingQuickWear) return;
    setState(() => _isLoggingQuickWear = true);

    final isAr = controller.strings.isArabic;
    final dosage = perfume.concentration.isOil ? 2 : 3;

    await controller.quickLogSingleWear(
      perfume,
      sprays: dosage,
    );

    if (!mounted) return;
    setState(() => _isLoggingQuickWear = false);

    final dosageText = perfume.concentration.isOil
        ? (isAr ? '$dosage مسحات' : '$dosage dabs')
        : (isAr ? '$dosage رشات' : '$dosage sprays');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr
              ? 'تم تسجيل (${perfume.localizedName(true)}) في تقويم اليوم وخصم $dosageText.'
              : 'Logged (${perfume.localizedName(false)}) to today\'s calendar (-$dosageText).',
        ),
      ),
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

class _AtraBrandHeader extends StatelessWidget {
  const _AtraBrandHeader({
    required this.isArabic,
    required this.wishlistCount,
    required this.onOpenWishlist,
    required this.onOpenPrivacyVault,
  });

  final bool isArabic;
  final int wishlistCount;
  final VoidCallback onOpenWishlist;
  final VoidCallback onOpenPrivacyVault;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.primaryAccent.withValues(alpha: 0.28),
                palette.primaryAccent.withValues(alpha: 0.08),
              ],
            ),
            border: Border.all(
              color: palette.primaryAccent.withValues(alpha: 0.65),
              width: 1.2,
            ),
          ),
          child: CustomPaint(
            painter: _AtraEmblemPainter(accentColor: palette.accentText),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      isArabic ? 'عَطْرَا' : 'ATRA',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: palette.accentText,
                            fontWeight: FontWeight.w800,
                            letterSpacing: isArabic ? 0 : 2.0,
                          ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: palette.primaryAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: palette.primaryAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      isArabic ? 'ATRA' : 'عَطْرَا',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.accentText,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                isArabic
                    ? 'خزانة العطور والعود الذكية'
                    : 'Gulf Fragrance & Oud Wardrobe',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.secondaryText,
                    ),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: isArabic ? 'النسخ المشفر والخصوصية' : 'Encrypted Privacy Vault',
          onPressed: onOpenPrivacyVault,
          style: IconButton.styleFrom(
            foregroundColor: palette.accentText,
            side: BorderSide(
              color: palette.primaryAccent.withValues(alpha: 0.55),
            ),
          ),
          icon: const Icon(Icons.lock_outline_rounded, size: 19),
        ),
        const SizedBox(width: 6),
        OutlinedButton.icon(
          onPressed: onOpenWishlist,
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.accentText,
            side: BorderSide(
              color: palette.primaryAccent.withValues(alpha: 0.6),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(
            Icons.card_giftcard_rounded,
            size: 17,
          ),
          label: Text(
            wishlistCount > 0
                ? (isArabic ? 'الهدايا ($wishlistCount)' : 'Gifts ($wishlistCount)')
                : (isArabic ? 'الهدايا' : 'Gifts'),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _AtraEmblemPainter extends CustomPainter {
  const _AtraEmblemPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final fill = Paint()
      ..color = accentColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    final cx = size.width * 0.5;
    final capRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.24),
        width: size.width * 0.24,
        height: size.height * 0.12,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(capRect, fill);
    canvas.drawRRect(capRect, stroke);

    canvas.drawLine(
      Offset(cx, size.height * 0.30),
      Offset(cx, size.height * 0.37),
      stroke,
    );

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.58),
        width: size.width * 0.46,
        height: size.height * 0.42,
      ),
      const Radius.circular(9),
    );
    canvas.drawRRect(bodyRect, fill);
    canvas.drawRRect(bodyRect, stroke);

    final dropPath = Path()
      ..moveTo(cx, size.height * 0.46)
      ..quadraticBezierTo(
        cx + size.width * 0.11,
        size.height * 0.59,
        cx,
        size.height * 0.68,
      )
      ..quadraticBezierTo(
        cx - size.width * 0.11,
        size.height * 0.59,
        cx,
        size.height * 0.46,
      );
    canvas.drawPath(dropPath, stroke);
  }

  @override
  bool shouldRepaint(covariant _AtraEmblemPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}

class _OneTapQuickWearCard extends StatelessWidget {
  const _OneTapQuickWearCard({
    required this.perfume,
    required this.isArabic,
    required this.canCycle,
    required this.isLogging,
    required this.onCycleNext,
    required this.onLogWear,
  });

  final Perfume perfume;
  final bool isArabic;
  final bool canCycle;
  final bool isLogging;
  final VoidCallback onCycleNext;
  final VoidCallback onLogWear;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final dosage = perfume.concentration.isOil ? 2 : 3;
    final dosageLabel = perfume.concentration.isOil
        ? (isArabic ? '$dosage مسحات' : '$dosage dabs')
        : (isArabic ? '$dosage رشات' : '$dosage sprays');

    return LiquidGlassCard(
      isHighlighted: true,
      ambientColor: Color(perfume.liquidColorHex),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          PerfumeBottleWidget(
            fillRatio: perfume.remainingRatio,
            liquidColor: Color(perfume.liquidColorHex),
            concentration: perfume.concentration,
            width: 34,
            height: 50,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'تطيّب اليوم السريع' : 'One-Tap Daily Wear',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  perfume.localizedName(isArabic),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  '${perfume.localizedBrand(isArabic)} • $dosageLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.secondaryText,
                      ),
                ),
              ],
            ),
          ),
          if (canCycle)
            IconButton(
              tooltip: isArabic ? 'ترشيح آخر' : 'Next Pick',
              onPressed: isLogging ? null : onCycleNext,
              icon: Icon(
                Icons.autorenew_rounded,
                size: 20,
                color: palette.accentText,
              ),
            ),
          const SizedBox(width: 4),
          FilledButton.icon(
            onPressed: isLogging ? null : onLogWear,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: isLogging
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline_rounded, size: 18),
            label: Text(
              isArabic ? 'تطيّبت اليوم' : 'Wore Today',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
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
