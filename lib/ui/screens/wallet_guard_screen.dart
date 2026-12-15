import 'package:flutter/material.dart';

import '../../data/services/gulf_niche_catalog_service.dart';
import '../../data/services/maceration_wishlist_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/services/wallet_guard_engine.dart';
import '../../l10n/note_translations.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/decant_restock_sheet.dart';
import '../widgets/liquid_glass_card.dart';
import '../widgets/perfume_bottle_painter.dart';
import 'barcode_scanner_screen.dart';
import 'ocr_scanner_screen.dart';

/// ATRA Core Value #1: Smart Wallet Protection ("هل أشتريه؟").
/// Evaluates any fragrance inside a boutique against the user's offline wardrobe
/// before spending money to prevent redundant purchases.
class WalletGuardScreen extends StatefulWidget {
  const WalletGuardScreen({super.key});

  @override
  State<WalletGuardScreen> createState() => _WalletGuardScreenState();
}

class _WalletGuardScreenState extends State<WalletGuardScreen> {
  final _searchController = TextEditingController();
  final _customNameController = TextEditingController();
  final _customNotesController = TextEditingController();

  CatalogFragrance? _selectedCandidate;
  WalletCheckReport? _report;
  bool _showCustomChecker = false;
  bool _gulfOnly = false;
  OlfactoryFamily _customFamily = OlfactoryFamily.woodyOud;
  PerfumeConcentration _customConc = PerfumeConcentration.edp;
  String? _scannerNotice;

  @override
  void dispose() {
    _searchController.dispose();
    _customNameController.dispose();
    _customNotesController.dispose();
    super.dispose();
  }

  void _runEvaluation(
    CatalogFragrance candidate,
    List<Perfume> wardrobe, {
    String? notice,
  }) {
    final report = WalletGuardEngine.evaluate(
      candidate: candidate,
      wardrobe: wardrobe,
    );
    setState(() {
      _selectedCandidate = candidate;
      _report = report;
      _showCustomChecker = false;
      _scannerNotice = notice;
    });
  }

