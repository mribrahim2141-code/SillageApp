import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

/// Luxury Liquid Glass Blend Card generator & social share sheet.
class BlendShareSheet extends StatefulWidget {
  static const String landingPageUrl =
      'https://mribrahim2141-code.github.io/SillageApp/';

  final bool isArabic;
  final String badgeText;
  final String blendTitle;
  final String subtitle;
  final int compatibilityScore;
  final String protocolSummary;
  final List<String> layers;
  final Color accentTint;

  const BlendShareSheet({
    super.key,
    required this.isArabic,
    required this.badgeText,
    required this.blendTitle,
    required this.subtitle,
    required this.compatibilityScore,
    required this.protocolSummary,
    required this.layers,
    this.accentTint = const Color(0xFFD4AF37),
  });

  static Future<void> show(
    BuildContext context, {
    required bool isArabic,
    required String badgeText,
    required String blendTitle,
    required String subtitle,
    required int compatibilityScore,
    required String protocolSummary,
    required List<String> layers,
    Color accentTint = const Color(0xFFD4AF37),
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121217),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => BlendShareSheet(
        isArabic: isArabic,
        badgeText: badgeText,
        blendTitle: blendTitle,
        subtitle: subtitle,
        compatibilityScore: compatibilityScore,
        protocolSummary: protocolSummary,
        layers: layers,
        accentTint: accentTint,
      ),
    );
  }

  @override
  State<BlendShareSheet> createState() => _BlendShareSheetState();
}

class _BlendShareSheetState extends State<BlendShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  bool _isSharing = false;

  String _buildShareLink() {
    final encodedTitle = Uri.encodeComponent(widget.blendTitle);
    return '${BlendShareSheet.landingPageUrl}?ref=blend&title=$encodedTitle';
  }

  String _buildTextRecipe() {
    final isAr = widget.isArabic;
    final buffer = StringBuffer();
    buffer.writeln(
      isAr
          ? '✨ توليفة عطرية من تطبيق عَطْرَا | ATRA'
          : '✨ Signature Fragrance Blend via ATRA | عَطْرَا',
    );
    buffer.writeln('━━━━━━━━━━━━━━━━━━');
    buffer.writeln('🧴 ${widget.blendTitle}');
    buffer.writeln(
      isAr
          ? '🎯 نسبة التناغم: ${widget.compatibilityScore}%'
          : '🎯 Harmony Score: ${widget.compatibilityScore}%',
    );
    buffer.writeln('');
    buffer.writeln(isAr ? '📌 الطبقات:' : '📌 Layers:');
    for (final layer in widget.layers) {
      buffer.writeln('• $layer');
    }
    buffer.writeln('');
    buffer.writeln('💡 ${widget.protocolSummary}');
    buffer.writeln('');
    buffer.writeln(
      isAr
          ? '🔗 جرّب التطبيق واصنع خلطتك:\n${_buildShareLink()}'
          : '🔗 Explore the app & craft your blend:\n${_buildShareLink()}',
    );
    return buffer.toString().trim();
  }

  Future<void> _shareAsImageAndText() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        await Share.share(_buildTextRecipe());
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        await Share.share(_buildTextRecipe());
        return;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final dbDir = await getDatabasesPath();
      final file = File(
        '$dbDir/atra_blend_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: _buildTextRecipe(),
      );
    } catch (_) {
      await Share.share(_buildTextRecipe());
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Future<void> _copyRecipeText() async {
    await Clipboard.setData(ClipboardData(text: _buildTextRecipe()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isArabic
              ? 'تم نسخ وصفة الخلطة مع رابط التطبيق إلى الحافظة'
              : 'Blend recipe & app link copied to clipboard',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isAr ? 'مشاركة بطاقة الخلطة العطرية' : 'Share Signature Blend Card',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFF5F2EB),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),

                // Capturable Luxury Liquid Glass Card
                RepaintBoundary(
                  key: _cardKey,
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF1A1A22),
                          const Color(0xFF0A0A0D),
                          widget.accentTint.withValues(alpha: 0.24),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.accentTint.withValues(alpha: 0.18),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'ATRA  |  عَطْرَا',
                              style: TextStyle(
                                color: Color(0xFFD4AF37),
                                fontSize: 12,
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4AF37)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFD4AF37)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                widget.badgeText,
                                style: const TextStyle(
                                  color: Color(0xFFD4AF37),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.blendTitle,
                                    style: const TextStyle(
                                      color: Color(0xFFF5F2EB),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.subtitle,
                                    style: const TextStyle(
                                      color: Color(0xFFA39E93),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4AF37)
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFD4AF37),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '${widget.compatibilityScore}%',
                                    style: const TextStyle(
                                      color: Color(0xFFD4AF37),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    isAr ? 'تناغم' : 'Match',
                                    style: const TextStyle(
                                      color: Color(0xFFF5F2EB),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: widget.layers.map((layer) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 14,
                                      color: Color(0xFFD4AF37),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        layer,
                                        style: const TextStyle(
                                          color: Color(0xFFF5F2EB),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(growable: false),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          widget.protocolSummary,
                          style: const TextStyle(
                            color: Color(0xFFD8D3C8),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: Colors.white12, height: 1),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.link_rounded,
                              size: 13,
                              color: Color(0xFFD4AF37),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'mribrahim2141-code.github.io/SillageApp',
                              style: TextStyle(
                                color: Color(0xFFA39E93),
                                fontSize: 10.5,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isSharing ? null : _shareAsImageAndText,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: const Color(0xFF0A0A0D),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: _isSharing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF0A0A0D),
                                ),
                              )
                            : const Icon(Icons.share_rounded),
                        label: Text(
                          isAr ? 'مشاركة البطاقة الآن' : 'Share Card Now',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: _copyRecipeText,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFD4AF37),
                        side: const BorderSide(color: Color(0xFFD4AF37)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: Text(isAr ? 'نسخ' : 'Copy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
