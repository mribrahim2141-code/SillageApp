import 'package:flutter/material.dart';

import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../../l10n/note_translations.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';

/// Modal bottom sheet allowing users to edit fragrance details and calibrate remaining volume.
class EditPerfumeSheet extends StatefulWidget {
  const EditPerfumeSheet({
    super.key,
    required this.perfume,
    required this.onSave,
  });

  final Perfume perfume;
  final Future<void> Function(Perfume updated) onSave;

  @override
  State<EditPerfumeSheet> createState() => _EditPerfumeSheetState();
}

class _EditPerfumeSheetState extends State<EditPerfumeSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameEnController;
  late final TextEditingController _nameArController;
  late final TextEditingController _brandEnController;
  late final TextEditingController _brandArController;
  late final TextEditingController _sizeController;
  late final TextEditingController _remainingController;
  late final TextEditingController _topNotesController;
  late final TextEditingController _heartNotesController;
  late final TextEditingController _baseNotesController;

  late PerfumeConcentration _concentration;
  late OlfactoryFamily _family;
  late int _selectedColorHex;
  late Set<String> _selectedSeasons;
  bool _isSaving = false;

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
  void initState() {
    super.initState();
    final p = widget.perfume;
    _nameEnController = TextEditingController(text: p.nameEn);
    _nameArController = TextEditingController(text: p.nameAr);
    _brandEnController = TextEditingController(text: p.brandEn);
    _brandArController = TextEditingController(text: p.brandAr);
    _sizeController = TextEditingController(text: p.bottleSizeMl.toString());
    _remainingController =
        TextEditingController(text: p.remainingMl.toStringAsFixed(1));
    _topNotesController = TextEditingController(text: p.topNotes.join(', '));
    _heartNotesController =
        TextEditingController(text: p.heartNotes.join(', '));
    _baseNotesController = TextEditingController(text: p.baseNotes.join(', '));

    _concentration = p.concentration;
    _family = p.family;
    _selectedColorHex = p.liquidColorHex;
    _selectedSeasons = p.idealSeasons.toSet();
    if (_selectedSeasons.isEmpty) {
      _selectedSeasons = {'Autumn', 'Winter'};
    }
  }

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

  void _applyCalibrationPercent(double ratio) {
    final size = int.tryParse(_sizeController.text.trim()) ??
        widget.perfume.bottleSizeMl;
    if (size <= 0) return;
    final calibrated = (size * ratio).clamp(0.0, size.toDouble());
    setState(() {
      _remainingController.text = calibrated.toStringAsFixed(1);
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
        initialChildSize: 0.90,
        maxChildSize: 0.96,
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
                            strings.isArabic
                                ? 'تعديل بيانات العطر ومعايرة الكمية'
                                : 'Edit Fragrance & Calibrate Volume',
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
                  const SizedBox(height: 14),

                  // Quick Volume Calibration Bar
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.primaryAccent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: palette.primaryAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: palette.accentText,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              strings.isArabic
                                  ? 'معايرة سريعة لمستوى السائل في الزجاجة:'
                                  : 'Quick Liquid Level Calibration:',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(color: palette.accentText),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ActionChip(
                              label: Text(
                                strings.isArabic ? '100% ممتلئة' : '100% Full',
                              ),
                              onPressed: () => _applyCalibrationPercent(1.0),
                            ),
                            ActionChip(
                              label: const Text('75%'),
                              onPressed: () => _applyCalibrationPercent(0.75),
                            ),
                            ActionChip(
                              label: Text(
                                strings.isArabic ? '50% النصف' : '50% Half',
                              ),
                              onPressed: () => _applyCalibrationPercent(0.50),
                            ),
                            ActionChip(
                              label: Text(
                                strings.isArabic ? '25% الربع' : '25% Quarter',
                              ),
                              onPressed: () => _applyCalibrationPercent(0.25),
                            ),
                            ActionChip(
                              label: const Text('10%'),
                              onPressed: () => _applyCalibrationPercent(0.10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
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
                      return ChoiceChip(
                        label: Text(c.localizedShort(strings.isArabic)),
                        selected: _concentration == c,
                        onSelected: (_) => setState(() => _concentration = c),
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
                    onPressed: _isSaving ? null : () => _submit(strings.isArabic),
                    icon: const Icon(Icons.save_rounded),
                    label: Text(
                      strings.isArabic ? 'حفظ التعديلات' : 'Save Changes',
                    ),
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
              label: Text('+ ${NoteTranslations.localize(note, isArabic)}'),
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

  Future<void> _submit(bool isArabic) async {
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

    final updated = Perfume(
      id: widget.perfume.id,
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
      isFavorite: widget.perfume.isFavorite,
    );

    await widget.onSave(updated);

    if (mounted) {
      Navigator.of(context).pop(updated);
    }
  }
}