  void _runCustomEvaluation(List<Perfume> wardrobe, bool isArabic) {
    final rawName = _customNameController.text.trim();
    final notesList = _customNotesController.text
        .split(RegExp(r'[,،]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);

    final fallbackNotes = _defaultNotesForFamily(_customFamily);
    final activeNotes = notesList.isNotEmpty ? notesList : fallbackNotes;

    final candidate = CatalogFragrance(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      nameEn: rawName.isNotEmpty ? rawName : 'Store Fragrance',
      nameAr: rawName.isNotEmpty ? rawName : 'عطر المتجر',
      brandEn: 'Boutique Test',
      brandAr: 'اختبار متجر',
      concentrationCode: _customConc.code,
      familyHint: _customFamily.code,
      gender: 'unisex',
      defaultSizeMl: _customConc.isOil ? 12 : 100,
      liquidColorHex: 0xFFD9B24C,
      topNotes: [activeNotes.first],
      heartNotes: activeNotes.length > 1 ? [activeNotes[1]] : [activeNotes.first],
      baseNotes: activeNotes.length > 2 ? activeNotes.sublist(2) : activeNotes,
      idealSeasons: _customFamily.isHeavy
          ? const ['Autumn', 'Winter']
          : const ['Spring', 'Summer'],
      keywords: activeNotes,
    );

    _runEvaluation(
      candidate,
      wardrobe,
      notice: isArabic
          ? 'تم فحص العطر بناءً على العائلة والنوتات المدخلة.'
          : 'Evaluated using your entered family and notes.',
    );
  }

  List<String> _defaultNotesForFamily(OlfactoryFamily family) {
    switch (family) {
      case OlfactoryFamily.woodyOud:
        return const ['Saffron', 'Rose', 'Oud', 'Amber'];
      case OlfactoryFamily.amberOriental:
        return const ['Cardamom', 'Incense', 'Amber', 'Vanilla'];
      case OlfactoryFamily.citrus:
        return const ['Bergamot', 'Lemon', 'Neroli', 'White Musk'];
      case OlfactoryFamily.floral:
        return const ['Bergamot', 'Jasmine', 'Rose', 'White Musk'];
      case OlfactoryFamily.spicy:
        return const ['Pink Pepper', 'Cinnamon', 'Cardamom', 'Amber'];
      case OlfactoryFamily.aromatic:
        return const ['Bergamot', 'Lavender', 'Sage', 'Cedarwood'];
      case OlfactoryFamily.leather:
        return const ['Saffron', 'Leather', 'Incense', 'Oud'];
      case OlfactoryFamily.gourmand:
        return const ['Cinnamon', 'Honey', 'Vanilla', 'Tonka Bean'];
    }
  }

  Future<void> _scanBarcodeToCheck(
    SillageController controller,
    bool isArabic,
  ) async {
    final result = await Navigator.of(context).push<ScannedPerfumeMatch>(
      MaterialPageRoute(
        builder: (_) => BarcodeScannerScreen(isArabic: isArabic),
      ),
    );
    if (result == null || !mounted) return;

    final byCode = GulfNicheCatalogService.matchByBarcode(result.barcode);
    if (byCode != null) {
      _runEvaluation(
        byCode.fragrance,
        controller.perfumes,
        notice: isArabic
            ? 'تم فحص الباركود (${result.barcode}) تلقائياً.'
            : 'Auto-checked scanned barcode (${result.barcode}).',
      );
      return;
    }

    final combined = [
      result.nameEn ?? '',
      result.nameAr ?? '',
      result.brandEn ?? '',
      result.brandAr ?? '',
    ].join(' ').trim();

    if (combined.isNotEmpty) {
      final matches = GulfNicheCatalogService.matchFromOcrText(combined, limit: 1);
      if (matches.isNotEmpty) {
        _runEvaluation(
          matches.first.fragrance,
          controller.perfumes,
          notice: isArabic
              ? 'تمت مطابقة الباركود مع مكتبة عَطْرَا وفحص التشابه.'
              : 'Barcode matched with ATRA Library & checked.',
        );
        return;
      }
    }

    final origin = GulfNicheCatalogService.detectOriginFromBarcode(result.barcode);
    setState(() {
      _gulfOnly = origin?.isGulfOrigin ?? false;
      _scannerNotice = isArabic
          ? 'الباركود (${result.barcode}) غير مسجل بعد — اختر العطر من القائمة أدناه أو استخدم الفحص السريع بالنوتات.'
          : 'Barcode (${result.barcode}) not indexed yet — pick below or run quick note check.';
    });
  }

  Future<void> _scanOcrToCheck(
    SillageController controller,
    bool isArabic,
  ) async {
    final result = await Navigator.of(context).push<OcrPerfumeResult>(
      MaterialPageRoute(
        builder: (_) => OcrScannerScreen(isArabic: isArabic),
      ),
    );
    if (result == null || !mounted) return;

    final combined = [
      result.nameEn,
      result.nameAr,
      result.brandEn,
      result.brandAr,
    ].join(' ').trim();

    final matches = GulfNicheCatalogService.matchFromOcrText(combined, limit: 1);
    if (matches.isNotEmpty) {
      _runEvaluation(
        matches.first.fragrance,
        controller.perfumes,
        notice: isArabic
            ? 'تمت قراءة الزجاجة بالكاميرا ومقارنتها فوراً مع خزانتك.'
            : 'Bottle label read via OCR & compared against your wardrobe.',
      );
      return;
    }

    setState(() {
      _showCustomChecker = true;
      _customNameController.text =
          result.nameAr.isNotEmpty ? result.nameAr : result.nameEn;
      _scannerNotice = isArabic
          ? 'قرأنا اسم الزجاجة — اختر العائلة العطرية والنوتات لإكمال فحص التشابه.'
          : 'Label read — pick the family & notes to complete the check.';
    });
  }

  Perfume _catalogToPerfume(CatalogFragrance item) {
    return Perfume(
      nameEn: item.nameEn,
      nameAr: item.nameAr,
      brandEn: item.brandEn,
      brandAr: item.brandAr,
      concentration: PerfumeConcentration.fromCode(item.concentrationCode),
      family: WalletGuardEngine.mapFamilyHint(item.familyHint),
      topNotes: item.topNotes,
      heartNotes: item.heartNotes,
      baseNotes: item.baseNotes,
      bottleSizeMl: item.defaultSizeMl,
      remainingMl: item.defaultSizeMl.toDouble(),
      liquidColorHex: item.liquidColorHex,
      idealSeasons: item.idealSeasons,
    );
  }

  Future<void> _saveCandidateToWishlist(
    CatalogFragrance item,
    bool isArabic,
  ) async {
    final family = WalletGuardEngine.mapFamilyHint(item.familyHint);
    final wish = WishlistItem(
      id: 'wish_${DateTime.now().millisecondsSinceEpoch}',
      nameEn: item.nameEn,
      nameAr: item.nameAr,
      brandEn: item.brandEn,
      brandAr: item.brandAr,
      concentrationCode: item.concentrationCode,
      familyCode: family.code,
      bottleSizeMl: item.defaultSizeMl,
      notes: [...item.topNotes.take(2), ...item.baseNotes.take(2)].join(', '),
      colorHex: item.liquidColorHex,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await MacerationWishlistService.addWishlistItem(wish);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تمت إضافة (${item.localizedName(true)}) إلى قائمة أمنياتك بنجاح.'
              : 'Saved (${item.localizedName(false)}) to your Wishlist.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final isAr = controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);
    final query = _searchController.text;
    final searchResults = GulfNicheCatalogService.searchCatalog(
      query,
      gulfOnly: _gulfOnly,
    );

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isAr ? 'هل أشتريه؟ • حماية المحفظة' : 'Should I Buy It? • Wallet Guard',
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            // Value Proposition Header Card
            LiquidGlassCard(
              isHighlighted: true,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: palette.accentText,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'لا تدفع ريالاً في عطر تملك شبيهه'
                              : 'Never pay for a fragrance you already own a twin of',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: palette.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isAr
                        ? 'ابحث عن العطر أو امسح زجاجته داخل المتجر لنقارنه فوراً مع خزانتك الحالية (${controller.perfumes.length} زجاجة) دون إنترنت.'
                        : 'Search or scan any bottle in-store to compare it offline against your ${controller.perfumes.length} owned bottles.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _scanBarcodeToCheck(controller, isAr),
                          icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                          label: Text(
                            isAr ? 'مسح الباركود' : 'Barcode',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _scanOcrToCheck(controller, isAr),
                          icon: const Icon(Icons.document_scanner_outlined, size: 18),
                          label: Text(
                            isAr ? 'تصوير الزجاجة' : 'Bottle OCR',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (_scannerNotice != null) ...[
              const SizedBox(height: 10),
              LiquidGlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: palette.accentText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _scannerNotice!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            // Search Bar + Gulf Filter + Custom Check Toggle
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: isAr
                    ? 'اكتب اسم العطر في المتجر (مثال: ريف 33، لايتون، كلمات)...'
                    : 'Type bottle name in-store (e.g. Reef 33, Layton, Kalemat)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isNotEmpty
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
            const SizedBox(height: 10),
            Row(
              children: [
                FilterChip(
                  label: Text(isAr ? 'دور خليجية فقط' : 'Gulf Houses'),
                  selected: _gulfOnly,
                  onSelected: (v) => setState(() => _gulfOnly = v),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: () => setState(
                        () => _showCustomChecker = !_showCustomChecker,
                      ),
                      icon: Icon(
                        _showCustomChecker
                            ? Icons.expand_less_rounded
                            : Icons.tune_rounded,
                        size: 18,
                      ),
                      label: Text(
                        isAr ? 'عطر غير موجود؟ افحصه بالنوتات' : 'Custom Note Check',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Custom Fragrance Note Checker
            if (_showCustomChecker) ...[
              const SizedBox(height: 8),
              LiquidGlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isAr
                          ? 'فحص سريع لعطر غير مدرج في المكتبة'
                          : 'Quick Check for Unlisted Fragrance',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: palette.accentText,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _customNameController,
                      decoration: InputDecoration(
                        labelText: isAr ? 'اسم العطر (اختياري)' : 'Name (optional)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _customNotesController,
                      decoration: InputDecoration(
                        labelText: isAr
                            ? 'أبرز النوتات (افصلها بفاصلة)'
                            : 'Key Notes (comma-separated)',
                        hintText: isAr
                            ? 'مثال: عود، زعفران، ورد، فانيليا'
                            : 'e.g. Oud, Saffron, Rose, Vanilla',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: OlfactoryFamily.values.map((f) {
                        return ChoiceChip(
                          label: Text(f.localizedLabel(isAr)),
                          selected: _customFamily == f,
                          onSelected: (_) => setState(() => _customFamily = f),
                        );
                      }).toList(growable: false),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () =>
                          _runCustomEvaluation(controller.perfumes, isAr),
                      icon: const Icon(Icons.shield_rounded, size: 18),
                      label: Text(
                        isAr ? 'افحص التشابه مع خزانتي الآن' : 'Run Similarity Check',
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Verdict Report Card (Shown immediately once a fragrance is evaluated)
            if (_report != null) ...[
              const SizedBox(height: 16),
              _WalletVerdictSection(
                report: _report!,
                isArabic: isAr,
                onRequestDecant: () => DecantRestockSheet.show(
                  context,
                  perfume: _catalogToPerfume(_report!.candidate),
                  isArabic: isAr,
                ),
                onSaveWishlist: () =>
                    _saveCandidateToWishlist(_report!.candidate, isAr),
                onInspectAlternative: (alt) =>
                    _runEvaluation(alt, controller.perfumes),
              ),
              const SizedBox(height: 20),
            ],

            // Quick Catalog Picker List
            Text(
              query.isEmpty
                  ? (isAr
                      ? 'اختر عطراً للفحص السريع (${searchResults.length} عطراً)'
                      : 'Tap Any Fragrance to Check (${searchResults.length})')
                  : (isAr
                      ? 'نتائج البحث (${searchResults.length})'
                      : 'Search Results (${searchResults.length})'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: palette.secondaryText,
                  ),
            ),
            const SizedBox(height: 10),
            ...searchResults.take(query.isEmpty ? 12 : 25).map((item) {
              final isSelected = _selectedCandidate?.id == item.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LiquidGlassCard(
                  isHighlighted: isSelected,
                  ambientColor: Color(item.liquidColorHex),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  onTap: () => _runEvaluation(item, controller.perfumes),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(item.liquidColorHex).withValues(alpha: 0.22),
                          border: Border.all(
                            color: Color(item.liquidColorHex).withValues(alpha: 0.75),
                          ),
                        ),
                        child: Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: palette.accentText,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.localizedName(isAr),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${item.localizedBrand(isAr)} • ${item.concentrationCode} • ${item.localizedGender(isAr)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        isAr ? 'افحص' : 'Check',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: palette.accentText,
                              fontWeight: FontWeight.w700,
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
    );
  }
}

class _WalletVerdictSection extends StatelessWidget {
  const _WalletVerdictSection({
    required this.report,
    required this.isArabic,
    required this.onRequestDecant,
    required this.onSaveWishlist,
    required this.onInspectAlternative,
  });

  final WalletCheckReport report;
  final bool isArabic;
  final VoidCallback onRequestDecant;
  final VoidCallback onSaveWishlist;
  final ValueChanged<CatalogFragrance> onInspectAlternative;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final Color statusColor;
    final IconData statusIcon;

    switch (report.verdict) {
      case PurchaseVerdict.skipDuplicate:
        statusColor = palette.warningColor;
        statusIcon = Icons.block_rounded;
      case PurchaseVerdict.sampleFirst:
        statusColor = palette.primaryAccent;
        statusIcon = Icons.science_outlined;
      case PurchaseVerdict.smartAddition:
        statusColor = palette.successColor;
        statusIcon = Icons.verified_rounded;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Primary Verdict Card
        LiquidGlassCard(
          ambientColor: statusColor,
          isHighlighted: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor.withValues(alpha: 0.18),
                      border: Border.all(color: statusColor),
                    ),
                    child: Icon(statusIcon, color: statusColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.candidate.localizedName(isArabic),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Text(
                          report.candidate.localizedBrand(isArabic),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      '${report.maxSimilarityPercent}%',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                isArabic ? report.headlineAr : report.headlineEn,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                isArabic ? report.adviceAr : report.adviceEn,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onRequestDecant,
                      icon: const Icon(Icons.local_mall_outlined, size: 17),
                      label: Text(
                        isArabic ? 'جرّب عينة أولاً' : 'Try Decant First',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onSaveWishlist,
                      icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                      label: Text(
                        isArabic ? 'حفظ بالأمنيات' : 'Add to Wishlist',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Closest Owned Bottles in User's Wardrobe
        if (report.closestOwned.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            isArabic
                ? 'أقرب الزجاجات الموجودة حالياً في خزانتك:'
                : 'Closest Bottles Already in Your Wardrobe:',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: palette.accentText,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          ...report.closestOwned.map((match) {
            final owned = match.ownedPerfume;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassCard(
                ambientColor: Color(owned.liquidColorHex),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PerfumeBottleWidget(
                          fillRatio: owned.remainingRatio,
                          liquidColor: Color(owned.liquidColorHex),
                          concentration: owned.concentration,
                          width: 30,
                          height: 44,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                owned.localizedName(isArabic),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                isArabic
                                    ? '${owned.localizedBrand(true)} • متبقي ${owned.remainingPercent}% (${owned.remainingMl.toStringAsFixed(0)} مل)'
                                    : '${owned.localizedBrand(false)} • ${owned.remainingPercent}% left (${owned.remainingMl.toStringAsFixed(0)} ml)',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          isArabic
                              ? '${match.similarityPercent}% تشابه'
                              : '${match.similarityPercent}% match',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: match.similarityPercent >= 70
                                    ? palette.warningColor
                                    : palette.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                    if (match.sharedNotes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: match.sharedNotes.take(5).map((note) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: palette.chipSurface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: palette.specularBorderStart,
                              ),
                            ),
                            child: Text(
                              NoteTranslations.localize(note, isArabic),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],

        // Diverse Smart Alternatives (When redundancy is detected or for smart expansion)
        if (report.diverseAlternatives.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            isArabic
                ? 'بدائل ذكية تضيف تنوعاً حقيقياً لخزانتك:'
                : 'Smart Diverse Alternatives for Your Wardrobe:',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: palette.successColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          ...report.diverseAlternatives.map((alt) {
            final f = alt.fragrance;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LiquidGlassCard(
                ambientColor: Color(f.liquidColorHex),
                padding: const EdgeInsets.all(12),
                onTap: () => onInspectAlternative(f),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: palette.successColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${f.localizedName(isArabic)} — ${f.localizedBrand(isArabic)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isArabic ? alt.reasonAr : alt.reasonEn,
                            style: Theme.of(context).textTheme.bodySmall,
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
                        color: palette.successColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${alt.diversityScore}%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: palette.successColor,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
