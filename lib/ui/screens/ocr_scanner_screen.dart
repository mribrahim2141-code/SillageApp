import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/services/gulf_niche_catalog_service.dart';
import '../widgets/catalog_quick_pick_sheet.dart';

class OcrPerfumeResult {
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;
  final String? concentrationHint; // edp, edt, parfum, extrait, oil

  const OcrPerfumeResult({
    required this.nameEn,
    required this.nameAr,
    required this.brandEn,
    required this.brandAr,
    this.concentrationHint,
  });
}

class _KnownHouse {
  final String key;
  final String en;
  final String ar;

  const _KnownHouse(this.key, this.en, this.ar);
}

/// On-device ML Kit OCR Scanner for Perfume Bottles & Boxes connected to ATRA's
/// 75-fragrance Gulf & Niche catalog.
class OcrScannerScreen extends StatefulWidget {
  final bool isArabic;

  const OcrScannerScreen({super.key, this.isArabic = true});

  @override
  State<OcrScannerScreen> createState() => _OcrScannerScreenState();
}

class _OcrScannerScreenState extends State<OcrScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  File? _capturedImage;
  bool _isProcessing = false;
  List<String> _detectedLines = [];
  List<CatalogMatchResult> _catalogMatches = const [];
  String _selectedNameEn = '';
  String _selectedNameAr = '';
  String _selectedBrandEn = '';
  String _selectedBrandAr = '';
  String? _concentrationHint;
  int? _matchConfidence;
  bool _matchedCatalog = false;

  static const List<_KnownHouse> _houses = [
    // Gulf & Middle Eastern Houses
    _KnownHouse('ibrahim al qurashi', 'Ibrahim Al Qurashi', 'إبراهيم القرشي'),
    _KnownHouse('ibraq', 'Ibrahim Al Qurashi', 'إبراهيم القرشي'),
    _KnownHouse('ibrahim', 'Ibrahim Al Qurashi', 'إبراهيم القرشي'),
    _KnownHouse('abdul samad', 'Abdul Samad Al Qurashi', 'عبدالصمد القرشي'),
    _KnownHouse('qurashi', 'Abdul Samad Al Qurashi', 'عبدالصمد القرشي'),
    _KnownHouse('arabian oud', 'Arabian Oud', 'العربية للعود'),
    _KnownHouse('assaf', 'Assaf', 'عساف'),
    _KnownHouse('reef', 'Reef Perfumes', 'ريف للعطور'),
    _KnownHouse('laverne', 'Laverne', 'لافيرن'),
    _KnownHouse('al majed', 'Al Majed for Oud', 'الماجد للعود'),
    _KnownHouse('majed', 'Al Majed for Oud', 'الماجد للعود'),
    _KnownHouse('gissah', 'Gissah', 'قصة'),
    _KnownHouse('dukhoon', 'Dukhoon Al Emaratiah', 'دخون الإماراتية'),
    _KnownHouse('dakheel', 'Al Dakheel Oud', 'الدخيل للعود'),
    _KnownHouse('rasasi', 'Rasasi', 'الرصاصي'),
    _KnownHouse('ajmal', 'Ajmal', 'أجمل'),
    _KnownHouse('lattafa', 'Lattafa', 'لطافة'),
    _KnownHouse('amouage', 'Amouage', 'أمواج'),
    // Global Niche & Designer Houses
    _KnownHouse('xerjoff', 'Xerjoff', 'زيرجوف'),
    _KnownHouse('marly', 'Parfums de Marly', 'بارفان دو مارلي'),
    _KnownHouse('creed', 'Creed', 'كريد'),
    _KnownHouse('kurkdjian', 'Maison Francis Kurkdjian', 'ميسون فرانسيس كوركدجيان'),
    _KnownHouse('nishane', 'Nishane', 'نيشاني'),
    _KnownHouse('initio', 'Initio Parfums Privés', 'إنيشيو'),
    _KnownHouse('louis vuitton', 'Louis Vuitton', 'لويس فويتون'),
    _KnownHouse('tom ford', 'Tom Ford', 'توم فورد'),
    _KnownHouse('dior', 'Dior', 'ديور'),
    _KnownHouse('chanel', 'Chanel', 'شانيل'),
    _KnownHouse('saint laurent', 'Yves Saint Laurent', 'إيف سان لوران'),
    _KnownHouse('ysl', 'Yves Saint Laurent', 'إيف سان لوران'),
    _KnownHouse('kilian', 'Kilian', 'كيليان'),
    _KnownHouse('mancera', 'Mancera', 'مانسيرا'),
    _KnownHouse('montale', 'Montale', 'مونتال'),
    _KnownHouse('armani', 'Giorgio Armani', 'جورجيو أرماني'),
    _KnownHouse('versace', 'Versace', 'فرزاتشي'),
    _KnownHouse('gaultier', 'Jean Paul Gaultier', 'جان بول غوتييه'),
    _KnownHouse('guerlain', 'Guerlain', 'جيرلان'),
    _KnownHouse('givenchy', 'Givenchy', 'جيفنشي'),
    _KnownHouse('hermes', 'Hermès', 'هيرميس'),
    _KnownHouse('byredo', 'Byredo', 'بايريدو'),
    _KnownHouse('le labo', 'Le Labo', 'لو لابو'),
    _KnownHouse('memo', 'Memo Paris', 'ميمو باريس'),
    _KnownHouse('roja', 'Roja Parfums', 'روجا دوف'),
  ];

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _scanFromSource(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 92,
        maxWidth: 1600,
      );
      if (picked == null || !mounted) return;

      final file = File(picked.path);
      setState(() {
        _capturedImage = file;
        _isProcessing = true;
        _detectedLines = [];
        _catalogMatches = const [];
        _matchConfidence = null;
        _matchedCatalog = false;
      });

      final inputImage = InputImage.fromFilePath(file.path);
      final recognized = await _textRecognizer.processImage(inputImage);

      final List<String> lines = [];
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          final clean = line.text.trim();
          if (clean.length >= 2) {
            lines.add(clean);
          }
        }
      }

      _analyzeRecognizedLines(lines);
    } catch (_) {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _analyzeRecognizedLines(List<String> lines) {
    final fullText = lines.join(' ');
    final fullLower = fullText.toLowerCase();

    // 1. Detect concentration from bottle label
    String? concHint;
    if (fullLower.contains('extrait')) {
      concHint = 'extrait';
    } else if (fullLower.contains('eau de parfum') ||
        fullLower.contains('edp')) {
      concHint = 'edp';
    } else if (fullLower.contains('eau de toilette') ||
        fullLower.contains('edt')) {
      concHint = 'edt';
    } else if (fullLower.contains('oil') ||
        fullLower.contains('attar') ||
        fullLower.contains('dehn') ||
        fullLower.contains('tola')) {
      concHint = 'oil';
    } else if (fullLower.contains('parfum')) {
      concHint = 'parfum';
    }

    // 2. Match against ATRA's 75 Gulf & Niche offline catalog
    final catalogMatches = GulfNicheCatalogService.matchFromOcrText(
      fullText,
      limit: 3,
    );

    final noiseWords = {
      'eau de parfum',
      'eau de toilette',
      'extrait de parfum',
      'natural spray',
      'vaporisateur',
      'made in france',
      'made in ksa',
      'made in uae',
      'paris',
      'fl.oz',
      '100 ml',
      '50 ml',
      '75 ml',
      '200 ml',
      'ml',
    };

    final meaningfulLines = lines.where((line) {
      final low = line.toLowerCase();
      if (RegExp(r'^[0-9\s\.\-\/]+$').hasMatch(low)) return false;
      return !noiseWords.contains(low);
    }).toList(growable: false);

    if (catalogMatches.isNotEmpty) {
      final best = catalogMatches.first;
      final f = best.fragrance;
      setState(() {
        _detectedLines = meaningfulLines;
        _catalogMatches = catalogMatches;
        _selectedNameEn = f.nameEn;
        _selectedNameAr = f.nameAr;
        _selectedBrandEn = f.brandEn;
        _selectedBrandAr = f.brandAr;
        _concentrationHint = concHint ?? f.concentrationCode.toLowerCase();
        _matchConfidence = best.confidence;
        _matchedCatalog = true;
        _isProcessing = false;
      });
      return;
    }

    // 3. Fallback: match house + extract cleanest perfume title line
    _KnownHouse? houseMatch;
    for (final h in _houses) {
      if (fullLower.contains(h.key)) {
        houseMatch = h;
        break;
      }
    }

    final fallbackBrandEn = houseMatch?.en ?? '';
    final fallbackBrandAr = houseMatch?.ar ?? '';
    String fallbackName = '';

    for (final candidate in meaningfulLines) {
      final low = candidate.toLowerCase();
      if (houseMatch != null && low.contains(houseMatch.key)) {
        continue;
      }
      fallbackName = _toTitleCase(candidate);
      break;
    }

    if (fallbackName.isEmpty && meaningfulLines.isNotEmpty) {
      fallbackName = _toTitleCase(meaningfulLines.first);
    }

    setState(() {
      _detectedLines = meaningfulLines;
      _catalogMatches = const [];
      _selectedNameEn = fallbackName;
      _selectedNameAr = fallbackName;
      _selectedBrandEn = fallbackBrandEn;
      _selectedBrandAr = fallbackBrandAr;
      _concentrationHint = concHint;
      _matchConfidence = null;
      _matchedCatalog = houseMatch != null;
      _isProcessing = false;
    });
  }

  void _selectCatalogCandidate(CatalogMatchResult candidate) {
    final f = candidate.fragrance;
    setState(() {
      _selectedNameEn = f.nameEn;
      _selectedNameAr = f.nameAr;
      _selectedBrandEn = f.brandEn;
      _selectedBrandAr = f.brandAr;
      _concentrationHint = f.concentrationCode.toLowerCase();
      _matchConfidence = candidate.confidence;
      _matchedCatalog = true;
    });
  }

  Future<void> _pickFromAtraLibrary() async {
    final picked = await CatalogQuickPickSheet.show(
      context,
      isArabic: widget.isArabic,
      initialQuery: _selectedBrandEn.isNotEmpty ? _selectedBrandEn : '',
    );
    if (picked != null && mounted) {
      Navigator.of(context).pop(
        OcrPerfumeResult(
          nameEn: picked.nameEn,
          nameAr: picked.nameAr,
          brandEn: picked.brandEn,
          brandAr: picked.brandAr,
          concentrationHint: picked.concentrationCode.toLowerCase(),
        ),
      );
    }
  }

  String _toTitleCase(String input) {
    return input
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map(
          (w) =>
              w[0].toUpperCase() +
              (w.length > 1 ? w.substring(1).toLowerCase() : ''),
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0A0E),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFFF6F3EC),
          title: Text(
            isAr ? 'قراءة ملصق الزجاجة (OCR)' : 'Bottle Label OCR Reader',
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFD9B24C).withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    isAr
                        ? 'صوّر واجهة الزجاجة أو اختر صورتها لقراءة الاسم والدار ومطابقتها فوراً مع مكتبة عَطْرَا'
                        : 'Capture or pick a photo of the bottle label to extract & match with ATRA Library',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFF6F3EC),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isProcessing
                              ? null
                              : () => _scanFromSource(ImageSource.camera),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFD9B24C),
                            foregroundColor: const Color(0xFF0B0A0E),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: Text(
                            isAr ? 'تصوير الزجاجة' : 'Camera',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isProcessing
                              ? null
                              : () => _scanFromSource(ImageSource.gallery),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFEAD07A),
                            side: const BorderSide(color: Color(0xFFD9B24C)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(
                            isAr ? 'من المعرض' : 'Gallery',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: _isProcessing ? null : _pickFromAtraLibrary,
                      icon: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: Color(0xFFEAD07A),
                      ),
                      label: Text(
                        isAr
                            ? 'أو اختر مباشرة من مكتبة عَطْرَا (${GulfNicheCatalogService.entries.length} عطراً)'
                            : 'Or pick directly from ATRA Library (${GulfNicheCatalogService.entries.length} scents)',
                        style: const TextStyle(
                          color: Color(0xFFEAD07A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_capturedImage != null) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(
                  _capturedImage!,
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],

            if (_isProcessing) ...[
              const SizedBox(height: 28),
              const Center(
                child: CircularProgressIndicator(color: Color(0xFFD9B24C)),
              ),
              const SizedBox(height: 12),
              Text(
                isAr
                    ? 'جارٍ قراءة الملصق ومطابقته مع مكتبة عَطْرَا...'
                    : 'Reading label & matching with ATRA Library...',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFA8A196)),
              ),
            ],

            if (!_isProcessing && _capturedImage != null) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFD9B24C).withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _matchedCatalog
                              ? Icons.verified_rounded
                              : Icons.document_scanner_rounded,
                          color: const Color(0xFFD9B24C),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _matchedCatalog
                                ? (isAr
                                    ? 'تمت المطابقة مع مكتبة عَطْرَا'
                                    : 'Matched with ATRA Library')
                                : (isAr
                                    ? 'نتيجة القراءة الضوئية'
                                    : 'OCR Extraction Result'),
                            style: const TextStyle(
                              color: Color(0xFFEAD07A),
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (_matchConfidence != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD9B24C)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFD9B24C),
                              ),
                            ),
                            child: Text(
                              '$_matchConfidence%',
                              style: const TextStyle(
                                color: Color(0xFFEAD07A),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isAr
                          ? 'اسم العطر: ${_selectedNameAr.isNotEmpty ? _selectedNameAr : "-"}'
                          : 'Perfume: ${_selectedNameEn.isNotEmpty ? _selectedNameEn : "-"}',
                      style: const TextStyle(
                        color: Color(0xFFF6F3EC),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isAr
                          ? 'الدار / العلامة: ${_selectedBrandAr.isNotEmpty ? _selectedBrandAr : "-"}'
                          : 'House / Brand: ${_selectedBrandEn.isNotEmpty ? _selectedBrandEn : "-"}',
                      style: const TextStyle(
                        color: Color(0xFFA8A196),
                        fontSize: 14,
                      ),
                    ),

                    if (_catalogMatches.length > 1) ...[
                      const SizedBox(height: 14),
                      Text(
                        isAr
                            ? 'أقرب المطابقات في مكتبة عَطْرَا (اضغط للتبديل):'
                            : 'Closest matches in ATRA Library (tap to switch):',
                        style: const TextStyle(
                          color: Color(0xFFA8A196),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _catalogMatches.map((match) {
                          final f = match.fragrance;
                          final isSelected = _selectedNameEn == f.nameEn &&
                              _selectedBrandEn == f.brandEn;
                          return ChoiceChip(
                            label: Text(
                              '${f.localizedName(isAr)} • ${match.confidence}%',
                            ),
                            selected: isSelected,
                            selectedColor: const Color(0xFFD9B24C),
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.08),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? const Color(0xFF0B0A0E)
                                  : const Color(0xFFF6F3EC),
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => _selectCatalogCandidate(match),
                          );
                        }).toList(growable: false),
                      ),
                    ],

                    if (_detectedLines.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        isAr
                            ? 'النصوص المقروءة (اضغط لاعتماد أي سطر كاسم عطر):'
                            : 'Detected lines (tap any to set as Perfume Name):',
                        style: const TextStyle(
                          color: Color(0xFFA8A196),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _detectedLines.map((line) {
                          final formatted = _toTitleCase(line);
                          final isSelected = _selectedNameEn == formatted;
                          return ActionChip(
                            backgroundColor: isSelected
                                ? const Color(0xFFD9B24C)
                                : Colors.white.withValues(alpha: 0.08),
                            label: Text(
                              formatted,
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF0B0A0E)
                                    : const Color(0xFFF6F3EC),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _selectedNameEn = formatted;
                                _selectedNameAr = formatted;
                              });
                            },
                          );
                        }).toList(growable: false),
                      ),
                    ],

                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _selectedNameEn.isEmpty
                          ? null
                          : () {
                              Navigator.of(context).pop(
                                OcrPerfumeResult(
                                  nameEn: _selectedNameEn,
                                  nameAr: _selectedNameAr.isNotEmpty
                                      ? _selectedNameAr
                                      : _selectedNameEn,
                                  brandEn: _selectedBrandEn,
                                  brandAr: _selectedBrandAr.isNotEmpty
                                      ? _selectedBrandAr
                                      : _selectedBrandEn,
                                  concentrationHint: _concentrationHint,
                                ),
                              );
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD9B24C),
                        foregroundColor: const Color(0xFF0B0A0E),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        isAr
                            ? 'اعتماد البيانات وتعبئة الهرم العطري'
                            : 'Use Details & Auto-Fill Notes',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
