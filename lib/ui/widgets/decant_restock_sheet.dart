import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities/perfume.dart';
import '../theme/sillage_theme.dart';
import 'blend_share_sheet.dart';
import 'liquid_glass_card.dart';
import 'perfume_bottle_painter.dart';

/// Commercial Decant & Full-Bottle Restock Concierge Sheet for ATRA (عَطْرَا).
class DecantRestockSheet extends StatefulWidget {
  final Perfume perfume;
  final bool isArabic;

  const DecantRestockSheet({
    super.key,
    required this.perfume,
    required this.isArabic,
  });

  static Future<void> show(
    BuildContext context, {
    required Perfume perfume,
    required bool isArabic,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121217),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => DecantRestockSheet(
        perfume: perfume,
        isArabic: isArabic,
      ),
    );
  }

  @override
  State<DecantRestockSheet> createState() => _DecantRestockSheetState();
}

class _DecantRestockSheetState extends State<DecantRestockSheet> {
  // 'decant' or 'restock'
  late String _orderType;
  late String _selectedSizeCode;

  @override
  void initState() {
    super.initState();
    _orderType = widget.perfume.isLowStock ? 'restock' : 'decant';
    _selectedSizeCode = _orderType == 'decant'
        ? (widget.perfume.concentration.isOil ? 'quarter_tola' : '5ml')
        : (widget.perfume.concentration.isOil
            ? 'full_tola'
            : '${widget.perfume.bottleSizeMl}ml');
  }

  List<({String code, String labelAr, String labelEn, int estDays})>
      _availableSizes() {
    final isOil = widget.perfume.concentration.isOil;
    if (_orderType == 'decant') {
      if (isOil) {
        return const [
          (
            code: 'quarter_tola',
            labelAr: 'ربع تولة (3 مل)',
            labelEn: '1/4 Tola (3 ml)',
            estDays: 27,
          ),
          (
            code: 'half_tola',
            labelAr: 'نصف تولة (6 مل)',
            labelEn: '1/2 Tola (6 ml)',
            estDays: 54,
          ),
        ];
      }
      return const [
        (
          code: '2ml',
          labelAr: 'عينة 2 مل (~20 رشة)',
          labelEn: '2 ml Sample (~20 sprays)',
          estDays: 7,
        ),
        (
          code: '5ml',
          labelAr: 'تقسيمة 5 مل (~50 رشة)',
          labelEn: '5 ml Decant (~50 sprays)',
          estDays: 17,
        ),
        (
          code: '10ml',
          labelAr: 'تقسيمة 10 مل (~100 رشة)',
          labelEn: '10 ml Decant (~100 sprays)',
          estDays: 33,
        ),
      ];
    }

    // Full-bottle restock sizes
    if (isOil) {
      return const [
        (
          code: 'half_tola',
          labelAr: 'نصف تولة (6 مل)',
          labelEn: '1/2 Tola (6 ml)',
          estDays: 54,
        ),
        (
          code: 'full_tola',
          labelAr: 'تولة كاملة (12 مل)',
          labelEn: '1 Full Tola (12 ml)',
          estDays: 108,
        ),
      ];
    }
    return const [
      (
        code: '50ml',
        labelAr: 'عبوة 50 مل',
        labelEn: '50 ml Bottle',
        estDays: 165,
      ),
      (
        code: '100ml',
        labelAr: 'عبوة 100 مل',
        labelEn: '100 ml Bottle',
        estDays: 330,
      ),
      (
        code: '200ml',
        labelAr: 'عبوة 200 مل',
        labelEn: '200 ml Bottle',
        estDays: 660,
      ),
    ];
  }

  String _buildRestockLink() {
    final encodedPerfume = Uri.encodeComponent(widget.perfume.nameEn);
    return '${BlendShareSheet.landingPageUrl}?ref=restock&type=$_orderType&size=$_selectedSizeCode&perfume=$encodedPerfume';
  }

