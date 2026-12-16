import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/taste_profile.dart';
import '../../data/services/taste_engine_service.dart';

class EnhancedPerfumeDetailScreen extends StatelessWidget {
  final String name;
  final String brand;
  final String concentration;
  final String family;
  final String genderLabel;
  final String longevityLabel;
  final String sillageLabel;
  final String sillageKey;
  final List topNotes;
  final List baseNotes;
  final String scentSummary;
  final String bestTimeSummary;
  final String avoidTimeSummary;
  final List similarBottles;
  final TasteProfile profile;
  final List history;
  final VoidCallback onAddToShelf;
  final VoidCallback onToggleWishlist;
  final bool isWishlisted;

  const EnhancedPerfumeDetailScreen({
    super.key,
    required this.name,
    required this.brand,
    this.concentration = 'EDP',
    required this.family,
    this.genderLabel = 'للجنسين',
    this.longevityLabel = '6–8 ساعات',
    this.sillageLabel = 'معتدل',
    this.sillageKey = 'moderate',
    this.topNotes = const ['Bergamot'],
    this.baseNotes = const ['Sandalwood', 'Amber'],
    this.scentSummary = 'في البداية مشرق ومنعش، وفي النهاية دافئ وخشبي ثابت.',
    this.bestTimeSummary = 'يناسب معظم السنة، والأفضل نهاراً: العمل، والمشاوير، والمجالس النهارية.',
    this.avoidTimeSummary = 'أقل ملاءمة: الأجواء شديدة الرطوبة أو الأماكن المغلقة الضيقة.',
    this.similarBottles = const [],
    required this.profile,
    this.history = const [],
    required this.onAddToShelf,
    required this.onToggleWishlist,
    this.isWishlisted = false,
  });

  Future<void> _openYoutubeReviews() async {
    final query = Uri.encodeComponent('$brand $name fragrance review');
    final uri = Uri.parse('https://www.youtube.com/results?search_query=$query');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String _concentrationExplain(String conc) {
    switch (conc.toUpperCase()) {
      case 'EDT':
        return 'أو دي تواليت أخف: منعش وسهل، ويتلاشى أسرع من أو دي بارفان.';
      case 'EXTRAIT':
        return 'إكستريت عالي التركيز: فوحان عميق وثبات طويل يناسب السهرات والمناسبات.';
      case 'OIL':
        return 'دهن عطري مركز: يلتصق بالبشرة ونقاط النبض لساعات طويلة دون كحول.';
      default:
        return 'أو دي بارفان متوازن: يجمع بين وضوح الافتتاحية وثبات القاعدة لساعات.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFEAD07A) : const Color(0xFFA87C22);
    final engine = TasteEngineService();

    final combinedNotes = List<String>.from(topNotes)
      ..addAll(List<String>.from(baseNotes));

    final prediction = engine.predictMatch(
      profile: profile,
      family: family,
      notes: combinedNotes,
      sillageLevel: sillageKey,
      history: List<DiaryEntry>.from(history),
    );

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B0A0E) : const Color(0xFFF6F2EA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: onToggleWishlist,
            icon: Icon(
              isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: isWishlisted ? Colors.redAccent : gold,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          _glassCard(
            isDark: isDark,
            gold: gold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(brand, style: TextStyle(color: gold, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(concentration)),
                    Chip(label: Text(family)),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _specItem('لمن', genderLabel),
                    _specItem('الثبات', longevityLabel),
                    _specItem('القوة', sillageLabel),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _concentrationExplain(concentration),
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: gold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'توافق متوقّع ${prediction.percentage}%',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: gold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(prediction.reasonAr, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _glassCard(
            isDark: isDark,
            gold: gold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ما رائحته', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(scentSummary, style: const TextStyle(fontSize: 14)),
                const Divider(height: 24),
                const Text('متى تضعه', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(bestTimeSummary, style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 6),
                Text(
                  avoidTimeSummary,
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _glassCard(
            isDark: isDark,
            gold: gold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'كيف يتغيّر على بشرتك',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                Text(
                  'أول 15 دقيقة • افتتاحية العطر',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: gold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: topNotes.map((n) => Chip(label: Text(n.toString()))).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'ما يبقى حتى المساء • قاعدة العطر',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: gold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: baseNotes.map((n) => Chip(label: Text(n.toString()))).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _glassCard(
            isDark: isDark,
            gold: gold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ماذا يقول المراجعون',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'شاهد الآخرين يجرّبونه في الأجواء الواقعية قبل أن تنفق على زجاجة.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gold,
                    side: BorderSide(color: gold.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _openYoutubeReviews,
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('شاهد المراجعات على يوتيوب'),
                ),
              ],
            ),
          ),
          if (similarBottles.isNotEmpty) ...[
            const SizedBox(height: 16),
            _glassCard(
              isDark: isDark,
              gold: gold,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إذا أعجبك هذا',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ...similarBottles.map((sim) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.wine_bar, color: gold),
                        title: Text(sim['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${sim['brand'] ?? ''} • ${sim['reason'] ?? ''}'),
                      )),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        color: isDark ? const Color(0xFF14121A) : const Color(0xFFF6F2EA),
        child: Row(
          children: [
            const Text('هل لديك هذا العطر؟', style: TextStyle(fontSize: 13)),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: isDark ? const Color(0xFF0B0A0E) : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: onAddToShelf,
              child: const Text('أضفه إلى رفّي', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _glassCard({required bool isDark, required Color gold, required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: gold.withValues(alpha: 0.24)),
          ),
          child: child,
        ),
      ),
    );
  }
}
