import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../theme/sillage_theme.dart';

/// Animated circular compatibility gauge (0..100) with WCAG-compliant text + icon tier badge.
class CompatibilityGauge extends StatelessWidget {
  const CompatibilityGauge({
    super.key,
    required this.score,
    required this.strings,
    this.size = 164,
  });

  final int score;
  final AppStrings strings;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final clamped = score.clamp(0, 100);

    final (Color arcColor, IconData tierIcon, String tierLabel) = switch (clamped) {
      >= 85 => (palette.primaryAccent, Icons.auto_awesome_rounded, strings.tierMasterpiece),
      >= 70 => (palette.successColor, Icons.verified_rounded, strings.tierHarmonious),
      >= 55 => (palette.accentText, Icons.balance_rounded, strings.tierBalanced),
      _ => (palette.warningColor, Icons.warning_amber_rounded, strings.tierCaution),
    };

    return Semantics(
      label: '${strings.compatibilityScore}: $clamped / 100 — $tierLabel',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: clamped / 100.0),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          final animatedInt = (progress * 100).round();
          return SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ExcludeSemantics(
                  child: CustomPaint(
                    size: Size.square(size),
                    painter: _GaugePainter(
                      progress: progress,
                      arcColor: arcColor,
                      trackColor: palette.secondaryText.withValues(alpha: 0.22),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(tierIcon, size: 18, color: arcColor),
                      const SizedBox(height: 2),
                      Text(
                        '$animatedInt%',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: palette.primaryText,
                              height: 1.05,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tierLabel,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: palette.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.progress,
    required this.arcColor,
    required this.trackColor,
  });

  final double progress;
  final Color arcColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const strokeWidth = 10.0;
    final radius = (size.shortestSide - strokeWidth) / 2;
    const startAngle = 0.75 * math.pi;
    const fullSweep = 1.5 * math.pi;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      fullSweep,
      false,
      trackPaint,
    );

    if (progress > 0.005) {
      final sweep = fullSweep * progress.clamp(0.0, 1.0);
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + fullSweep,
          colors: [
            arcColor.withValues(alpha: 0.65),
            arcColor,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.arcColor != arcColor ||
        oldDelegate.trackColor != trackColor;
  }
}
