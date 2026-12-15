import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/services/gulf_niche_catalog_service.dart';
import '../widgets/catalog_quick_pick_sheet.dart';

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

class _ExactBarcodeEntry {
  final String barcode;
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;

  const _ExactBarcodeEntry({
    required this.barcode,
    required this.nameEn,
    required this.nameAr,
    required this.brandEn,
    required this.brandAr,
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
  String? _detectedUnknownBarcode;
  BarcodeOriginHint? _detectedOrigin;

  static const List<_ExactBarcodeEntry> _exactBarcodes = [
    // --- Global Designer ---
    _ExactBarcodeEntry(
      barcode: '3348901486385',
      nameEn: 'Sauvage Eau de Parfum',
      nameAr: 'سوفاج أو دو بارفان',
      brandEn: 'Dior',
      brandAr: 'ديور',
    ),
    _ExactBarcodeEntry(
      barcode: '3348901567572',
      nameEn: 'Sauvage Elixir',
      nameAr: 'سوفاج إلكسير',
      brandEn: 'Dior',
      brandAr: 'ديور',
    ),
    _ExactBarcodeEntry(
      barcode: '3348901484589',
      nameEn: 'Dior Homme Intense',
      nameAr: 'ديور أوم إنتنس',
      brandEn: 'Dior',
      brandAr: 'ديور',
    ),
    _ExactBarcodeEntry(
      barcode: '3145891073607',
      nameEn: 'Bleu de Chanel EDP',
      nameAr: 'بلو دو شانيل',
      brandEn: 'Chanel',
      brandAr: 'شانيل',
    ),
    _ExactBarcodeEntry(
      barcode: '3145891236309',
      nameEn: 'Allure Homme Sport Eau Extrême',
      nameAr: 'ألور أوم سبورت أو إكستريم',
      brandEn: 'Chanel',
      brandAr: 'شانيل',
    ),
    _ExactBarcodeEntry(
      barcode: '3614272050358',
      nameEn: 'Y Eau de Parfum',
      nameAr: 'واي أو دو بارفان',
      brandEn: 'Yves Saint Laurent',
      brandAr: 'إيف سان لوران',
    ),
    _ExactBarcodeEntry(
      barcode: '3365440378605',
      nameEn: "La Nuit de L'Homme",
      nameAr: 'لا نوي دو لوم',
      brandEn: 'Yves Saint Laurent',
      brandAr: 'إيف سان لوران',
    ),
    _ExactBarcodeEntry(
      barcode: '3614272648425',
      nameEn: 'Libre Intense',
      nameAr: 'ليبر إنتنس',
      brandEn: 'Yves Saint Laurent',
      brandAr: 'إيف سان لوران',
    ),
    _ExactBarcodeEntry(
      barcode: '3614272225718',
      nameEn: 'Stronger With You Intensely',
      nameAr: 'سترونجر ويذ يو إنتنسلي',
      brandEn: 'Emporio Armani',
      brandAr: 'إمبوريو أرماني',
    ),
    _ExactBarcodeEntry(
      barcode: '3614273954136',
      nameEn: 'Acqua di Giò Parfum',
      nameAr: 'أكوا دي جيو بارفان',
      brandEn: 'Giorgio Armani',
      brandAr: 'جورجيو أرماني',
    ),
    _ExactBarcodeEntry(
      barcode: '8011003861224',
      nameEn: 'Eros Eau de Parfum',
      nameAr: 'إيروس أو دو بارفان',
      brandEn: 'Versace',
      brandAr: 'فرزاتشي',
    ),
    _ExactBarcodeEntry(
      barcode: '8435415032315',
      nameEn: 'Le Male Le Parfum',
      nameAr: 'لو مال لو بارفان',
      brandEn: 'Jean Paul Gaultier',
      brandAr: 'جان بول غوتييه',
    ),
    _ExactBarcodeEntry(
      barcode: '3346470130548',
      nameEn: "L'Homme Idéal EDP",
      nameAr: 'لوم إيديال أو دو بارفان',
      brandEn: 'Guerlain',
      brandAr: 'جيرلان',
    ),

    // --- Global Niche ---
    _ExactBarcodeEntry(
      barcode: '3508441001114',
      nameEn: 'Aventus',
      nameAr: 'أفينتوس',
      brandEn: 'Creed',
      brandAr: 'كريد',
    ),
    _ExactBarcodeEntry(
      barcode: '3508441001053',
      nameEn: 'Silver Mountain Water',
      nameAr: 'سلفر ماونتن ووتر',
      brandEn: 'Creed',
      brandAr: 'كريد',
    ),
    _ExactBarcodeEntry(
      barcode: '3700559603116',
      nameEn: 'Baccarat Rouge 540',
      nameAr: 'باكارا روج 540',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'ميسون فرانسيس كوركدجيان',
    ),
    _ExactBarcodeEntry(
      barcode: '3700559602485',
      nameEn: 'Oud Satin Mood',
      nameAr: 'عود ساتان مود',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'ميسون فرانسيس كوركدجيان',
    ),
    _ExactBarcodeEntry(
      barcode: '888066000536',
      nameEn: 'Oud Wood',
      nameAr: 'عود وود',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _ExactBarcodeEntry(
      barcode: '888066000512',
      nameEn: 'Tuscan Leather',
      nameAr: 'توسكان ليذر',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _ExactBarcodeEntry(
      barcode: '888066000451',
      nameEn: 'Tobacco Vanille',
      nameAr: 'توباكو فانيلا',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _ExactBarcodeEntry(
      barcode: '888066075145',
      nameEn: 'Ombré Leather',
      nameAr: 'أومبري ليذر',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _ExactBarcodeEntry(
      barcode: '3700578518002',
      nameEn: 'Layton',
      nameAr: 'لايتون',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
    ),
    _ExactBarcodeEntry(
      barcode: '3700578503848',
      nameEn: 'Althaïr',
      nameAr: 'ألثير',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
    ),
    _ExactBarcodeEntry(
      barcode: '3700578502636',
      nameEn: 'Haltane',
      nameAr: 'هالتان',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
    ),
    _ExactBarcodeEntry(
      barcode: '8033488155070',
      nameEn: 'XJ 1861 Naxos',
      nameAr: 'ناكسوس',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
    ),
    _ExactBarcodeEntry(
      barcode: '8033488156169',
      nameEn: 'Erba Pura',
      nameAr: 'إيربا بورا',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
    ),
    _ExactBarcodeEntry(
      barcode: '3701415900011',
      nameEn: 'Oud for Greatness',
      nameAr: 'عود فور جريتنس',
      brandEn: 'Initio Parfums Privés',
      brandAr: 'إنيشيو',
    ),
    _ExactBarcodeEntry(
      barcode: '3700578521002',
      nameEn: 'Side Effect',
      nameAr: 'سايد إفكت',
      brandEn: 'Initio Parfums Privés',
      brandAr: 'إنيشيو',
    ),
    _ExactBarcodeEntry(
      barcode: '701666310020',
      nameEn: 'Reflection Man',
      nameAr: 'ريفليكشن مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
    ),
    _ExactBarcodeEntry(
      barcode: '701666311027',
      nameEn: 'Interlude Man',
      nameAr: 'إنترلود مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
    ),
    _ExactBarcodeEntry(
      barcode: '8681008055067',
      nameEn: 'Hacivat',
      nameAr: 'هاشيفات',
      brandEn: 'Nishane',
      brandAr: 'نيشاني',
    ),
    _ExactBarcodeEntry(
      barcode: '3760265190027',
      nameEn: 'Cedrat Boise',
      nameAr: 'سيدرات بوازيه',
      brandEn: 'Mancera',
      brandAr: 'مانسيرا',
    ),
    _ExactBarcodeEntry(
      barcode: 'LV-OMBRE-NOMADE',
      nameEn: 'Ombre Nomade',
      nameAr: 'أومبري نوماد',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
    ),
    _ExactBarcodeEntry(
      barcode: 'LV-IMAGINATION',
      nameEn: 'Imagination',
      nameAr: 'إيماجينيشن',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
    ),

    // --- Gulf & Middle Eastern Houses ---
    _ExactBarcodeEntry(
      barcode: '6281101820014',
      nameEn: 'Kalemat',
      nameAr: 'كلمات',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
    ),
    _ExactBarcodeEntry(
      barcode: '6281101820120',
      nameEn: 'Resala',
      nameAr: 'رسالة',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
    ),
    _ExactBarcodeEntry(
      barcode: '6281101820458',
      nameEn: 'Diwan',
      nameAr: 'ديوان',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
    ),
    _ExactBarcodeEntry(
      barcode: '6281102000118',
      nameEn: 'Body Musk',
      nameAr: 'مسك الجسم',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
    ),
    _ExactBarcodeEntry(
      barcode: '6281102000255',
      nameEn: 'Safari Extreme',
      nameAr: 'سفاري إكستريم',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
    ),
    _ExactBarcodeEntry(
      barcode: '6287018650012',
      nameEn: 'Spanish Tobacco',
      nameAr: 'توباكو سبانش',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
    ),
    _ExactBarcodeEntry(
      barcode: '6287018650029',
      nameEn: 'Arabian Tobacco',
      nameAr: 'أرابيان توباكو',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
    ),
    _ExactBarcodeEntry(
      barcode: '6287018650036',
      nameEn: 'Blue Oud',
      nameAr: 'العود الأزرق',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
    ),
    _ExactBarcodeEntry(
      barcode: '6287025110011',
      nameEn: 'Wild Colt',
      nameAr: 'وايلد كولت',
      brandEn: 'Assaf',
      brandAr: 'عساف',
    ),
    _ExactBarcodeEntry(
      barcode: '6287022100334',
      nameEn: 'Reef 33',
      nameAr: 'ريف 33',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
    ),
    _ExactBarcodeEntry(
      barcode: '614514331018',
      nameEn: 'Hawas for Him',
      nameAr: 'هوس للرجال',
      brandEn: 'Rasasi',
      brandAr: 'الرصاصي',
    ),
    _ExactBarcodeEntry(
      barcode: '6291108737194',
      nameEn: 'Khamrah',
      nameAr: 'خمرة',
      brandEn: 'Lattafa',
      brandAr: 'لطافة',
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
      final raw = barcode.rawValue?.trim();
      if (raw == null || raw.isEmpty) continue;

      // 1. Check ATRA's central Gulf & Niche catalog
      final centralMatch = GulfNicheCatalogService.matchByBarcode(raw);
      if (centralMatch != null) {
        _hasScanned = true;
        final f = centralMatch.fragrance;
        Navigator.of(context).pop(
          ScannedPerfumeMatch(
            barcode: raw,
            nameEn: f.nameEn,
            nameAr: f.nameAr,
            brandEn: f.brandEn,
            brandAr: f.brandAr,
          ),
        );
        return;
      }

      // 2. Check exact EAN/UPC reference table
      for (final entry in _exactBarcodes) {
        if (entry.barcode == raw) {
          _hasScanned = true;
          Navigator.of(context).pop(
            ScannedPerfumeMatch(
              barcode: raw,
              nameEn: entry.nameEn,
              nameAr: entry.nameAr,
              brandEn: entry.brandEn,
              brandAr: entry.brandAr,
            ),
          );
          return;
        }
      }

      // 3. Unknown barcode: show live GS1 origin hint & ATRA Library shortcut
      if (_detectedUnknownBarcode != raw) {
        setState(() {
          _detectedUnknownBarcode = raw;
          _detectedOrigin =
              GulfNicheCatalogService.detectOriginFromBarcode(raw);
        });
      }
      break;
    }
  }

  Future<void> _openAtraLibrary({bool gulfOnly = false}) async {
    final picked = await CatalogQuickPickSheet.show(
      context,
      isArabic: widget.isArabic,
      initialGulfOnly: gulfOnly,
    );
    if (picked != null && mounted) {
      _hasScanned = true;
      Navigator.of(context).pop(
        ScannedPerfumeMatch(
          barcode: _detectedUnknownBarcode ?? picked.id,
          nameEn: picked.nameEn,
          nameAr: picked.nameAr,
          brandEn: picked.brandEn,
          brandAr: picked.brandAr,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final catalogCount = GulfNicheCatalogService.entries.length;
    final title = isAr ? 'مسح باركود العطر' : 'Scan Perfume Barcode';
    final hint = isAr
        ? 'وجّه الكاميرا نحو باركود علبة العطر للمطابقة الفورية'
        : 'Align the perfume box barcode inside the frame';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0A0E),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFFF6F3EC),
          title: Text(title),
          actions: [
            IconButton(
              icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
              color: const Color(0xFFD9B24C),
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
                width: 266,
                height: 164,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFD9B24C),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
            Positioned(
              bottom: 28,
              left: 20,
              right: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_detectedUnknownBarcode != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xEB15131A),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFD9B24C).withValues(alpha: 0.7),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.qr_code_2_rounded,
                                color: Color(0xFFEAD07A),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isAr
                                      ? 'تم التقاط الباركود: $_detectedUnknownBarcode'
                                      : 'Barcode detected: $_detectedUnknownBarcode',
                                  style: const TextStyle(
                                    color: Color(0xFFF6F3EC),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_detectedOrigin != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              isAr
                                  ? 'المنشأ: ${_detectedOrigin!.countryAr}'
                                  : 'Origin: ${_detectedOrigin!.countryEn}',
                              style: const TextStyle(
                                color: Color(0xFFEAD07A),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () => _openAtraLibrary(
                                    gulfOnly:
                                        _detectedOrigin?.isGulfOrigin ?? false,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFD9B24C),
                                    foregroundColor: const Color(0xFF0B0A0E),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    (_detectedOrigin?.isGulfOrigin ?? false)
                                        ? (isAr
                                            ? 'تصفح الدور الخليجية'
                                            : 'Browse Gulf Houses')
                                        : (isAr
                                            ? 'اختر من مكتبة عَطْرَا'
                                            : 'Pick in ATRA Library'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () {
                                  _hasScanned = true;
                                  Navigator.of(context).pop(
                                    ScannedPerfumeMatch(
                                      barcode: _detectedUnknownBarcode!,
                                    ),
                                  );
                                },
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
                                  isAr ? 'إدخال يدوي' : 'Manual',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xCC0B0A0E),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0x55D9B24C),
                        ),
                      ),
                      child: Text(
                        hint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFF6F3EC),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openAtraLibrary(),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD9B24C),
                        foregroundColor: const Color(0xFF0B0A0E),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.menu_book_rounded),
                      label: Text(
                        isAr
                            ? 'مكتبة عَطْرَا الجاهزة ($catalogCount عطراً خليجياً ونيش)'
                            : 'ATRA Quick Library ($catalogCount Gulf & Niche)',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
