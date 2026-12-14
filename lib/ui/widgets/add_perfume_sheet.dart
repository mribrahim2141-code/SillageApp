import 'package:flutter/material.dart';

import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../../l10n/note_translations.dart';
import '../screens/barcode_scanner_screen.dart';
import '../screens/ocr_scanner_screen.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';

/// Modal bottom sheet allowing users to add a new fragrance to their SQLite wardrobe.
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

  static const List<String> _allSeasons = ['Spring', 'Summer', 'Autumn', 'Winter'];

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

  Future<void> _openBarcodeScanner(bool isArabic) async {
    final result = await Navigator.of(context).push<ScannedPerfumeMatch>(
      MaterialPageRoute(
        builder: (_) => BarcodeScannerScreen(isArabic: isArabic),
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      if (result.nameEn != null && result.nameEn!.isNotEmpty) {
        _nameEnController.text = result.nameEn!;
        _nameArController.text = result.nameAr ?? result.nameEn!;
        _brandEnController.text = result.brandEn ?? '';
        _brandArController.text = result.brandAr ?? result.brandEn ?? '';
        _scanMatched = true;
        _scanFeedback = isArabic
            ? 'تم التعرف على العطر تلقائياً (${result.barcode})'
            : 'Perfume matched automatically (${result.barcode})';
      } else {
        _scanMatched = false;
        _scanFeedback = isArabic
            ? 'تم مسح الباركود (${result.barcode}) — أكمل بيانات العطر أدناه'
            : 'Barcode scanned (${result.barcode}) — enter details below';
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

    setState(() {
      _nameEnController.text = result.nameEn;
      _nameArController.text = result.nameAr;
      if (result.brandEn.isNotEmpty) {
        _brandEnController.text = result.brandEn;
        _brandArController.text = result.brandAr;
      }
      if (result.concentrationHint != null) {
        final hint = result.concentrationHint!.toLowerCase();
        for (final c in PerfumeConcentration.values) {
          if (c.name.toLowerCase().contains(hint) ||
              c.code.toLowerCase().contains(hint)) {
            _concentration = c;
            break;
          }
        }
      }
      _scanMatched = true;
      _scanFeedback = isArabic
          ? 'تمت قراءة بيانات الزجاجة بالكاميرا (OCR) بنجاح'
          : 'Bottle label read via OCR successfully';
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
                            side: const BorderSide(
                              color: Color(0xFFD4AF37),
                              width: 1.2,
                            ),
                            foregroundColor: const Color(0xFFD4AF37),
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
                            side: const BorderSide(
                              color: Color(0xFFD4AF37),
                              width: 1.2,
                            ),
                            foregroundColor: const Color(0xFFD4AF37),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(
                            Icons.document_scanner_outlined,
                            size: 18,
                          ),
                          label: Text(
                            strings.isArabic ? 'قراءة الزجاجة OCR' : 'Bottle OCR',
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
                                ? const Color(0xFFD4AF37)
                                : palette.secondaryText)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (_scanMatched
                                  ? const Color(0xFFD4AF37)
                                  : palette.secondaryText)
                              .withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _scanMatched
                                ? Icons.verified_rounded
                                : Icons.info_outline_rounded,
                            size: 18,
                            color: _scanMatched
                                ? const Color(0xFFD4AF37)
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
