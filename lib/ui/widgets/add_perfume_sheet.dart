import 'package:flutter/material.dart';

import '../../data/services/gulf_niche_catalog_service.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../../l10n/note_translations.dart';
import '../screens/barcode_scanner_screen.dart';
import '../screens/ocr_scanner_screen.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import 'catalog_quick_pick_sheet.dart';

/// Modal bottom sheet allowing users to add a new fragrance to their SQLite wardrobe
/// via ATRA's 75-scent offline Gulf & Niche library, Barcode scanner, Camera OCR, or manual entry.
class AddPerfumeSheet extends StatefulWidget {
  const AddPerfumeSheet({super.key});

  @override
  State<AddPerfumeSheet> createState() => _AddPerfumeSheetState();
}

class _AddPerfumeSheetState extends State<AddPerfumeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameEnController = TextEditingController();
  final _nameArController = TextEditingController();
  final _brandEnController = TextEditingController();
  final _brandArController = TextEditingController();
  final _sizeController = TextEditingController(text: '100');
  final _remainingController = TextEditingController(text: '100');
  final _topNotesController = TextEditingController(text: 'Bergamot, Saffron');
  final _heartNotesController = TextEditingController(text: 'Turkish Rose, Oud');
  final _baseNotesController = TextEditingController(text: 'Amber, Sandalwood');

  PerfumeConcentration _concentration = PerfumeConcentration.edp;
  OlfactoryFamily _family = OlfactoryFamily.woodyOud;
  int _selectedColorHex = 0xFFD4AF37;
  final Set<String> _selectedSeasons = {'Autumn', 'Winter'};
  bool _isSaving = false;
  String? _scanFeedback;
  bool _scanMatched = false;
  bool _showCatalogShortcutInFeedback = false;
  String _quickCatalogQuery = '';
  bool _quickCatalogGulfOnly = false;

  static const List<(int hex, String nameEn, String nameAr)> _liquidSwatches = [
    (0xFFD4AF37, 'Amber Gold', 'ذهبي عنبري'),
    (0xFFB8864B, 'Warm Oud', 'عود دافئ'),
    (0xFFC84B31, 'Crimson Saffron', 'زعفران قرمزي'),
    (0xFF6B3E17, 'Aged Attar', 'دهن معتّق'),
    (0xFFE6D59A, 'Champagne Mist', 'شامبانيا فاتح'),
    (0xFF39A7B8, 'Azure Citrus', 'أزرق حمضي'),
    (0xFFB03A5B, 'Velvet Rose', 'ورد مخملي'),
    (0xFF3C5388, 'Midnight Indigo', 'نيلي ليلي'),
  ];

  static const List<String> _allSeasons = [
    'Spring',
    'Summer',
    'Autumn',
    'Winter',
  ];

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _brandEnController.dispose();
    _brandArController.dispose();
    _sizeController.dispose();
    _remainingController.dispose();
    _topNotesController.dispose();
    _heartNotesController.dispose();
    _baseNotesController.dispose();
    super.dispose();
  }

  OlfactoryFamily _mapFamilyHint(String hint) {
    switch (hint.trim().toLowerCase()) {
      case 'woody_oud':
        return OlfactoryFamily.woodyOud;
      case 'amber_spicy':
        return OlfactoryFamily.amberOriental;
      case 'floral_musk':
        return OlfactoryFamily.floral;
      case 'fresh_citrus':
        return OlfactoryFamily.citrus;
      case 'spicy':
        return OlfactoryFamily.spicy;
      case 'aromatic':
        return OlfactoryFamily.aromatic;
      case 'leather':
        return OlfactoryFamily.leather;
      case 'gourmand':
        return OlfactoryFamily.gourmand;
      default:
        return OlfactoryFamily.fromCode(hint);
    }
  }

  int _resolveSwatchColor(int rawHex) {
    for (final swatch in _liquidSwatches) {
      if (swatch.$1 == rawHex) return rawHex;
    }
    return 0xFFD4AF37;
  }

  void _applyCatalogFragrance(
    CatalogFragrance item, {
    required String feedback,
    PerfumeConcentration? concentrationOverride,
  }) {
    setState(() {
      _nameEnController.text = item.nameEn;
      _nameArController.text = item.nameAr;
      _brandEnController.text = item.brandEn;
      _brandArController.text = item.brandAr;
      _concentration = concentrationOverride ??
          PerfumeConcentration.fromCode(item.concentrationCode);
      _family = _mapFamilyHint(item.familyHint);
      _sizeController.text = item.defaultSizeMl.toString();
      _remainingController.text = item.defaultSizeMl.toString();
      _selectedColorHex = _resolveSwatchColor(item.liquidColorHex);
      _selectedSeasons
        ..clear()
        ..addAll(
          item.idealSeasons.isNotEmpty
              ? item.idealSeasons
              : const ['Autumn', 'Winter'],
        );
      _topNotesController.text = item.topNotes.join(', ');
      _heartNotesController.text = item.heartNotes.join(', ');
      _baseNotesController.text = item.baseNotes.join(', ');
      _scanMatched = true;
      _scanFeedback = feedback;
      _showCatalogShortcutInFeedback = false;
      _quickCatalogQuery = '';
      _quickCatalogGulfOnly = false;
    });
  }

  PerfumeConcentration? _parseConcentrationHint(String? rawHint) {
    if (rawHint == null || rawHint.trim().isEmpty) return null;
    final hint = rawHint.trim().toLowerCase();
    for (final c in PerfumeConcentration.values) {
      if (c.name.toLowerCase().contains(hint) ||
          c.code.toLowerCase().contains(hint)) {
        return c;
      }
    }
    return null;
  }

  Future<void> _openCatalogQuickPick(
    bool isArabic, {
    String initialQuery = '',
    bool gulfOnly = false,
  }) async {
    final picked = await CatalogQuickPickSheet.show(
      context,
      isArabic: isArabic,
      initialQuery: initialQuery,
      initialGulfOnly: gulfOnly,
    );
    if (picked == null || !mounted) return;

    _applyCatalogFragrance(
      picked,
      feedback: isArabic
          ? 'تمت تعبئة بيانات (${picked.nameAr}) والهرم العطري بالكامل من مكتبة عَطْرَا'
          : 'Auto-filled (${picked.nameEn}) & full olfactory pyramid from ATRA Library',
    );
  }

  Future<void> _openBarcodeScanner(bool isArabic) async {
    final result = await Navigator.of(context).push<ScannedPerfumeMatch>(
      MaterialPageRoute(
        builder: (_) => BarcodeScannerScreen(isArabic: isArabic),
      ),
    );
    if (result == null || !mounted) return;

    // 1. Direct barcode match in ATRA's offline Gulf & Niche catalog
    final catalogBarcodeMatch =
        GulfNicheCatalogService.matchByBarcode(result.barcode);
    if (catalogBarcodeMatch != null) {
      final f = catalogBarcodeMatch.fragrance;
      _applyCatalogFragrance(
        f,
        feedback: isArabic
            ? 'تمت مطابقة الباركود تلقائياً (${f.nameAr} • ${result.barcode})'
            : 'Barcode matched in ATRA Library (${f.nameEn} • ${result.barcode})',
      );
      return;
    }

    // 2. Scanner returned a name/brand — enrich full notes & metadata from ATRA catalog
    if (result.nameEn != null && result.nameEn!.isNotEmpty) {
      final combined = [
        result.nameEn ?? '',
        result.nameAr ?? '',
        result.brandEn ?? '',
        result.brandAr ?? '',
      ].join(' ');
      final enriched =
          GulfNicheCatalogService.matchFromOcrText(combined, limit: 1);
      if (enriched.isNotEmpty && enriched.first.confidence >= 45) {
        final f = enriched.first.fragrance;
        _applyCatalogFragrance(
          f,
          feedback: isArabic
              ? 'تم التعرف على (${f.nameAr}) وتعبئة هرمه العطري (${result.barcode})'
              : 'Matched (${f.nameEn}) & enriched full notes (${result.barcode})',
        );
        return;
      }

      setState(() {
        _nameEnController.text = result.nameEn!;
        _nameArController.text = result.nameAr ?? result.nameEn!;
        _brandEnController.text = result.brandEn ?? '';
        _brandArController.text = result.brandAr ?? result.brandEn ?? '';
        _scanMatched = true;
        _showCatalogShortcutInFeedback = false;
        _scanFeedback = isArabic
            ? 'تم التعرف على العطر تلقائياً (${result.barcode})'
            : 'Perfume matched automatically (${result.barcode})';
      });
      return;
    }

    // 3. Unknown barcode — detect GS1 country origin and offer filtered ATRA Library pick
    final origin =
        GulfNicheCatalogService.detectOriginFromBarcode(result.barcode);
    setState(() {
      _scanMatched = false;
      _showCatalogShortcutInFeedback = true;
      _quickCatalogQuery = '';
      _quickCatalogGulfOnly = origin?.isGulfOrigin ?? false;
      if (origin != null) {
        _scanFeedback = isArabic
            ? 'الباركود (${result.barcode}) • المنشأ: ${origin.countryAr} — اختره سريعاً من مكتبة عَطْرَا أو أكمله يدوياً'
            : 'Barcode (${result.barcode}) • Origin: ${origin.countryEn} — pick from ATRA Library or enter manually';
      } else {
        _scanFeedback = isArabic
            ? 'تم مسح الباركود (${result.barcode}) — اختر العطر من مكتبة عَطْرَا أو أكمل بياناته أدناه'
            : 'Barcode scanned (${result.barcode}) — pick from ATRA Library or enter details below';
      }
    });
  }

  Future<void> _openOcrScanner(bool isArabic) async {
    final result = await Navigator.of(context).push<OcrPerfumeResult>(
      MaterialPageRoute(
        builder: (_) => OcrScannerScreen(isArabic: isArabic),
      ),
    );
    if (result == null || !mounted) return;

    final parsedConc = _parseConcentrationHint(result.concentrationHint);
    final combinedOcr = [
      result.nameEn,
      result.nameAr,
      result.brandEn,
      result.brandAr,
    ].join(' ').trim();

    final matches =
        GulfNicheCatalogService.matchFromOcrText(combinedOcr, limit: 1);

    if (matches.isNotEmpty && matches.first.confidence >= 45) {
      final f = matches.first.fragrance;
      _applyCatalogFragrance(
        f,
        concentrationOverride: parsedConc,
        feedback: isArabic
            ? 'تمت مطابقة الزجاجة (${f.nameAr} — ثقة ${matches.first.confidence}%) وتعبئة الهرم العطري بالكامل'
            : 'OCR matched (${f.nameEn} — ${matches.first.confidence}% confidence) with full notes',
      );
      return;
    }

    setState(() {
      _nameEnController.text = result.nameEn;
      _nameArController.text = result.nameAr;
      if (result.brandEn.isNotEmpty) {
        _brandEnController.text = result.brandEn;
        _brandArController.text = result.brandAr;
      }
      if (parsedConc != null) {
        _concentration = parsedConc;
      }
      _scanMatched = true;
      _showCatalogShortcutInFeedback = true;
      _quickCatalogGulfOnly = false;
      _quickCatalogQuery =
          result.nameEn.isNotEmpty ? result.nameEn : result.brandEn;
      _scanFeedback = isArabic
          ? 'تمت قراءة الملصق بالكاميرا — يمكنك مطابقته مع مكتبة عَطْرَا لتعبئة النوتات تلقائياً'
          : 'Label read via OCR — tap below to match notes from ATRA Library';
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        builder: (context, scrollController) {
          return SafeArea(
            top: false,
            child: Form(
              key: _formKey,
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.secondaryText.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            strings.addPerfumeTitle,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: strings.cancel,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Quick Pick from ATRA's 75 Gulf & Niche Offline Library
                  FilledButton.icon(
                    onPressed: () => _openCatalogQuickPick(strings.isArabic),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(
                      strings.isArabic
                          ? 'اختيار سريع من مكتبة عَطْرَا (${GulfNicheCatalogService.entries.length} عطراً خليجياً ونيش)'
                          : 'Quick Pick from ATRA Library (${GulfNicheCatalogService.entries.length} Scents)',
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Barcode & Bottle OCR Scanner Row
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _openBarcodeScanner(strings.isArabic),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 13,
                              horizontal: 8,
                            ),
                            side: BorderSide(
                              color: palette.primaryAccent,
                              width: 1.2,
                            ),
                            foregroundColor: palette.accentText,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 18,
                          ),
                          label: Text(
                            strings.isArabic ? 'مسح الباركود' : 'Barcode',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openOcrScanner(strings.isArabic),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 13,
                              horizontal: 8,
                            ),
                            side: BorderSide(
                              color: palette.primaryAccent,
                              width: 1.2,
                            ),
                            foregroundColor: palette.accentText,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(
                            Icons.document_scanner_outlined,
                            size: 18,
                          ),
                          label: Text(
                            strings.isArabic
                                ? 'قراءة الزجاجة OCR'
                                : 'Bottle OCR',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_scanFeedback != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: (_scanMatched
                                ? palette.primaryAccent
                                : palette.secondaryText)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: (_scanMatched
                                  ? palette.primaryAccent
                                  : palette.secondaryText)
                              .withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _scanMatched
                                    ? Icons.verified_rounded
                                    : Icons.info_outline_rounded,
                                size: 18,
                                color: _scanMatched
                                    ? palette.accentText
                                    : palette.secondaryText,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _scanFeedback!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                          if (_showCatalogShortcutInFeedback) ...[
                            const SizedBox(height: 8),
                            ActionChip(
                              avatar: Icon(
                                Icons.search_rounded,
                                size: 16,
                                color: palette.accentText,
                              ),
                              label: Text(
                                _quickCatalogGulfOnly
                                    ? (strings.isArabic
                                        ? 'تصفح الدور الخليجية في مكتبة عَطْرَا'
                                        : 'Browse Gulf Houses in ATRA Library')
                                    : (strings.isArabic
                                        ? 'مطابقة من مكتبة عَطْرَا'
                                        : 'Match in ATRA Library'),
                              ),
                              onPressed: () => _openCatalogQuickPick(
                                strings.isArabic,
                                initialQuery: _quickCatalogQuery,
                                gulfOnly: _quickCatalogGulfOnly,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameEnController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: strings.perfumeNameEn,
                      prefixIcon: const Icon(Icons.local_florist_outlined),
                    ),
                    validator: (value) {
                      if ((value == null || value.trim().isEmpty) &&
                          _nameArController.text.trim().isEmpty) {
                        return strings.requiredFieldError;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameArController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: strings.perfumeNameAr,
                      prefixIcon: const Icon(Icons.translate_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _brandEnController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: strings.brandNameEn,
                      prefixIcon: const Icon(Icons.diamond_outlined),
                    ),
                    validator: (value) {
                      if ((value == null || value.trim().isEmpty) &&
                          _brandArController.text.trim().isEmpty) {
                        return strings.requiredFieldError;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _brandArController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: strings.brandNameAr,
                      prefixIcon: const Icon(Icons.workspace_premium_outlined),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.concentrationLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: PerfumeConcentration.values.map((c) {
                      final selected = _concentration == c;
                      return ChoiceChip(
                        label: Text(c.localizedShort(strings.isArabic)),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _concentration = c;
                            if (c == PerfumeConcentration.oil &&
                                _sizeController.text == '100') {
                              _sizeController.text = '12';
                              _remainingController.text = '12';
                            }
                          });
                        },
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.familyLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: OlfactoryFamily.values.map((f) {
                      return ChoiceChip(
                        label: Text(f.localizedLabel(strings.isArabic)),
                        selected: _family == f,
                        onSelected: (_) => setState(() => _family = f),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _sizeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: strings.bottleSizeLabel,
                          ),
                          validator: (v) {
                            final parsed = int.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return strings.invalidNumberError;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _remainingController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: strings.remainingLabel,
                          ),
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed < 0) {
                              return strings.invalidNumberError;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.liquidColorLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _liquidSwatches.map((swatch) {
                      final isSelected = _selectedColorHex == swatch.$1;
                      final colorLabel =
                          strings.isArabic ? swatch.$3 : swatch.$2;
                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label: colorLabel,
                        child: InkWell(
                          onTap: () =>
                              setState(() => _selectedColorHex = swatch.$1),
                          borderRadius: BorderRadius.circular(24),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: isSelected ? 40 : 34,
                                height: isSelected ? 40 : 34,
                                decoration: BoxDecoration(
                                  color: Color(swatch.$1),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? palette.primaryText
                                        : palette.specularBorderStart,
                                    width: isSelected ? 2.5 : 1.0,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 20,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.idealSeasons,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allSeasons.map((season) {
                      final selected = _selectedSeasons.contains(season);
                      return FilterChip(
                        label: Text(
                          NoteTranslations.localizeSeason(
                            season,
                            strings.isArabic,
                          ),
                        ),
                        selected: selected,
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedSeasons.add(season);
                            } else if (_selectedSeasons.length > 1) {
                              _selectedSeasons.remove(season);
                            }
                          });
                        },
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 18),
                  _buildNotesInput(
                    label: strings.topNotesLabel,
                    hint: strings.notesInputHint,
                    controller: _topNotesController,
                    suggestions: NoteTranslations.quickPickTopNotes,
                    isArabic: strings.isArabic,
                  ),
                  const SizedBox(height: 14),
                  _buildNotesInput(
                    label: strings.heartNotesLabel,
                    hint: strings.notesInputHint,
                    controller: _heartNotesController,
                    suggestions: NoteTranslations.quickPickHeartNotes,
                    isArabic: strings.isArabic,
                  ),
                  const SizedBox(height: 14),
                  _buildNotesInput(
                    label: strings.baseNotesLabel,
                    hint: strings.notesInputHint,
                    controller: _baseNotesController,
                    suggestions: NoteTranslations.quickPickBaseNotes,
                    isArabic: strings.isArabic,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : () => _submit(controller),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(strings.savePerfume),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotesInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    required List<String> suggestions,
    required bool isArabic,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: suggestions.map((note) {
            return ActionChip(
              label: Text(
                '+ ${NoteTranslations.localize(note, isArabic)}',
              ),
              onPressed: () {
                final existing = _parseNotes(controller.text);
                if (!existing
                    .map((e) => e.toLowerCase())
                    .contains(note.toLowerCase())) {
                  existing.add(note);
                  controller.text = existing.join(', ');
                }
              },
            );
          }).toList(growable: false),
        ),
      ],
    );
  }

  List<String> _parseNotes(String raw) {
    return raw
        .split(RegExp(r'[,،]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _submit(SillageController controller) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final rawEn = _nameEnController.text.trim();
    final rawAr = _nameArController.text.trim();
    final rawBrandEn = _brandEnController.text.trim();
    final rawBrandAr = _brandArController.text.trim();

    final sizeMl = int.parse(_sizeController.text.trim());
    final remainingMl = double.parse(_remainingController.text.trim())
        .clamp(0.0, sizeMl.toDouble());

    final top = _parseNotes(_topNotesController.text);
    final heart = _parseNotes(_heartNotesController.text);
    final base = _parseNotes(_baseNotesController.text);

    final perfume = Perfume(
      nameEn: rawEn.isNotEmpty ? rawEn : rawAr,
      nameAr: rawAr.isNotEmpty ? rawAr : rawEn,
      brandEn: rawBrandEn.isNotEmpty ? rawBrandEn : rawBrandAr,
      brandAr: rawBrandAr.isNotEmpty ? rawBrandAr : rawBrandEn,
      concentration: _concentration,
      family: _family,
      topNotes: top.isNotEmpty ? top : const ['Bergamot'],
      heartNotes: heart.isNotEmpty ? heart : const ['Rose'],
      baseNotes: base.isNotEmpty ? base : const ['Amber'],
      bottleSizeMl: sizeMl,
      remainingMl: remainingMl,
      liquidColorHex: _selectedColorHex,
      idealSeasons: _selectedSeasons.toList(growable: false),
    );

    await controller.addPerfume(perfume);

    if (mounted) {
      Navigator.of(context).pop(perfume);
    }
  }
}
