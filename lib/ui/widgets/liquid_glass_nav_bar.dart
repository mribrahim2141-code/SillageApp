import 'dart:ui';

import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../theme/sillage_theme.dart';

/// Floating translucent Liquid Glass bottom navigation bar with 4 accessible tabs.
class LiquidGlassNavBar extends StatelessWidget {
  const LiquidGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
    required this.strings,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final items = [
      (
        icon: Icons.inventory_2_outlined,
        activeIcon: Icons.inventory_2_rounded,
        label: strings.navWardrobe,
      ),
      (
        icon: Icons.science_outlined,
        activeIcon: Icons.science_rounded,
        label: strings.navLayerLab,
      ),
      (
        icon: Icons.wb_sunny_outlined,
        activeIcon: Icons.wb_sunny_rounded,
        label: strings.navDailyScent,
      ),
      (
        icon: Icons.tune_outlined,
        activeIcon: Icons.tune_rounded,
        label: strings.navSettings,
      ),
    ];

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Semantics(
        container: true,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: palette.isDark ? 0.45 : 0.10,
                ),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                decoration: BoxDecoration(
                  color: palette.isDark
                      ? const Color(0xCC121218)
                      : Colors.white.withValues(alpha: 0.84),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: palette.specularBorderStart,
                    width: 1.0,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final selected = index == currentIndex;
                    return Expanded(
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label: item.label,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            onTap: () => onSelected(index),
                            borderRadius: BorderRadius.circular(22),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 52,
                                minWidth: 48,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? palette.primaryAccent.withValues(
                                          alpha: palette.isDark ? 0.18 : 0.14,
                                        )
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(22),
                                  border: selected
                                      ? Border.all(
                                          color: palette.primaryAccent
                                              .withValues(alpha: 0.45),
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      selected ? item.activeIcon : item.icon,
                                      size: 22,
                                      color: selected
                                          ? palette.accentText
                                          : palette.secondaryText,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: selected
                                                ? palette.accentText
                                                : palette.secondaryText,
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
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
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
