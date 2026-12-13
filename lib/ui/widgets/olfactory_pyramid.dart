import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../l10n/note_translations.dart';
import '../theme/sillage_theme.dart';

/// Interactive animated 3-tier Olfactory Pyramid (Top / Heart / Base)
/// with tappable note chips and optional golden bridge-note highlighting.
class OlfactoryPyramidWidget extends StatefulWidget {
  const OlfactoryPyramidWidget({
    super.key,
    required this.topNotes,
    required this.heartNotes,
    required this.baseNotes,
    required this.strings,
    this.bridgeNotes = const [],
    this.interactive = true,
  });

  final List<String> topNotes;
  final List<String> heartNotes;
  final List<String> baseNotes;
  final AppStrings strings;
  final List<String> bridgeNotes;
  final bool interactive;

  @override
  State<OlfactoryPyramidWidget> createState() => _OlfactoryPyramidWidgetState();
}

class _OlfactoryPyramidWidgetState extends State<OlfactoryPyramidWidget> {
  String? _selectedNote;
  int? _selectedTier; // 0: Top, 1: Heart, 2: Base

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final bridgeLower =
        widget.bridgeNotes.map((n) => n.trim().toLowerCase()).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AnimatedPyramidTier(
          delayMs: 60,
          widthFraction: 0.78,
          icon: Icons.air_rounded,
          title: widget.strings.topTierTitle,
          notes: widget.topNotes,
          tierIndex: 0,
          selectedNote: _selectedNote,
          selectedTier: _selectedTier,
          bridgeLower: bridgeLower,
          strings: widget.strings,
          onNoteTap: widget.interactive ? _handleNoteTap : null,
        ),
        const SizedBox(height: 10),
        _AnimatedPyramidTier(
          delayMs: 140,
          widthFraction: 0.90,
          icon: Icons.favorite_outline_rounded,
          title: widget.strings.heartTierTitle,
          notes: widget.heartNotes,
          tierIndex: 1,
          selectedNote: _selectedNote,
          selectedTier: _selectedTier,
          bridgeLower: bridgeLower,
          strings: widget.strings,
          onNoteTap: widget.interactive ? _handleNoteTap : null,
        ),
        const SizedBox(height: 10),
        _AnimatedPyramidTier(
          delayMs: 220,
          widthFraction: 1.0,
          icon: Icons.foundation_rounded,
          title: widget.strings.baseTierTitle,
          notes: widget.baseNotes,
          tierIndex: 2,
          selectedNote: _selectedNote,
          selectedTier: _selectedTier,
          bridgeLower: bridgeLower,
          strings: widget.strings,
          onNoteTap: widget.interactive ? _handleNoteTap : null,
        ),
        if (widget.interactive && _selectedNote != null && _selectedTier != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.primaryAccent.withValues(
                    alpha: palette.isDark ? 0.14 : 0.12,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: palette.primaryAccent.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: palette.accentText,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            NoteTranslations.localize(
                              _selectedNote!,
                              widget.strings.isArabic,
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(color: palette.accentText),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _tierDescription(_selectedTier!),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: palette.primaryText,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _handleNoteTap(String note, int tier) {
    setState(() {
      if (_selectedNote == note && _selectedTier == tier) {
        _selectedNote = null;
        _selectedTier = null;
      } else {
        _selectedNote = note;
        _selectedTier = tier;
      }
    });
  }

  String _tierDescription(int tier) {
    return switch (tier) {
      0 => widget.strings.topTierDesc,
      1 => widget.strings.heartTierDesc,
      _ => widget.strings.baseTierDesc,
    };
  }
}

class _AnimatedPyramidTier extends StatelessWidget {
  const _AnimatedPyramidTier({
    required this.delayMs,
    required this.widthFraction,
    required this.icon,
    required this.title,
    required this.notes,
    required this.tierIndex,
    required this.selectedNote,
    required this.selectedTier,
    required this.bridgeLower,
    required this.strings,
    required this.onNoteTap,
  });

  final int delayMs;
  final double widthFraction;
  final IconData icon;
  final String title;
  final List<String> notes;
  final int tierIndex;
  final String? selectedNote;
  final int? selectedTier;
  final Set<String> bridgeLower;
  final AppStrings strings;
  final void Function(String note, int tier)? onNoteTap;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    // Widen pyramid automatically when user uses large accessibility font scale.
    final effectiveFraction =
        textScale > 1.25 ? 1.0 : widthFraction;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 360 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: Center(
        child: FractionallySizedBox(
          widthFactor: effectiveFraction,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: palette.glassSurfaceStrong,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: palette.specularBorderStart,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 16, color: palette.accentText),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: palette.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: notes.map((note) {
                    final localized =
                        NoteTranslations.localize(note, strings.isArabic);
                    final isBridge =
                        bridgeLower.contains(note.trim().toLowerCase());
                    final isSelected =
                        selectedNote == note && selectedTier == tierIndex;

                    final chipBg = isSelected || isBridge
                        ? palette.primaryAccent.withValues(
                            alpha: palette.isDark ? 0.24 : 0.18,
                          )
                        : palette.chipSurface;
                    final chipBorder = isSelected || isBridge
                        ? palette.primaryAccent
                        : palette.specularBorderEnd;

                    return Semantics(
                      button: onNoteTap != null,
                      selected: isSelected,
                      label: isBridge
                          ? '$localized (${strings.bridgeNotesTitle})'
                          : localized,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: onNoteTap == null
                              ? null
                              : () => onNoteTap!(note, tierIndex),
                          borderRadius: BorderRadius.circular(16),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: 48,
                              minWidth: 48,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: chipBg,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: chipBorder),
                              ),
                              child: Center(
                                widthFactor: 1.0,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isBridge) ...[
                                      Icon(
                                        Icons.link_rounded,
                                        size: 14,
                                        color: palette.accentText,
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    Text(
                                      localized,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: isBridge || isSelected
                                                ? palette.accentText
                                                : palette.primaryText,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
