import 'package:flutter/material.dart';

import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/liquid_glass_nav_bar.dart';
import 'daily_scent_screen.dart';
import 'layer_lab_screen.dart';
import 'settings_screen.dart';
import 'wardrobe_screen.dart';

/// Root application shell hosting the 4 main screens and the floating
/// Liquid Glass bottom navigation bar with ordered keyboard focus traversal.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final palette = SillageTheme.paletteOf(context);

    if (controller.isLoading) {
      return Scaffold(
        body: Center(
          child: Semantics(
            label: controller.strings.appTitle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.strings.appTitle,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(color: palette.accentText),
                ),
                const SizedBox(height: 18),
                CircularProgressIndicator(color: palette.primaryAccent),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Stack(
          children: [
            // Subtle luxury ambient atmosphere backdrop (purely decorative)
            Positioned.fill(
              child: ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.7, -0.9),
                      radius: 1.2,
                      colors: [
                        palette.primaryAccent.withValues(
                          alpha: palette.isDark ? 0.12 : 0.08,
                        ),
                        palette.background,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Active Tab Content (Focus order 1.0)
            SafeArea(
              bottom: false,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1.0),
                child: IndexedStack(
                  index: controller.activeTabIndex,
                  children: const [
                    WardrobeScreen(),
                    LayerLabScreen(),
                    DailyScentScreen(),
                    SettingsScreen(),
                  ],
                ),
              ),
            ),

            // Floating Liquid Glass Bottom Navigation Bar (Focus order 3.0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(3.0),
                child: LiquidGlassNavBar(
                  currentIndex: controller.activeTabIndex,
                  onSelected: controller.setActiveTab,
                  strings: controller.strings,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
