import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class OcrPerfumeResult {
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;
  final String? concentrationHint; // edp, edt, extrait, cologne, oil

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

class _KnownScent {
  final String key;
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;

  const _KnownScent({
    required this.key,
    required this.nameEn,
    required this.nameAr,
    required this.brandEn,
    required this.brandAr,
  });
}

/// On-device ML Kit OCR Scanner for Perfume Bottles & Boxes.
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
  String _selectedNameEn = '';
  String _selectedNameAr = '';
  String _selectedBrandEn = '';
  String _selectedBrandAr = '';
  String? _concentrationHint;
  bool _matchedCatalog = false;

  static const List<_KnownHouse> _houses = [
    _KnownHouse('dior', 'Dior', 'ديور'),
    _KnownHouse('chanel', 'Chanel', 'شانيل'),
    _KnownHouse('creed', 'Creed', 'كريد'),
    _KnownHouse('tom ford', 'Tom Ford', 'توم فورد'),
    _KnownHouse('kurkdjian', 'Maison Francis Kurkdjian', 'مايسون فرانسيس كوركدجيان'),
    _KnownHouse('marly', 'Parfums de Marly', 'بارفان دو مارلي'),
    _KnownHouse('xerjoff', 'Xerjoff', 'زيرجوف'),
    _KnownHouse('initio', 'Initio Parfums Privés', 'إنيشيو'),
    _KnownHouse('amouage', 'Amouage', 'أمواج'),
    _KnownHouse('nishane', 'Nishane', 'نيشاني'),
    _KnownHouse('mancera', 'Mancera', 'مانسيرا'),
    _KnownHouse('montale', 'Montale', 'مونتال'),
    _KnownHouse('louis vuitton', 'Louis Vuitton', 'لويس فويتون'),
    _KnownHouse('saint laurent', 'Yves Saint Laurent', 'إيف سان لوران'),
    _KnownHouse('ysl', 'Yves Saint Laurent', 'إيف سان لوران'),
    _KnownHouse('armani', 'Giorgio Armani', 'جورجيو أرماني'),
    _KnownHouse('versace', 'Versace', 'فرزاتشي'),
    _KnownHouse('gaultier', 'Jean Paul Gaultier', 'جان بول غوتييه'),
    _KnownHouse('guerlain', 'Guerlain', 'جيرلان'),
    _KnownHouse('givenchy', 'Givenchy', 'جيفنشي'),
    _KnownHouse('hermes', 'Hermès', 'هيرميس'),
    _KnownHouse('byredo', 'Byredo', 'بايريدو'),
    _KnownHouse('le labo', 'Le Labo', 'لو لابو'),
    _KnownHouse('kilian', 'Kilian Paris', 'كيليان'),
    _KnownHouse('memo', 'Memo Paris', 'ميمو باريس'),
    _KnownHouse('roja', 'Roja Parfums', 'روجا دوف'),
    _KnownHouse('arabian oud', 'Arabian Oud', 'العربية للعود'),
    _KnownHouse('qurashi', 'Abdul Samad Al Qurashi', 'عبدالصمد القرشي'),
    _KnownHouse('ibrahim', 'Ibrahim Al Qurashi', 'إبراهيم القرشي'),
    _KnownHouse('assaf', 'Assaf', 'عساف'),
    _KnownHouse('reef', 'Reef Perfumes', 'ريف للعطور'),
    _KnownHouse('rasasi', 'Rasasi', 'الرصاصي'),
    _KnownHouse('lattafa', 'Lattafa', 'لطافة'),
    _KnownHouse('amouroud', 'Amouroud', 'أمورود'),
  ];

  static const List<_KnownScent> _scents = [
    _KnownScent(
      key: 'sauvage',
      nameEn: 'Sauvage Eau de Parfum',
      nameAr: 'سوفاج أو دو بارفان',
      brandEn: 'Dior',
      brandAr: 'ديور',
    ),
    _KnownScent(
      key: 'bleu de chanel',
      nameEn: 'Bleu de Chanel',
      nameAr: 'بلو دو شانيل',
      brandEn: 'Chanel',
      brandAr: 'شانيل',
    ),
    _KnownScent(
      key: 'aventus',
      nameEn: 'Aventus',
      nameAr: 'أفينتوس',
      brandEn: 'Creed',
      brandAr: 'كريد',
    ),
    _KnownScent(
      key: 'baccarat rouge',
      nameEn: 'Baccarat Rouge 540',
      nameAr: 'باكارا روج 540',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'مايسون فرانسيس كوركدجيان',
    ),
    _KnownScent(
      key: 'oud wood',
      nameEn: 'Oud Wood',
      nameAr: 'عود وود',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _KnownScent(
      key: 'tuscan leather',
      nameEn: 'Tuscan Leather',
      nameAr: 'توسكان ليذر',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _KnownScent(
      key: 'tobacco vanille',
      nameEn: 'Tobacco Vanille',
      nameAr: 'توباكو فانيلا',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _KnownScent(
      key: 'ombre leather',
      nameEn: 'Ombré Leather',
      nameAr: 'أومبري ليذر',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
    ),
    _KnownScent(
      key: 'layton',
      nameEn: 'Layton',
      nameAr: 'لايتون',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
    ),
    _KnownScent(
      key: 'althair',
      nameEn: 'Althaïr',
      nameAr: 'ألتير',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
    ),
    _KnownScent(
      key: 'naxos',
      nameEn: 'XJ 1861 Naxos',
      nameAr: 'ناكسوس 1861',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
    ),
    _KnownScent(
      key: 'erba pura',
      nameEn: 'Erba Pura',
      nameAr: 'إيربا بورا',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
    ),
    _KnownScent(
      key: 'oud for greatness',
      nameEn: 'Oud for Greatness',
      nameAr: 'عود فور جريتنس',
      brandEn: 'Initio Parfums Privés',
      brandAr: 'إنيشيو',
    ),
    _KnownScent(
      key: 'side effect',
      nameEn: 'Side Effect',
      nameAr: 'سايد إفكت',
      brandEn: 'Initio Parfums Privés',
      brandAr: 'إنيشيو',
    ),
    _KnownScent(
      key: 'reflection',
      nameEn: 'Reflection Man',
      nameAr: 'ريفلكشن مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
    ),
    _KnownScent(
      key: 'interlude',
      nameEn: 'Interlude Man',
      nameAr: 'إنترلود مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
    ),
    _KnownScent(
      key: 'hacivat',
      nameEn: 'Hacivat',
      nameAr: 'هاشيفات',
      brandEn: 'Nishane',
      brandAr: 'نيشاني',
    ),
    _KnownScent(
      key: 'cedrat boise',
      nameEn: 'Cedrat Boise',
      nameAr: 'سيدرات بوازيه',
      brandEn: 'Mancera',
      brandAr: 'مانسيرا',
    ),
    _KnownScent(
      key: 'ombre nomade',
      nameEn: 'Ombre Nomade',
      nameAr: 'أومبري نوماد',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
    ),
    _KnownScent(
      key: 'imagination',
      nameEn: 'Imagination',
      nameAr: 'إيماجينيشن',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
    ),
    _KnownScent(
      key: 'kalemat',
      nameEn: 'Kalemat',
      nameAr: 'كلمات',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
    ),
    _KnownScent(
      key: 'resala',
      nameEn: 'Resala',
      nameAr: 'رسالة',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
    ),
    _KnownScent(
      key: 'khamrah',
      nameEn: 'Khamrah',
      nameAr: 'خمرة',
      brandEn: 'Lattafa',
      brandAr: 'لطافة',
    ),
    _KnownScent(
      key: 'hawas',
      nameEn: 'Hawas for Him',
      nameAr: 'هوس',
      brandEn: 'Rasasi',
      brandAr: 'الرصاصي',
    ),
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
    final fullLower = lines.join(' ').toLowerCase();

    // 1. Detect concentration from bottle label
    String? concHint;
    if (fullLower.contains('extrait')) {
      concHint = 'extrait';
    } else if (fullLower.contains('eau de parfum') || fullLower.contains('edp')) {
      concHint = 'edp';
    } else if (fullLower.contains('eau de toilette') ||
        fullLower.contains('edt')) {
      concHint = 'edt';
    } else if (fullLower.contains('cologne')) {
      concHint = 'cologne';
    } else if (fullLower.contains('oil') || fullLower.contains('attar')) {
      concHint = 'oil';
    }

    // 2. Match against known signature scents
    _KnownScent? scentMatch;
    for (final s in _scents) {
      if (fullLower.contains(s.key)) {
        scentMatch = s;
        break;
      }
    }

    if (scentMatch != null) {
      setState(() {
        _detectedLines = lines;
        _selectedNameEn = scentMatch!.nameEn;
        _selectedNameAr = scentMatch.nameAr;
        _selectedBrandEn = scentMatch.brandEn;
        _selectedBrandAr = scentMatch.brandAr;
        _concentrationHint = concHint;
        _matchedCatalog = true;
        _isProcessing = false;
      });
      return;
    }

    // 3. Match house + extract cleanest perfume title line
    _KnownHouse? houseMatch;
    for (final h in _houses) {
      if (fullLower.contains(h.key)) {
        houseMatch = h;
        break;
      }
    }

    final noiseWords = [
      'eau de parfum',
      'eau de toilette',
      'extrait de parfum',
      'natural spray',
      'vaporisateur',
      'made in france',
      'paris',
      'fl.oz',
      '100 ml',
      '50 ml',
      '200 ml',
      'ml',
    ];

    final meaningfulLines = lines.where((line) {
      final low = line.toLowerCase();
      if (RegExp(r'^[0-9\s\.\-\/]+$').hasMatch(low)) return false;
      for (final noise in noiseWords) {
        if (low == noise) return false;
      }
      return true;
    }).toList();

    String fallbackBrandEn = houseMatch?.en ?? '';
    String fallbackBrandAr = houseMatch?.ar ?? '';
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
      _selectedNameEn = fallbackName;
      _selectedNameAr = fallbackName;
      _selectedBrandEn = fallbackBrandEn;
      _selectedBrandAr = fallbackBrandAr;
      _concentrationHint = concHint;
      _matchedCatalog = houseMatch != null;
      _isProcessing = false;
    });
  }

  String _toTitleCase(String input) {
    return input
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) =>
            w[0].toUpperCase() + (w.length > 1 ? w.substring(1).toLowerCase() : ''))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0D),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFFF5F2EB),
          title: Text(
            isAr ? 'قراءة اسم الزجاجة (OCR)' : 'Bottle Label OCR Reader',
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
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    isAr
                        ? 'صوّر واجهة زجاجة العطر أو اختر صورتها لقراءة الاسم والدار تلقائياً'
                        : 'Capture or pick a photo of the perfume bottle label to extract its name & house',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFF5F2EB),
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
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: const Color(0xFF0A0A0D),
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
                            foregroundColor: const Color(0xFFD4AF37),
                            side: const BorderSide(color: Color(0xFFD4AF37)),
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
                child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
              ),
              const SizedBox(height: 12),
              Text(
                isAr
                    ? 'جارٍ قراءة النصوص من الزجاجة...'
                    : 'Reading label text...',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFA39E93)),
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
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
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
                          color: const Color(0xFFD4AF37),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _matchedCatalog
                                ? (isAr
                                    ? 'تم التعرف على العطر من الملصق'
                                    : 'Perfume Matched from Label')
                                : (isAr
                                    ? 'نتيجة القراءة الضوئية'
                                    : 'OCR Extraction Result'),
                            style: const TextStyle(
                              color: Color(0xFFD4AF37),
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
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
                        color: Color(0xFFF5F2EB),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isAr
                          ? 'الدار / الماركة: ${_selectedBrandAr.isNotEmpty ? _selectedBrandAr : "-"}'
                          : 'House / Brand: ${_selectedBrandEn.isNotEmpty ? _selectedBrandEn : "-"}',
                      style: const TextStyle(
                        color: Color(0xFFA39E93),
                        fontSize: 14,
                      ),
                    ),
                    if (_detectedLines.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        isAr
                            ? 'الكلمات المقروءة (اضغط لاعتماد أي كلمة كاسم عطر):'
                            : 'Detected lines (tap any to set as Perfume Name):',
                        style: const TextStyle(
                          color: Color(0xFFA39E93),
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
                                ? const Color(0xFFD4AF37)
                                : Colors.white.withValues(alpha: 0.08),
                            label: Text(
                              formatted,
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF0A0A0D)
                                    : const Color(0xFFF5F2EB),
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
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: const Color(0xFF0A0A0D),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        isAr ? 'اعتماد البيانات وتعبئتها' : 'Use Extracted Details',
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
