import 'package:flutter/material.dart';
import '../../data/models/taste_profile.dart';
import '../../data/services/taste_engine_service.dart';

class DiscoverCatalogItem {
  final String id;
  final String name;
  final String brand;
  final String family;
  final String familyKey;
  final List<String> notes;
  final String sillageKey;
  final String occasionTag;

  const DiscoverCatalogItem({
    required this.id,
    required this.name,
    required this.brand,
    required this.family,
    required this.familyKey,
    required this.notes,
    this.sillageKey = 'moderate',
    this.occasionTag = 'work',
  });
}

class DiscoverHubScreen extends StatefulWidget {
  final TasteProfile profile;
  final List<DiscoverCatalogItem> catalog;
  final VoidCallback onOpenCameraScanner;
  final VoidCallback onEditPreferences;
  final ValueChanged<DiscoverCatalogItem> onSelectCatalogItem;

  const DiscoverHubScreen({
    super.key,
    required this.profile,
    required this.catalog,
    required this.onOpenCameraScanner,
    required this.onEditPreferences,
    required this.onSelectCatalogItem,
  });

  @override
  State<DiscoverHubScreen> createState() => _DiscoverHubScreenState();
}

class _DiscoverHubScreenState extends State<DiscoverHubScreen> {
  final TasteEngineService _engine = TasteEngineService();
  String _selectedIngredient = '';
  String _selectedOccasion = '';

  String _genderFilterText(String code) {
    switch (code) {
      case 'men':
        return 'لك • رجالي وللجنسين';
      case 'women':
        return 'لك • نسائي وللجنسين';
      case 'both':
        return 'لك • رجالي ونسائي';
      default:
        return 'لك • جميع التصنيفات';
    }
  }

  void _openQuickSearchModal(Color gold, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF0B0A0E) : const Color(0xFFF6F2EA),
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = widget.catalog.where((item) {
              if (query.trim().isEmpty) return true;
              final q = query.toLowerCase();
              return item.name.toLowerCase().contains(q) ||
                  item.brand.toLowerCase().contains(q) ||
                  item.notes.any((n) => n.toLowerCase().contains(q));
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                    const Text(
                      'اعثر على عطرك',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      autofocus: true,
                      onChanged: (val) => setModalState(() => query = val),
                      decoration: InputDecoration(
                        labelText: 'الماركة أو العطر أو المكوّن',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: gold, width: 1.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 300,
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return ListTile(
                            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${item.brand} • ${item.family}'),
                            trailing: Icon(Icons.arrow_forward_ios, size: 15, color: gold),
                            onTap: () {
                              Navigator.pop(ctx);
                              widget.onSelectCatalogItem(item);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFEAD07A) : const Color(0xFFA87C22);

    const ingredients = ['Oud', 'Bergamot', 'Musk', 'Vanilla', 'Saffron', 'Patchouli'];
    final categories = [
      {'key': 'citrus', 'title': 'حمضيات منعشة', 'icon': Icons.wb_sunny_outlined},
      {'key': 'spicy', 'title': 'توابل دافئة', 'icon': Icons.whatshot_outlined},
      {'key': 'woody', 'title': 'أخشاب وعود', 'icon': Icons.park_outlined},
      {'key': 'vanilla', 'title': 'فانيليا وعنبر', 'icon': Icons.auto_awesome_outlined},
    ];
    final occasions = [
      {'key': 'work', 'title': 'العمل', 'icon': Icons.work_outline},
      {'key': 'evening', 'title': 'موعد مسائي', 'icon': Icons.nightlight_round},
      {'key': 'wedding', 'title': 'زفاف ومجلس', 'icon': Icons.celebration_outlined},
      {'key': 'vacation', 'title': 'عطلة وسفر', 'icon': Icons.beach_access_outlined},
    ];

    final displayedCatalog = widget.catalog.where((item) {
      if (_selectedIngredient.isNotEmpty &&
          !item.notes.any((n) => n.toLowerCase().contains(_selectedIngredient.toLowerCase()))) {
        return false;
      }
      if (_selectedOccasion.isNotEmpty && item.occasionTag != _selectedOccasion) {
        return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 90),
      children: [
        Row(
          children: [
            Text(
              _genderFilterText(widget.profile.genderPreference),
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: widget.onEditPreferences,
              child: Text(
                'تعديل',
                style: TextStyle(fontSize: 12.5, color: gold, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text('اكتشف', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),

        // Search Bar + Camera Button
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _openQuickSearchModal(gold, isDark),
                borderRadius: BorderRadius.circular(28),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.06) : Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: gold.withOpacity(0.28)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey.shade400),
                      const SizedBox(width: 10),
                      Text(
                        'عطور، مكونات، ماركات...',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              radius: 25,
              backgroundColor: gold,
              child: IconButton(
                onPressed: widget.onOpenCameraScanner,
                icon: Icon(
                  Icons.camera_alt_outlined,
                  color: isDark ? const Color(0xFF0B0A0E) : Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // تصفّح حسب المكوّن
        const Text('تصفّح حسب المكوّن', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ingredients.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final ing = ingredients[index];
              final selected = _selectedIngredient == ing;
              return GestureDetector(
                onTap: () => setState(() => _selectedIngredient = selected ? '' : ing),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: selected ? gold : gold.withOpacity(0.16),
                      child: Text(
                        ing.substring(0, 2).toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.black : gold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(ing, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // فئات لك
        const Text('فئات لك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final match = _engine.predictMatch(
                profile: widget.profile,
                family: cat['key'] as String,
                notes: [cat['key'] as String],
                sillageLevel: widget.profile.sillagePreference,
              );
              return Container(
                width: 150,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: gold.withOpacity(0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(cat['icon'] as IconData, color: gold),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat['title'] as String, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(
                          'توافق متوقّع ${match.percentage}%',
                          style: TextStyle(fontSize: 11.5, color: gold),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // للمناسبة
        const Text('للمناسبة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.3,
          children: occasions.map((occ) {
            final key = occ['key'] as String;
            final active = _selectedOccasion == key;
            return InkWell(
              onTap: () => setState(() => _selectedOccasion = active ? '' : key),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: active
                      ? gold.withOpacity(0.22)
                      : (isDark ? Colors.white.withOpacity(0.05) : Colors.white),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: active ? gold : gold.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(occ['icon'] as IconData, color: gold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        occ['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // الترشيحات المطابقة للفلتر
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('الأكثر ملاءمة لك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            if (_selectedIngredient.isNotEmpty || _selectedOccasion.isNotEmpty)
              TextButton(
                onPressed: () => setState(() {
                  _selectedIngredient = '';
                  _selectedOccasion = '';
                }),
                child: Text('إظهار الكل', style: TextStyle(color: gold)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        ...displayedCatalog.map((item) {
          final match = _engine.predictMatch(
            profile: widget.profile,
            family: item.familyKey,
            notes: item.notes,
            sillageLevel: item.sillageKey,
          );
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => widget.onSelectCatalogItem(item),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: gold.withOpacity(0.22)),
              ),
              tileColor: isDark ? Colors.white.withOpacity(0.045) : Colors.white,
              leading: Icon(Icons.wine_bar, color: gold),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${item.brand} • ${item.family}'),
              trailing: Chip(
                label: Text('${match.percentage}%'),
                backgroundColor: gold.withOpacity(0.18),
              ),
            ),
          );
        }),
      ],
    );
  }
}
