import 'package:flutter/material.dart';

import '../../data/services/maceration_wishlist_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import 'decant_restock_sheet.dart';
import 'liquid_glass_card.dart';

/// Bottom sheet displaying the user's fragrance Wishlist with quick Decant requests
/// and one-tap promotion into the active Wardrobe.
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

  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _notesController = TextEditingController();
  PerfumeConcentration _selectedConc = PerfumeConcentration.edp;
  OlfactoryFamily _selectedFamily = OlfactoryFamily.woodyOud;
  int _selectedSize = 100;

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
      topNotes: parsedNotes.isNotEmpty ? [parsedNotes.first] : const ['Bergamot'],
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
      colorHex: 0xFFD4AF37,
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

  @override
  Widget build(BuildContext context) {
    final isAr = widget.controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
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
                  Row(
                    children: [
                      const Icon(
                        Icons.bookmark_border_rounded,
                        color: Color(0xFFD4AF37),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'قائمة الأمنيات والتجارب'
                              : 'Fragrance Wishlist',
                          style: const TextStyle(
                            color: Color(0xFFF5F2EB),
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () =>
                            setState(() => _showAddForm = !_showAddForm),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: const Color(0xFF0A0A0D),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        icon: Icon(
                          _showAddForm ? Icons.close_rounded : Icons.add_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _showAddForm
                              ? (isAr ? 'إلغاء' : 'Cancel')
                              : (isAr ? 'إضافة عطر' : 'Add Wish'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),

                  if (_showAddForm) ...[
                    const SizedBox(height: 14),
                    LiquidGlassCard(
                      isHighlighted: true,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: isAr
                                  ? 'اسم العطر المستهدف'
                                  : 'Target Fragrance Name',
                              prefixIcon:
                                  const Icon(Icons.local_florist_outlined),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _brandController,
                            decoration: InputDecoration(
                              labelText: isAr ? 'الدار / العلامة' : 'Brand / House',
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
                            children: PerfumeConcentration.values.take(4).map((c) {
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
                              isAr ? 'حفظ في قائمة الأمنيات' : 'Save to Wishlist',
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
                            color: Color(0xFFD4AF37),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isAr
                                ? 'قائمة أمنياتك فارغة حالياً. أضف أي عطر تفكر في تجربته لطلب عينة (Decant) أو نقله لخزانتك لاحقاً.'
                                : 'Your wishlist is empty. Add fragrances you plan to sample or purchase next.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFA39E93),
                              fontSize: 13,
                              height: 1.5,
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
                                            color: Color(0xFFF5F2EB),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.localizedBrand(isAr)} • ${conc.localizedShort(isAr)} • ${item.bottleSizeMl} ml',
                                          style: const TextStyle(
                                            color: Color(0xFFA39E93),
                                            fontSize: 12,
                                          ),
                                        ),
                                        if (item.notes.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            item.notes,
                                            style: const TextStyle(
                                              color: Color(0xFFD4AF37),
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
                                            const Color(0xFFD4AF37),
                                        side: const BorderSide(
                                          color: Color(0xFFD4AF37),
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
                                            const Color(0xFFD4AF37),
                                        foregroundColor:
                                            const Color(0xFF0A0A0D),
                                      ),
                                      icon: const Icon(
                                        Icons.inventory_2_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        isAr
                                            ? 'اشتريته • لخزانتي'
                                            : 'Purchased • Add',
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
