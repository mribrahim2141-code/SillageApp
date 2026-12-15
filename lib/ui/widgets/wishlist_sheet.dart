import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/services/maceration_wishlist_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/services/gift_profile_service.dart';
import '../../domain/services/wallet_guard_engine.dart';
import '../../l10n/note_translations.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import 'catalog_quick_pick_sheet.dart';
import 'decant_restock_sheet.dart';
import 'liquid_glass_card.dart';

/// Bottom sheet displaying ATRA's Fragrance Wishlist & Core Value #3:
/// Zero-Guesswork Gifting (shareable gift guide + atra.sa/gift link that
/// prevents gifters from buying duplicate bottles already in the wardrobe).
class WishlistSheet extends StatefulWidget {
  const WishlistSheet({
    super.key,
    required this.controller,
  });

  final SillageController controller;

  static Future<void> show(
    BuildContext context, {
    required SillageController controller,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121217),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => WishlistSheet(controller: controller),
    );
  }

  @override
  State<WishlistSheet> createState() => _WishlistSheetState();
}

class _WishlistSheetState extends State<WishlistSheet> {
  List<WishlistItem> _items = const [];
  bool _isLoading = true;
  bool _showAddForm = false;
  bool _showGiftBuilder = false;

  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _notesController = TextEditingController();
  final _recipientNameController = TextEditingController();

  PerfumeConcentration _selectedConc = PerfumeConcentration.edp;
  OlfactoryFamily _selectedFamily = OlfactoryFamily.woodyOud;
  int _selectedSize = 100;
  int _selectedColorHex = 0xFFD9B24C;

