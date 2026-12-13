import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/sillage_theme.dart';

/// Signature "Liquid Glass Luxury" surface card featuring:
/// - `ClipRRect(borderRadius: BorderRadius.circular(24))`
/// - `BackdropFilter(sigmaX: 20, sigmaY: 20)`
/// - Optional ambient glow tinted by a perfume's [ambientColor]
/// - Specular gradient border (Gold 25% -> White 10%, width 1.0 in Dark Mode)
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.ambientColor,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.onTap,
    this.semanticLabel,
    this.semanticHint,
    this.isHighlighted = false,
  });

  final Widget child;
  final Color? ambientColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? semanticHint;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final radius = BorderRadius.circular(borderRadius);

    final glowColor = ambientColor ?? palette.primaryAccent;
    final startBorder = isHighlighted
        ? palette.primaryAccent.withValues(alpha: palette.isDark ? 0.65 : 0.75)
        : palette.specularBorderStart;
    final endBorder = isHighlighted
        ? palette.primaryAccent.withValues(alpha: 0.25)
        : palette.specularBorderEnd;

    Widget content = Stack(
      children: [
        // Subtle ambient glow tinted by the fragrance liquid color (purely decorative)
        if (ambientColor != null)
          Positioned.fill(
            child: ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.7),
                    radius: 1.15,
                    colors: [
                      glowColor.withValues(alpha: palette.isDark ? 0.10 : 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        // Specular 1.0px gradient border overlay
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _SpecularBorderPainter(
                radius: borderRadius,
                startColor: startBorder,
                endColor: endBorder,
                strokeWidth: isHighlighted ? 1.5 : 1.0,
              ),
            ),
          ),
        ),
        // Interactive ripple or static padding
        if (onTap != null)
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              splashColor: palette.primaryAccent.withValues(alpha: 0.14),
              highlightColor: palette.primaryAccent.withValues(alpha: 0.08),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: Padding(padding: padding, child: child),
              ),
            ),
          )
        else
          Padding(padding: padding, child: child),
      ],
    );

    Widget glass = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (ambientColor != null)
            BoxShadow(
              color: glowColor.withValues(alpha: palette.isDark ? 0.12 : 0.08),
              blurRadius: 24,
              offset: const Offset(0, 10),
              spreadRadius: -8,
            ),
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.32 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.glassSurface,
              borderRadius: radius,
            ),
            child: content,
          ),
        ),
      ),
    );

    if (semanticLabel != null) {
      glass = Semantics(
        button: onTap != null,
        label: semanticLabel,
        hint: semanticHint,
        child: glass,
      );
    }

    return glass;
  }
}

class _SpecularBorderPainter extends CustomPainter {
  const _SpecularBorderPainter({
    required this.radius,
    required this.startColor,
    required this.endColor,
    required this.strokeWidth,
  });

  final double radius;
  final Color startColor;
  final Color endColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [startColor, endColor],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _SpecularBorderPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
