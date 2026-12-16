import 'dart:ui';
import 'package:flutter/material.dart';

class AtraFiveNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AtraFiveNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFEAD07A) : const Color(0xFFA87C22);

    final items = [
      {'icon': Icons.wb_sunny_outlined, 'active': Icons.wb_sunny, 'label': 'اليوم'},
      {'icon': Icons.explore_outlined, 'active': Icons.explore, 'label': 'اكتشف'},
      {'icon': Icons.spa_outlined, 'active': Icons.spa, 'label': 'عَطْرَا'},
      {'icon': Icons.menu_book_outlined, 'active': Icons.menu_book, 'label': 'اليوميات'},
      {'icon': Icons.person_outline, 'active': Icons.person, 'label': 'أنت'},
    ];

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF14121A).withOpacity(0.88)
                : const Color(0xFFF6F2EA).withOpacity(0.92),
            border: Border(
              top: BorderSide(color: gold.withOpacity(0.32), width: 1),
            ),
          ),
          padding: const EdgeInsets.only(top: 8, bottom: 10, left: 6, right: 6),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                final selected = currentIndex == index;
                final isCenter = index == 2;
                final item = items[index];
                return Expanded(
                  child: InkWell(
                    onTap: () => onTap(index),
                    borderRadius: BorderRadius.circular(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(
                            horizontal: isCenter ? 16 : 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? gold.withOpacity(isCenter ? 0.24 : 0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            border: isCenter && selected
                                ? Border.all(color: gold.withOpacity(0.6))
                                : null,
                          ),
                          child: Icon(
                            selected
                                ? item['active'] as IconData
                                : item['icon'] as IconData,
                            color: selected ? gold : Colors.grey,
                            size: isCenter ? 25 : 22,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                            color: selected ? gold : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