  String _buildOrderMessage() {
    final isAr = widget.isArabic;
    final p = widget.perfume;
    final sizes = _availableSizes();
    final activeSize = sizes.firstWhere(
      (s) => s.code == _selectedSizeCode,
      orElse: () => sizes.first,
    );

    final typeLabel = _orderType == 'decant'
        ? (isAr ? 'عينة تقسيم (Decant)' : 'Fragrance Decant')
        : (isAr ? 'إعادة تعبئة / زجاجة كاملة' : 'Full Bottle Restock');

    final buffer = StringBuffer();
    buffer.writeln(
      isAr
          ? '🛍️ طلب توفير عطر عبر تطبيق عَطْرَا | ATRA'
          : '🛍️ Fragrance Order Request via ATRA | عَطْرَا',
    );
    buffer.writeln('━━━━━━━━━━━━━━━━━━');
    buffer.writeln(
      isAr
          ? '• العطر: ${p.localizedName(true)} (${p.nameEn})'
          : '• Fragrance: ${p.localizedName(false)}',
    );
    buffer.writeln(
      isAr
          ? '• الدار: ${p.localizedBrand(true)} (${p.brandEn})'
          : '• House: ${p.localizedBrand(false)}',
    );
    buffer.writeln(
      isAr
          ? '• التركيز: ${p.concentration.localizedShort(true)}'
          : '• Concentration: ${p.concentration.localizedShort(false)}',
    );
    buffer.writeln(
      isAr ? '• نوع الطلب: $typeLabel' : '• Order Type: $typeLabel',
    );
    buffer.writeln(
      isAr
          ? '• الحجم المطلوب: ${activeSize.labelAr}'
          : '• Requested Size: ${activeSize.labelEn}',
    );
    buffer.writeln('');
    buffer.writeln(
      isAr
          ? 'يرجى إفادتي بالسعر والتوفر مع خيارات التوصيل.'
          : 'Please share current pricing, availability, and delivery options.',
    );
    buffer.writeln('');
    buffer.writeln(
      isAr
          ? '🔗 رابط الطلب والتطبيق:\n${_buildRestockLink()}'
          : '🔗 Order & App Link:\n${_buildRestockLink()}',
    );
    return buffer.toString().trim();
  }

  Future<void> _shareOrder() async {
    await Share.share(_buildOrderMessage());
  }

  Future<void> _copyOrder() async {
    await Clipboard.setData(ClipboardData(text: _buildOrderMessage()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isArabic
              ? 'تم نسخ تفاصيل الطلب مع الرابط إلى الحافظة'
              : 'Order details & link copied to clipboard',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final palette = SillageTheme.paletteOf(context);
    final p = widget.perfume;
    final sizes = _availableSizes();
    final activeSize = sizes.firstWhere(
      (s) => s.code == _selectedSizeCode,
      orElse: () => sizes.first,
    );

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                Text(
                  isAr
                      ? 'طلب عينة (Decant) أو إعادة تعبئة'
                      : 'Request Decant or Full Restock',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFF5F2EB),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),

                // Perfume Header Card
                LiquidGlassCard(
                  ambientColor: Color(p.liquidColorHex),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      PerfumeBottleWidget(
                        fillRatio: p.remainingRatio,
                        liquidColor: Color(p.liquidColorHex),
                        concentration: p.concentration,
                        width: 38,
                        height: 56,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.localizedName(isAr),
                              style: const TextStyle(
                                color: Color(0xFFF5F2EB),
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${p.localizedBrand(isAr)} • ${p.concentration.localizedShort(isAr)}',
                              style: const TextStyle(
                                color: Color(0xFFA39E93),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isAr
                                  ? 'المتبقي في خزانتك: ${p.remainingPercent}%'
                                  : 'Remaining in wardrobe: ${p.remainingPercent}%',
                              style: TextStyle(
                                color: p.isLowStock
                                    ? palette.warningColor
                                    : const Color(0xFFD4AF37),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Order Type Selector
                Text(
                  isAr ? 'اختر نوع الطلب:' : 'Select Request Type:',
                  style: const TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(
                        isAr ? 'عينة تقسيم (Decant)' : 'Decant Sample',
                      ),
                      selected: _orderType == 'decant',
                      onSelected: (_) {
                        setState(() {
                          _orderType = 'decant';
                          _selectedSizeCode = _availableSizes().first.code;
                        });
                      },
                    ),
                    ChoiceChip(
                      label: Text(
                        isAr ? 'إعادة تعبئة كاملة' : 'Full Bottle Restock',
                      ),
                      selected: _orderType == 'restock',
                      onSelected: (_) {
                        setState(() {
                          _orderType = 'restock';
                          _selectedSizeCode = _availableSizes().first.code;
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Volume Selector
                Text(
                  isAr ? 'الحجم المطلوب:' : 'Select Volume:',
                  style: const TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: sizes.map((sz) {
                    return ChoiceChip(
                      label: Text(isAr ? sz.labelAr : sz.labelEn),
                      selected: sz.code == activeSize.code,
                      onSelected: (_) =>
                          setState(() => _selectedSizeCode = sz.code),
                    );
                  }).toList(growable: false),
                ),

                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.timelapse_rounded,
                        size: 18,
                        color: Color(0xFFD4AF37),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'يكفي هذا الحجم لحوالي ${activeSize.estDays} يوماً بمعدل استخدام يومي معتدل.'
                              : 'This size lasts approximately ${activeSize.estDays} days at moderate daily wear.',
                          style: const TextStyle(
                            color: Color(0xFFD8D3C8),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _shareOrder,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: const Color(0xFF0A0A0D),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text(
                          isAr ? 'إرسال الطلب عبر واتساب' : 'Send Request',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: _copyOrder,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFD4AF37),
                        side: const BorderSide(color: Color(0xFFD4AF37)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: Text(isAr ? 'نسخ' : 'Copy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
