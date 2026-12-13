import 'package:flutter/material.dart';

import '../../domain/entities/enums.dart';
import '../theme/sillage_theme.dart';

/// Animated stylized luxury perfume flacon filled proportionally to [fillRatio].
class PerfumeBottleWidget extends StatelessWidget {
  const PerfumeBottleWidget({
    super.key,
    required this.fillRatio,
    required this.liquidColor,
    required this.concentration,
    this.width = 68,
    this.height = 96,
    this.semanticLabel,
  });

  final double fillRatio;
  final Color liquidColor;
  final PerfumeConcentration concentration;
  final double width;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    final bottle = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: fillRatio.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, animatedRatio, _) {
        return CustomPaint(
          size: Size(width, height),
          painter: PerfumeBottlePainter(
            fillRatio: animatedRatio,
            liquidColor: liquidColor,
            isOilFlacon: concentration.isOil,
            accentColor: palette.primaryAccent,
            isDark: palette.isDark,
          ),
        );
      },
    );

    if (semanticLabel == null) {
      return ExcludeSemantics(child: bottle);
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: bottle),
    );
  }
}

/// CustomPainter rendering a stylized luxury perfume flacon (spray or oil tola)
/// with proportional liquid fill, meniscus sheen, and specular glass highlight.
class PerfumeBottlePainter extends CustomPainter {
  const PerfumeBottlePainter({
    required this.fillRatio,
    required this.liquidColor,
    required this.isOilFlacon,
    required this.accentColor,
    required this.isDark,
  });

  final double fillRatio;
  final Color liquidColor;
  final bool isOilFlacon;
  final Color accentColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Cap (faceted luxury cap)
    final capWidth = isOilFlacon ? w * 0.34 : w * 0.40;
    final capHeight = h * 0.19;
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH((w - capWidth) / 2, 0, capWidth, capHeight),
      Radius.circular(isOilFlacon ? capWidth * 0.45 : 5),
    );
    final capPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          accentColor.withValues(alpha: 0.72),
          accentColor,
          accentColor.withValues(alpha: 0.55),
        ],
      ).createShader(capRect.outerRect);
    canvas.drawRRect(capRect, capPaint);

    // 2. Neck / Collar
    final neckWidth = w * 0.24;
    final neckHeight = h * 0.08;
    final neckRect = Rect.fromLTWH(
      (w - neckWidth) / 2,
      capHeight,
      neckWidth,
      neckHeight,
    );
    final neckPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.28)
          : Colors.black.withValues(alpha: 0.22);
    canvas.drawRect(neckRect, neckPaint);

    // 3. Glass Bottle Body Silhouette
    final bodyTop = capHeight + neckHeight;
    final bodyHeight = h - bodyTop;
    final bodyWidth = isOilFlacon ? w * 0.66 : w * 0.82;
    final bodyLeft = (w - bodyWidth) / 2;
    final bodyRect = Rect.fromLTWH(bodyLeft, bodyTop, bodyWidth, bodyHeight);
    final bodyCorner = isOilFlacon ? bodyWidth * 0.35 : w * 0.16;
    final bodyRRect = RRect.fromRectAndRadius(
      bodyRect,
      Radius.circular(bodyCorner),
    );

    // Outer glass shell fill
    final glassFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
                Colors.white.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.05),
              ]
            : [
                Colors.white.withValues(alpha: 0.75),
                Colors.black.withValues(alpha: 0.06),
              ],
      ).createShader(bodyRect);
    canvas.drawRRect(bodyRRect, glassFill);

    // 4. Inner Liquid Volume (clipped to inset bottle interior)
    final innerInset = w * 0.06;
    final innerRect = Rect.fromLTRB(
      bodyRect.left + innerInset,
      bodyRect.top + innerInset,
      bodyRect.right - innerInset,
      bodyRect.bottom - innerInset * 1.4,
    );
    final innerRRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular((bodyCorner - innerInset).clamp(4.0, 40.0)),
    );

    if (fillRatio > 0.005) {
      canvas.save();
      canvas.clipRRect(innerRRect);

      final liquidHeight = innerRect.height * fillRatio.clamp(0.0, 1.0);
      final liquidTop = innerRect.bottom - liquidHeight;
      final liquidRect = Rect.fromLTRB(
        innerRect.left,
        liquidTop,
        innerRect.right,
        innerRect.bottom,
      );

      final liquidPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            liquidColor.withValues(alpha: 0.82),
            liquidColor,
            Color.lerp(liquidColor, Colors.black, 0.25)!,
          ],
        ).createShader(liquidRect);
      canvas.drawRect(liquidRect, liquidPaint);

      // Meniscus surface glint
      final meniscusPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.38)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(innerRect.left + 2, liquidTop + 1),
        Offset(innerRect.right - 2, liquidTop + 1),
        meniscusPaint,
      );

      canvas.restore();
    }

    // 5. Internal atomizer dip tube (subtle luxury detail for spray bottles)
    if (!isOilFlacon) {
      final tubePaint = Paint()
        ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.16)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(w / 2, bodyTop + 2),
        Offset(w / 2, innerRect.bottom - 2),
        tubePaint,
      );
    }

    // 6. Specular glass reflection streak on left side
    final shineRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        bodyRect.left + bodyWidth * 0.11,
        bodyRect.top + bodyHeight * 0.12,
        bodyWidth * 0.11,
        bodyHeight * 0.68,
      ),
      const Radius.circular(6),
    );
    final shinePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: isDark ? 0.28 : 0.65),
          Colors.white.withValues(alpha: 0.02),
        ],
      ).createShader(shineRect.outerRect);
    canvas.drawRRect(shineRect, shinePaint);

    // 7. Crisp glass outline border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.55 : 0.60),
          (isDark ? Colors.white : Colors.black).withValues(alpha: 0.20),
        ],
      ).createShader(bodyRect);
    canvas.drawRRect(bodyRRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant PerfumeBottlePainter oldDelegate) {
    return oldDelegate.fillRatio != fillRatio ||
        oldDelegate.liquidColor != liquidColor ||
        oldDelegate.isOilFlacon != isOilFlacon ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isDark != isDark;
  }
}