  GiftOccasion _selectedOccasion = GiftOccasion.eid;
  bool _includeTasteBlueprint = true;
  bool _includeOwnedExclusions = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _notesController.dispose();
    _recipientNameController.dispose();
    super.dispose();
  }

  Future<void> _loadWishlist() async {
    final items = await MacerationWishlistService.getWishlist();
    if (mounted) {
      setState(() {
        _items = items;
        _isLoading = false;
      });
    }
  }

  Perfume _toPerfumeEntity(WishlistItem item) {
    final parsedNotes = item.notes
        .split(RegExp(r'[,،]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);

    return Perfume(
      nameEn: item.nameEn,
      nameAr: item.nameAr,
      brandEn: item.brandEn,
      brandAr: item.brandAr,
      concentration: PerfumeConcentration.fromCode(item.concentrationCode),
      family: OlfactoryFamily.fromCode(item.familyCode),
      topNotes:
          parsedNotes.isNotEmpty ? [parsedNotes.first] : const ['Bergamot'],
      heartNotes: parsedNotes.length > 1 ? [parsedNotes[1]] : const ['Rose'],
      baseNotes: parsedNotes.length > 2
          ? parsedNotes.sublist(2)
          : const ['Amber', 'Oud'],
      bottleSizeMl: item.bottleSizeMl,
      remainingMl: item.bottleSizeMl.toDouble(),
      liquidColorHex: item.colorHex,
      idealSeasons: const ['Autumn', 'Winter'],
    );
  }

  Future<void> _pickWishFromLibrary(bool isArabic) async {
    final picked = await CatalogQuickPickSheet.show(
      context,
      isArabic: isArabic,
    );
    if (picked == null || !mounted) return;

    final item = WishlistItem(
      id: 'wish_${DateTime.now().millisecondsSinceEpoch}',
      nameEn: picked.nameEn,
      nameAr: picked.nameAr,
      brandEn: picked.brandEn,
      brandAr: picked.brandAr,
      concentrationCode: picked.concentrationCode,
      familyCode: WalletGuardEngine.mapFamilyHint(picked.familyHint).code,
      bottleSizeMl: picked.defaultSizeMl,
      notes: [...picked.topNotes.take(2), ...picked.baseNotes.take(2)]
          .join(', '),
      colorHex: picked.liquidColorHex,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await MacerationWishlistService.addWishlistItem(item);
    await _loadWishlist();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تمت إضافة (${picked.nameAr}) إلى قائمة أمنياتك.'
              : 'Added (${picked.nameEn}) to your Wishlist.',
        ),
      ),
    );
  }

  Future<void> _saveNewWishlistItem() async {
    final name = _nameController.text.trim();
    final brand = _brandController.text.trim();
    if (name.isEmpty) return;

    final item = WishlistItem(
      id: 'wish_${DateTime.now().millisecondsSinceEpoch}',
      nameEn: name,
      nameAr: name,
      brandEn: brand.isNotEmpty ? brand : 'Niche House',
      brandAr: brand.isNotEmpty ? brand : 'دار نيش',
      concentrationCode: _selectedConc.code,
      familyCode: _selectedFamily.code,
      bottleSizeMl: _selectedSize,
      notes: _notesController.text.trim(),
      colorHex: _selectedColorHex,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await MacerationWishlistService.addWishlistItem(item);
    _nameController.clear();
    _brandController.clear();
    _notesController.clear();
    setState(() => _showAddForm = false);
    await _loadWishlist();
  }

  Future<void> _moveToWardrobe(WishlistItem item) async {
    final isAr = widget.controller.strings.isArabic;
    final perfume = _toPerfumeEntity(item);
    await widget.controller.addPerfume(perfume);
    await MacerationWishlistService.removeWishlistItem(item.id);
    await _loadWishlist();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr
              ? 'تم نقل (${item.localizedName(true)}) إلى خزانتك بنجاح!'
              : 'Moved (${item.localizedName(false)}) to your active wardrobe!',
        ),
      ),
    );
  }

  Future<void> _shareGiftGuide(GiftTasteProfile profile, bool isArabic) async {
    final localizedNotes = profile.signatureNotes
        .map((n) => NoteTranslations.localize(n, isArabic))
        .toList(growable: false);

    final message = GiftProfileService.buildGiftMessage(
      profile: profile,
      occasion: _selectedOccasion,
      isArabic: isArabic,
      includeTasteBlueprint: _includeTasteBlueprint,
      includeOwnedExclusions: _includeOwnedExclusions,
      localizedNotes: localizedNotes,
      recipientName: _recipientNameController.text,
    );

    await Share.share(message);
  }

  Future<void> _copyGiftLink(GiftTasteProfile profile, bool isArabic) async {
    final link = GiftProfileService.buildGiftLink(
      profile: profile,
      occasion: _selectedOccasion,
      isArabic: isArabic,
      includeOwnedExclusions: _includeOwnedExclusions,
      recipientName: _recipientNameController.text,
    );

    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تم نسخ رابط الهدايا المضمونة (atra.sa/gift) إلى الحافظة.'
              : 'Copied your Zero-Guesswork Gift Link (atra.sa/gift).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final giftProfile = GiftProfileService.analyze(
      wardrobe: widget.controller.perfumes,
      wishlist: _items,
    );

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          maxChildSize: 0.95,
          minChildSize: 0.55,
          builder: (context, scrollController) {
            return SafeArea(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header Row
                  Row(
                    children: [
                      const Icon(
                        Icons.card_giftcard_rounded,
                        color: Color(0xFFD9B24C),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'الأمنيات ودليل الهدايا'
                              : 'Wishlist & Gift Guide',
                          style: const TextStyle(
                            color: Color(0xFFF6F3EC),
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => setState(() {
                          _showAddForm = !_showAddForm;
                          if (_showAddForm) _showGiftBuilder = false;
                        }),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD9B24C),
                          foregroundColor: const Color(0xFF0B0A0E),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        icon: Icon(
                          _showAddForm
                              ? Icons.close_rounded
                              : Icons.add_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _showAddForm
                              ? (isAr ? 'إلغاء' : 'Cancel')
                              : (isAr ? 'إضافة أمنية' : 'Add Wish'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Core Value #3: Zero-Guesswork Gifting Card
                  LiquidGlassCard(
                    ambientColor: const Color(0xFFD9B24C),
                    isHighlighted: true,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          onTap: () => setState(() {
                            _showGiftBuilder = !_showGiftBuilder;
                            if (_showGiftBuilder) _showAddForm = false;
                          }),
                          borderRadius: BorderRadius.circular(14),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFD9B24C)
                                      .withValues(alpha: 0.18),
                                  border: Border.all(
                                    color: const Color(0xFFD9B24C)
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.redeem_rounded,
                                  color: Color(0xFFEAD07A),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isAr
                                          ? 'هدية مضمونة الذوق بلا تكرار'
                                          : 'Zero-Guesswork Gift Link',
                                      style: const TextStyle(
                                        color: Color(0xFFEAD07A),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isAr
                                          ? 'شارك أمنياتك + استبعد ${giftProfile.doNotRepeatOwned.length} عطراً تملكها تلقائياً'
                                          : 'Share wishes + auto-exclude ${giftProfile.doNotRepeatOwned.length} owned bottles',
                                      style: const TextStyle(
                                        color: Color(0xFFA8A196),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                _showGiftBuilder
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                color: const Color(0xFFEAD07A),
                              ),
                            ],
                          ),
                        ),

                        if (_showGiftBuilder) ...[
                          const SizedBox(height: 14),
                          TextField(
                            controller: _recipientNameController,
                            style: const TextStyle(color: Color(0xFFF6F3EC)),
                            decoration: InputDecoration(
                              labelText: isAr
                                  ? 'اسمك في بطاقة الهدايا (اختياري)'
                                  : 'Your Name on Gift Card (optional)',
                              hintText: isAr ? 'مثال: أبو العز' : 'e.g. Ibrahim',
                              prefixIcon: const Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isAr ? 'مناسبة الهدية:' : 'Gifting Occasion:',
                            style: const TextStyle(
                              color: Color(0xFFEAD07A),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: GiftOccasion.values.map((occ) {
                              return ChoiceChip(
                                label: Text(occ.localizedLabel(isAr)),
                                selected: _selectedOccasion == occ,
                                onSelected: (_) =>
                                    setState(() => _selectedOccasion = occ),
                              );
                            }).toList(growable: false),
                          ),
                          const SizedBox(height: 12),

                          // Privacy & Content Toggles
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            value: _includeOwnedExclusions,
                            activeColor: const Color(0xFFD9B24C),
                            title: Text(
                              isAr
                                  ? 'إرفاق قائمة «لا تكرر» (${giftProfile.doNotRepeatOwned.length} عطراً)'
                                  : 'Include "Do Not Repeat" list (${giftProfile.doNotRepeatOwned.length} bottles)',
                              style: const TextStyle(
                                color: Color(0xFFF6F3EC),
                                fontSize: 13,
                              ),
                            ),
                            onChanged: (v) =>
                                setState(() => _includeOwnedExclusions = v),
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            value: _includeTasteBlueprint,
                            activeColor: const Color(0xFFD9B24C),
                            title: Text(
                              isAr
                                  ? 'إرفاق بصمة الذائقة (العائلات والنوتات المحببة)'
                                  : 'Include Scent DNA (Favorite families & notes)',
                              style: const TextStyle(
                                color: Color(0xFFF6F3EC),
                                fontSize: 13,
                              ),
                            ),
                            onChanged: (v) =>
                                setState(() => _includeTasteBlueprint = v),
                          ),

                          // Taste DNA Preview Strip
                          if (giftProfile.signatureNotes.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isAr
                                        ? 'ملخص ما سيراه المُهدي:'
                                        : 'What Your Gifter Will See:',
                                    style: const TextStyle(
                                      color: Color(0xFFEAD07A),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isAr
                                        ? '• أمنيات مضمونة: ${giftProfile.safeWishlistPicks.length} • عطور للتجديد (<15%): ${giftProfile.restockFriendlyOwned.length}'
                                        : '• Safe Wishes: ${giftProfile.safeWishlistPicks.length} • Low-Stock Restocks: ${giftProfile.restockFriendlyOwned.length}',
                                    style: const TextStyle(
                                      color: Color(0xFFD8D3C8),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isAr
                                        ? '• نوتاتك المفضلة: ${giftProfile.signatureNotes.map((n) => NoteTranslations.localize(n, true)).join('، ')}'
                                        : '• Top Notes: ${giftProfile.signatureNotes.join(', ')}',
                                    style: const TextStyle(
                                      color: Color(0xFFA8A196),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      _shareGiftGuide(giftProfile, isAr),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFD9B24C),
                                    foregroundColor: const Color(0xFF0B0A0E),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                  icon: const Icon(Icons.share_rounded, size: 17),
                                  label: Text(
                                    isAr
                                        ? 'إرسال دليل الهدايا'
                                        : 'Share Gift Guide',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _copyGiftLink(giftProfile, isAr),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFEAD07A),
                                  side: const BorderSide(
                                    color: Color(0xFFD9B24C),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                ),
                                icon: const Icon(Icons.link_rounded, size: 17),
                                label: Text(isAr ? 'نسخ الرابط' : 'Copy Link'),
                              ),
                            ],
                          ),
                        ] else ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      _shareGiftGuide(giftProfile, isAr),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFD9B24C),
                                    foregroundColor: const Color(0xFF0B0A0E),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                  ),
                                  icon: const Icon(Icons.share_rounded, size: 16),
                                  label: Text(
                                    isAr
                                        ? 'مشاركة دليل الهدايا الآن'
                                        : 'Share Gift Guide Now',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () =>
                                    setState(() => _showGiftBuilder = true),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFEAD07A),
                                  side: const BorderSide(
                                    color: Color(0xFFD9B24C),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                                child: Text(
                                  isAr ? 'تخصيص' : 'Customize',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Quick Add Form (Library Pick or Manual Entry)
                  if (_showAddForm) ...[
                    const SizedBox(height: 14),
                    LiquidGlassCard(
                      isHighlighted: true,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _pickWishFromLibrary(isAr),
                            icon: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 17,
                            ),
                            label: Text(
                              isAr
                                  ? 'اختر سريعاً من مكتبة عَطْرَا (75 عطراً)'
                                  : 'Quick Pick from ATRA Library (75 Scents)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: isAr
                                  ? 'أو اكتب اسم العطر المستهدف'
                                  : 'Or Enter Target Fragrance Name',
                              prefixIcon:
                                  const Icon(Icons.local_florist_outlined),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _brandController,
                            decoration: InputDecoration(
                              labelText:
                                  isAr ? 'الدار / العلامة' : 'Brand / House',
                              prefixIcon: const Icon(Icons.diamond_outlined),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _notesController,
                            decoration: InputDecoration(
                              labelText: isAr
                                  ? 'أبرز النوتات (اختياري)'
                                  : 'Key Notes (optional)',
                              hintText: isAr
                                  ? 'مثال: عود، زعفران، فانيليا'
                                  : 'e.g. Oud, Saffron, Vanilla',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [50, 100, 12, 3].map((sz) {
                              final label = sz == 12
                                  ? (isAr ? 'تولة (12 مل)' : '1 Tola (12ml)')
                                  : sz == 3
                                      ? (isAr ? 'ربع تولة (3 مل)' : '1/4 Tola')
                                      : '$sz ml';
                              return ChoiceChip(
                                label: Text(label),
                                selected: _selectedSize == sz,
                                onSelected: (_) =>
                                    setState(() => _selectedSize = sz),
                              );
                            }).toList(growable: false),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children:
                                PerfumeConcentration.values.take(4).map((c) {
                              return ChoiceChip(
                                label: Text(c.localizedShort(isAr)),
                                selected: _selectedConc == c,
                                onSelected: (_) =>
                                    setState(() => _selectedConc = c),
                              );
                            }).toList(growable: false),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _saveNewWishlistItem,
                            icon: const Icon(Icons.check_rounded),
                            label: Text(
                              isAr
                                  ? 'حفظ في قائمة الأمنيات'
                                  : 'Save to Wishlist',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  if (_isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_items.isEmpty)
                    LiquidGlassCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.auto_awesome_outlined,
                            size: 36,
                            color: Color(0xFFD9B24C),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isAr
                                ? 'قائمة أمنياتك فارغة حالياً. أضف العطور التي تتمناها لتشارك رابط الهدايا المضمونة أو تطلب عينة (Decant) قبل الشراء.'
                                : 'Your wishlist is empty. Add fragrances you want to share in your gift link or sample first.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFA8A196),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () => _pickWishFromLibrary(isAr),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFEAD07A),
                              side: const BorderSide(color: Color(0xFFD9B24C)),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(
                              isAr
                                  ? 'أضف أول أمنية من مكتبة عَطْرَا'
                                  : 'Add First Wish from ATRA Library',
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._items.map((item) {
                      final conc =
                          PerfumeConcentration.fromCode(item.concentrationCode);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LiquidGlassCard(
                          ambientColor: Color(item.colorHex),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.localizedName(isAr),
                                          style: const TextStyle(
                                            color: Color(0xFFF6F3EC),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.localizedBrand(isAr)} • ${conc.localizedShort(isAr)} • ${item.bottleSizeMl} ml',
                                          style: const TextStyle(
                                            color: Color(0xFFA8A196),
                                            fontSize: 12,
                                          ),
                                        ),
                                        if (item.notes.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            item.notes,
                                            style: const TextStyle(
                                              color: Color(0xFFD9B24C),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: isAr ? 'حذف' : 'Delete',
                                    onPressed: () async {
                                      await MacerationWishlistService
                                          .removeWishlistItem(item.id);
                                      await _loadWishlist();
                                    },
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: palette.warningColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        DecantRestockSheet.show(
                                          context,
                                          perfume: _toPerfumeEntity(item),
                                          isArabic: isAr,
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFFEAD07A),
                                        side: const BorderSide(
                                          color: Color(0xFFD9B24C),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.local_mall_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        isAr ? 'اطلب عينة' : 'Sample Decant',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () => _moveToWardrobe(item),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFD9B24C),
                                        foregroundColor:
                                            const Color(0xFF0B0A0E),
                                      ),
                                      icon: const Icon(
                                        Icons.inventory_2_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        isAr
                                            ? 'وصلني • لخزانتي'
                                            : 'Received • Add',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
