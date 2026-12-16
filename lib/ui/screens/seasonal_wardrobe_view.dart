import 'dart:ui';
import 'package:flutter/material.dart';
import '../../data/services/taste_engine_service.dart';

class WardrobeBottleItem {
  final String id;
  final String name;
  final String brand;
  final String family;
  final List<String> notes;
  final bool isDecant;
  final double remainingMl;
  final bool isWishlist;

  const WardrobeBottleItem({
    required this.id,
    required this.name,
    required this.brand,
    required this.family,
    this.notes = const [],
    this.isDecant = false,
    this.remainingMl = 100,
    this.isWishlist = false,
  });
}

class SeasonalWardrobeView extends StatefulWidget {
  final List<WardrobeBottleItem> items;
  final VoidCallback onScanBottle;
  final VoidCallback onSearchByName;
  final VoidCallback onOpenDiscover;
  final ValueChanged<WardrobeBottleItem> onSelectBottle;

  const SeasonalWardrobeView({
    super.key,
    required this.items,
    required this.onScanBottle,
    required this.onSearchByName,
    required this.onOpenDiscover,
    required this.onSelectBottle,
  });

  @override
  State<SeasonalWardrobeView> createState() => _SeasonalWardrobeViewState();
}

class _SeasonalWardrobeViewState extends State<SeasonalWardrobeView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TasteEngineService _engine = TasteEngineService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFEAD07A) : const Color(0xFFA87C22);

    final owned = widget.items.where((e) => !e.isWishlist).toList();
    final wishlist = widget.items.where((e) => e.isWishlist).toList();

    return Column(
      children: [
        // Header + Quick Add Button
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مجموعتك في عَطْرَا',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: gold),
                  ),
                  Text(
                    owned.isEmpty ? 'صوّر زجاجة لتملأ أول خانة' : '${owned.length} عطر في خزانتك',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
                  ),
                ],
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: gold,
                  side: BorderSide(color: gold.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: widget.onScanBottle,
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('إضافة', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        // 3 Sub-Tabs: حسب الموسم | الرف | الأمنيات
        TabBar(
          controller: _tabController,
          indicatorColor: gold,
          labelColor: gold,
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          tabs: const [
            Tab(text: 'حسب الموسم'),
            Tab(text: 'الرف'),
            Tab(text: 'الأمنيات'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildSeasonMatrix(owned, gold, isDark),
              _buildShelfByFamily(owned, gold, isDark),
              _buildWishlistTab(wishlist, gold, isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSeasonMatrix(List<WardrobeBottleItem> owned, Color gold, bool isDark) {
    final seasons = [
      {'key': 'winter', 'title': 'الشتاء • الآن', 'icon': Icons.ac_unit},
      {'key': 'spring', 'title': 'الربيع', 'icon': Icons.local_florist_outlined},
      {'key': 'summer', 'title': 'الصيف', 'icon': Icons.wb_sunny_outlined},
      {'key': 'autumn', 'title': 'الخريف', 'icon': Icons.eco_outlined},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: seasons.length,
      itemBuilder: (context, index) {
        final s = seasons[index];
        final sKey = s['key'] as String;
        final matches = owned
            .where((b) => _engine.inferSeason(b.family, b.notes) == sKey)
            .toList();

        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(s['icon'] as IconData, size: 18, color: gold),
                  const SizedBox(width: 8),
                  Text(
                    s['title'] as String,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _seasonSlotCard(
                    slotTitle: 'النهار',
                    hint: '3 اقتراحات لك',
                    bottle: matches.isNotEmpty ? matches[0] : null,
                    gold: gold,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _seasonSlotCard(
                    slotTitle: 'المساء',
                    hint: 'اقتراح واحد لك',
                    bottle: matches.length > 1 ? matches[1] : null,
                    gold: gold,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _seasonSlotCard(
                    slotTitle: 'مناسبة',
                    hint: 'اقتراح واحد لك',
                    bottle: matches.length > 2 ? matches[2] : null,
                    gold: gold,
                    isDark: isDark,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _seasonSlotCard({
    required String slotTitle,
    required String hint,
    required WardrobeBottleItem? bottle,
    required Color gold,
    required bool isDark,
  }) {
    return Expanded(
      child: InkWell(
        onTap: bottle != null ? () => widget.onSelectBottle(bottle) : widget.onSearchByName,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(
              height: 112,
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.045) : Colors.white.withOpacity(0.75),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: bottle != null ? gold.withOpacity(0.45) : Colors.grey.withOpacity(0.35),
                ),
              ),
              child: bottle != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wine_bar, color: gold, size: 26),
                        const SizedBox(height: 6),
                        Text(
                          bottle.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: gold, size: 22),
                        const SizedBox(height: 4),
                        const Text(
                          'ابحث عن عطر',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 6),
            Text(slotTitle, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            Text(hint, style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }

  Widget _buildShelfByFamily(List<WardrobeBottleItem> owned, Color gold, bool isDark) {
    if (owned.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Icon(Icons.auto_awesome_mosaic_outlined, size: 54, color: gold),
            const SizedBox(height: 16),
            const Text(
              'يبدأ رفّك بزجاجة واحدة',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'صوّر عطراً تملكه. سيظهر هنا مع عطور عائلته، الأخشاب والعود معاً والزهور معاً، ويأخذ خانته على لوحتك.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: isDark ? const Color(0xFF0B0A0E) : Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: widget.onScanBottle,
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('تصوير زجاجة', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: widget.onSearchByName,
                  child: Text('البحث بالاسم', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _decantInfoBanner(gold, isDark),
          ],
        ),
      );
    }

    final grouped = <String, List<WardrobeBottleItem>>{};
    for (final item in owned) {
      grouped.putIfAbsent(item.family, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ...grouped.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key} (${entry.value.length})',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: gold),
                  ),
                  const SizedBox(height: 10),
                  ...entry.value.map((bottle) => Card(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          onTap: () => widget.onSelectBottle(bottle),
                          leading: Icon(Icons.wine_bar, color: gold),
                          title: Text(bottle.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(bottle.brand),
                          trailing: bottle.isDecant
                              ? Chip(
                                  label: Text('تقسيمة • ${bottle.remainingMl.toInt()} مل'),
                                  backgroundColor: gold.withOpacity(0.18),
                                )
                              : null,
                        ),
                      )),
                ],
              ),
            )),
        _decantInfoBanner(gold, isDark),
      ],
    );
  }

  Widget _decantInfoBanner(Color gold, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: gold.withOpacity(0.2),
            child: Text('عيّنة', style: TextStyle(fontSize: 11, color: gold, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'العيّنات والتقسيمات تُحتسب أيضاً، ويتابع عَطْرَا كم تبقّى منها بالمليلتر.',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistTab(List<WardrobeBottleItem> wishlist, Color gold, bool isDark) {
    if (wishlist.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite_border, size: 48, color: gold),
              const SizedBox(height: 14),
              const Text(
                'قائمة أمنياتك بانتظارك',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'اضغط على القلب في أي عطر ليظهر هنا، وتتم إضافته تلقائياً إلى رابط الهدايا الخاص بك.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: isDark ? const Color(0xFF0B0A0E) : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: widget.onOpenDiscover,
                child: const Text('تصفّح «اكتشف»', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: wishlist.length,
      itemBuilder: (context, index) {
        final item = wishlist[index];
        return Card(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            onTap: () => widget.onSelectBottle(item),
            leading: Icon(Icons.favorite, color: gold),
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${item.brand} • ${item.family}'),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}
