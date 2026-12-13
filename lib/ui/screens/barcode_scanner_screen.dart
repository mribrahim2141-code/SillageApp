import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannedPerfumeMatch {
  final String barcode;
  final String? nameEn;
  final String? nameAr;
  final String? brandEn;
  final String? brandAr;

  const ScannedPerfumeMatch({
    required this.barcode,
    this.nameEn,
    this.nameAr,
    this.brandEn,
    this.brandAr,
  });
}

class _CatalogEntry {
  final String barcode;
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;
  final String category; // Designer, Niche, Gulf

  const _CatalogEntry({
    required this.barcode,
    required this.nameEn,
    required this.nameAr,
    required this.brandEn,
    required this.brandAr,
    required this.category,
  });
}

class BarcodeScannerScreen extends StatefulWidget {
  final bool isArabic;

  const BarcodeScannerScreen({super.key, this.isArabic = true});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _hasScanned = false;
  bool _torchOn = false;

  static const List<_CatalogEntry> _catalog = [
    // --- Global Designer ---
    _CatalogEntry(
      barcode: '3348901486385',
      nameEn: 'Sauvage Eau de Parfum',
      nameAr: 'سوفاج أو دو بارفان',
      brandEn: 'Dior',
      brandAr: 'ديور',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3348901567572',
      nameEn: 'Sauvage Elixir',
      nameAr: 'سوفاج إليكسير',
      brandEn: 'Dior',
      brandAr: 'ديور',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3348901484589',
      nameEn: 'Dior Homme Intense',
      nameAr: 'ديور أوم إنتنس',
      brandEn: 'Dior',
      brandAr: 'ديور',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3145891073607',
      nameEn: 'Bleu de Chanel EDP',
      nameAr: 'بلو دو شانيل',
      brandEn: 'Chanel',
      brandAr: 'شانيل',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3145891236309',
      nameEn: 'Allure Homme Sport Eau Extrême',
      nameAr: 'ألور أوم سبورت أو إكستريم',
      brandEn: 'Chanel',
      brandAr: 'شانيل',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3614272050358',
      nameEn: 'Y Eau de Parfum',
      nameAr: 'واي أو دو بارفان',
      brandEn: 'Yves Saint Laurent',
      brandAr: 'إيف سان لوران',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3365440378605',
      nameEn: "La Nuit de L'Homme",
      nameAr: 'لا نوي دو لوم',
      brandEn: 'Yves Saint Laurent',
      brandAr: 'إيف سان لوران',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3614272648425',
      nameEn: 'Libre Eau de Parfum',
      nameAr: 'ليبر أو دو بارفان',
      brandEn: 'Yves Saint Laurent',
      brandAr: 'إيف سان لوران',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3614272225718',
      nameEn: 'Stronger With You Intensely',
      nameAr: 'سترونجر ويذ يو إنتنسلي',
      brandEn: 'Emporio Armani',
      brandAr: 'إمبوريو أرماني',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3614273954136',
      nameEn: 'Acqua di Giò Parfum',
      nameAr: 'أكوا دي جيو بارفان',
      brandEn: 'Giorgio Armani',
      brandAr: 'جورجيو أرماني',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '8011003861224',
      nameEn: 'Eros Eau de Parfum',
      nameAr: 'إيروس أو دو بارفان',
      brandEn: 'Versace',
      brandAr: 'فرزاتشي',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '8435415032315',
      nameEn: 'Le Male Le Parfum',
      nameAr: 'لو مال لو بارفان',
      brandEn: 'Jean Paul Gaultier',
      brandAr: 'جان بول غوتييه',
      category: 'Designer',
    ),
    _CatalogEntry(
      barcode: '3346470130548',
      nameEn: "L'Homme Idéal EDP",
      nameAr: 'لوم إيديال أو دو بارفان',
      brandEn: 'Guerlain',
      brandAr: 'جيرلان',
      category: 'Designer',
    ),

    // --- Global Niche ---
    _CatalogEntry(
      barcode: '3508441001114',
      nameEn: 'Aventus',
      nameAr: 'أفينتوس',
      brandEn: 'Creed',
      brandAr: 'كريد',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3508441001053',
      nameEn: 'Silver Mountain Water',
      nameAr: 'سلفر ماونتن ووتر',
      brandEn: 'Creed',
      brandAr: 'كريد',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3700559603116',
      nameEn: 'Baccarat Rouge 540',
      nameAr: 'باكارا روج 540',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'مايسون فرانسيس كوركدجيان',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3700559602485',
      nameEn: 'Oud Satin Mood',
      nameAr: 'عود ساتان مود',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'مايسون فرانسيس كوركدجيان',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '888066000536',
      nameEn: 'Oud Wood',
      nameAr: 'عود وود',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '888066000512',
      nameEn: 'Tuscan Leather',
      nameAr: 'توسكان ليذر',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '888066000451',
      nameEn: 'Tobacco Vanille',
      nameAr: 'توباكو فانيلا',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '888066075145',
      nameEn: 'Ombré Leather',
      nameAr: 'أومبري ليذر',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3700578518002',
      nameEn: 'Layton',
      nameAr: 'لايتون',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3700578503848',
      nameEn: 'Althaïr',
      nameAr: 'ألتير',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3700578502636',
      nameEn: 'Haltane',
      nameAr: 'هالتان',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '8033488155070',
      nameEn: 'XJ 1861 Naxos',
      nameAr: 'ناكسوس 1861',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '8033488156169',
      nameEn: 'Erba Pura',
      nameAr: 'إيربا بورا',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3701415900011',
      nameEn: 'Oud for Greatness',
      nameAr: 'عود فور جريتنس',
      brandEn: 'Initio Parfums Privés',
      brandAr: 'إنيشيو',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3700578521002',
      nameEn: 'Side Effect',
      nameAr: 'سايد إفكت',
      brandEn: 'Initio Parfums Privés',
      brandAr: 'إنيشيو',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '701666310020',
      nameEn: 'Reflection Man',
      nameAr: 'ريفلكشن مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '701666311027',
      nameEn: 'Interlude Man',
      nameAr: 'إنترلود مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '8681008055067',
      nameEn: 'Hacivat',
      nameAr: 'هاشيفات',
      brandEn: 'Nishane',
      brandAr: 'نيشاني',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: '3760265190027',
      nameEn: 'Cedrat Boise',
      nameAr: 'سيدرات بوازيه',
      brandEn: 'Mancera',
      brandAr: 'مانسيرا',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: 'LV-OMBRE-NOMADE',
      nameEn: 'Ombre Nomade',
      nameAr: 'أومبري نوماد',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
      category: 'Niche',
    ),
    _CatalogEntry(
      barcode: 'LV-IMAGINATION',
      nameEn: 'Imagination',
      nameAr: 'إيماجينيشن',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
      category: 'Niche',
    ),

    // --- Gulf & Middle Eastern Houses ---
    _CatalogEntry(
      barcode: '6281101820014',
      nameEn: 'Kalemat',
      nameAr: 'كلمات',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6281101820120',
      nameEn: 'Resala',
      nameAr: 'رسالة',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6281101820458',
      nameEn: 'Diwan',
      nameAr: 'ديوان',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6281102000118',
      nameEn: 'Body Musk',
      nameAr: 'مسك الجسم',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6281102000255',
      nameEn: 'Safari Extreme',
      nameAr: 'سفاري إكستريم',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6287018650012',
      nameEn: 'Dominican Tobacco',
      nameAr: 'توباكو الدومينيكان',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6287018650029',
      nameEn: 'French Tobacco',
      nameAr: 'توباكو الفرنسي',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6287018650036',
      nameEn: 'Blue Oud',
      nameAr: 'بلو عود',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6287025110011',
      nameEn: 'Wild Colt',
      nameAr: 'وايلد كولت',
      brandEn: 'Assaf',
      brandAr: 'عساف',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6287022100334',
      nameEn: 'Reef 33',
      nameAr: 'ريف 33',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '614514331018',
      nameEn: 'Hawas for Him',
      nameAr: 'هوس',
      brandEn: 'Rasasi',
      brandAr: 'الرصاصي',
      category: 'Gulf',
    ),
    _CatalogEntry(
      barcode: '6291108737194',
      nameEn: 'Khamrah',
      nameAr: 'خمرة',
      brandEn: 'Lattafa',
      brandAr: 'لطافة',
      category: 'Gulf',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.isNotEmpty) {
        _hasScanned = true;
        _CatalogEntry? match;
        for (final entry in _catalog) {
          if (entry.barcode == raw) {
            match = entry;
            break;
          }
        }
        Navigator.of(context).pop(
          ScannedPerfumeMatch(
            barcode: raw,
            nameEn: match?.nameEn,
            nameAr: match?.nameAr,
            brandEn: match?.brandEn,
            brandAr: match?.brandAr,
          ),
        );
        break;
      }
    }
  }

  Future<void> _openQuickCatalogSheet() async {
    final isAr = widget.isArabic;
    final selected = await showModalBottomSheet<_CatalogEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141419),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        String query = '';
        String selectedCategory = 'ALL';
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = _catalog.where((item) {
              final catOk =
                  selectedCategory == 'ALL' || item.category == selectedCategory;
              if (!catOk) return false;
              if (query.trim().isEmpty) return true;
              final q = query.trim().toLowerCase();
              return item.nameEn.toLowerCase().contains(q) ||
                  item.nameAr.contains(q) ||
                  item.brandEn.toLowerCase().contains(q) ||
                  item.brandAr.contains(q);
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.82,
              maxChildSize: 0.94,
              minChildSize: 0.5,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    children: [
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        isAr
                            ? 'كتالوج العطور العالمية والخليجية (${_catalog.length})'
                            : 'Global & Gulf Catalog (${_catalog.length})',
                        style: const TextStyle(
                          color: Color(0xFFF5F2EB),
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        style: const TextStyle(color: Color(0xFFF5F2EB)),
                        decoration: InputDecoration(
                          hintText: isAr
                              ? 'ابحث بالاسم أو الدار (مثال: ديور، القرشي، كريد)...'
                              : 'Search by name or house (Dior, Creed, Qurashi)...',
                          hintStyle: const TextStyle(color: Color(0xFFA39E93)),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFFD4AF37),
                          ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (v) => setSheetState(() => query = v),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildCategoryChip(
                              label: isAr ? 'الكل' : 'All',
                              value: 'ALL',
                              current: selectedCategory,
                              onTap: (v) =>
                                  setSheetState(() => selectedCategory = v),
                            ),
                            const SizedBox(width: 8),
                            _buildCategoryChip(
                              label: isAr ? 'خليجية وعربية' : 'Gulf & Oriental',
                              value: 'Gulf',
                              current: selectedCategory,
                              onTap: (v) =>
                                  setSheetState(() => selectedCategory = v),
                            ),
                            const SizedBox(width: 8),
                            _buildCategoryChip(
                              label: isAr ? 'نيش عالمي' : 'Niche',
                              value: 'Niche',
                              current: selectedCategory,
                              onTap: (v) =>
                                  setSheetState(() => selectedCategory = v),
                            ),
                            const SizedBox(width: 8),
                            _buildCategoryChip(
                              label: isAr ? 'ديزاينر' : 'Designer',
                              value: 'Designer',
                              current: selectedCategory,
                              onTap: (v) =>
                                  setSheetState(() => selectedCategory = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Divider(
                            color: Colors.white10,
                            height: 1,
                          ),
                          itemBuilder: (_, index) {
                            final item = filtered[index];
                            return ListTile(
                              title: Text(
                                isAr ? item.nameAr : item.nameEn,
                                style: const TextStyle(
                                  color: Color(0xFFF5F2EB),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                isAr
                                    ? '${item.brandAr} • ${item.nameEn}'
                                    : '${item.brandEn} • ${item.nameAr}',
                                style: const TextStyle(
                                  color: Color(0xFFA39E93),
                                  fontSize: 12,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.add_circle_outline_rounded,
                                color: Color(0xFFD4AF37),
                              ),
                              onTap: () => Navigator.of(sheetContext).pop(item),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );

    if (selected != null && mounted) {
      _hasScanned = true;
      Navigator.of(context).pop(
        ScannedPerfumeMatch(
          barcode: selected.barcode,
          nameEn: selected.nameEn,
          nameAr: selected.nameAr,
          brandEn: selected.brandEn,
          brandAr: selected.brandAr,
        ),
      );
    }
  }

  Widget _buildCategoryChip({
    required String label,
    required String value,
    required String current,
    required ValueChanged<String> onTap,
  }) {
    final active = value == current;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: const Color(0xFFD4AF37),
      backgroundColor: Colors.white.withValues(alpha: 0.08),
      labelStyle: TextStyle(
        color: active ? const Color(0xFF0A0A0D) : const Color(0xFFF5F2EB),
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => onTap(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isArabic ? 'مسح باركود العطر' : 'Scan Perfume Barcode';
    final hint = widget.isArabic
        ? 'وجّه الكاميرا نحو باركود علبة العطر'
        : 'Align the perfume box barcode inside the frame';
    final catalogBtn = widget.isArabic
        ? 'اختر من الكتالوج (${_catalog.length} عطر عالمي وخليجي)'
        : 'Pick from Catalog (${_catalog.length} Perfumes)';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFFF5F2EB),
        title: Text(title),
        actions: [
          IconButton(
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            color: const Color(0xFFD4AF37),
            onPressed: () {
              _controller.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Center(
            child: Container(
              width: 260,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 32,
            left: 20,
            right: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xCC0A0A0D),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0x4DD4AF37)),
                  ),
                  child: Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFF5F2EB),
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _openQuickCatalogSheet,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: const Color(0xFF0A0A0D),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(
                      catalogBtn,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
