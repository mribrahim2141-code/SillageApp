import 'dart:ui';

import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final VoidCallback onFinish;

  const OnboardingScreen({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.onFinish,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final pages = [
      (
        icon: Icons.auto_awesome_rounded,
        title: isAr ? 'خزانتك العطرية الذكية' : 'Your Luxury Scent Wardrobe',
        subtitle: isAr
            ? 'نظّم عطورك العالمية والشرقية، وتابع الكمية المتبقية في كل زجاجة بدقة مع تنبيهات قبل النفاد.'
            : 'Curate your niche, designer, and oriental fragrances with smart milliliter tracking and low-stock alerts.',
      ),
      (
        icon: Icons.science_outlined,
        title: isAr ? 'مختبر الدمج العطري' : 'AI Scent Layering Lab',
        subtitle: isAr
            ? 'اكتشف التوافق الكيميائي بين عطرين، النوتات الجسرية، وبروتوكول الرش المثالي لابتكار توقيعك الخاص.'
            : 'Calculate olfactory compatibility, discover bridge notes, and get exact spraying protocols for signature blends.',
      ),
      (
        icon: Icons.wb_sunny_outlined,
        title: isAr ? 'توصية يومية حسب الطقس' : 'Live Weather Scent Advisor',
        subtitle: isAr
            ? 'يرشّح لك سياج العطر أو التوليفة الأنسب لدرجة الحرارة والرطوبة ومناسبتك اليومية بضغطة واحدة.'
            : 'Match your daily fragrance and layering combos to real-time temperature, humidity, and occasion.',
      ),
    ];

    final isLast = _currentPage == pages.length - 1;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0D),
        body: Stack(
          children: [
            // Ambient golden luxury glow
            Positioned(
              top: -120,
              right: -80,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFB8864B).withValues(alpha: 0.10),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton.icon(
                          onPressed: widget.onToggleLanguage,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD4AF37),
                            side: BorderSide(
                              color: const Color(0xFFD4AF37)
                                  .withValues(alpha: 0.45),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.translate_rounded, size: 18),
                          label: Text(isAr ? 'English' : 'العربية'),
                        ),
                        TextButton(
                          onPressed: widget.onFinish,
                          child: Text(
                            isAr ? 'تخطي' : 'Skip',
                            style: const TextStyle(
                              color: Color(0xFFA39E93),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isAr ? 'سيّاج  |  SILLAGE' : 'SILLAGE  |  سيّاج',
                    style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 16,
                      letterSpacing: 3.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: pages.length,
                      onPageChanged: (i) => setState(() => _currentPage = i),
                      itemBuilder: (_, index) {
                        final item = pages[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 28,
                          ),
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 20,
                                  sigmaY: 20,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(28),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: const Color(0xFFD4AF37)
                                          .withValues(alpha: 0.28),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 84,
                                        height: 84,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xFFD4AF37)
                                              .withValues(alpha: 0.14),
                                          border: Border.all(
                                            color: const Color(0xFFD4AF37)
                                                .withValues(alpha: 0.5),
                                          ),
                                        ),
                                        child: Icon(
                                          item.icon,
                                          size: 40,
                                          color: const Color(0xFFD4AF37),
                                        ),
                                      ),
                                      const SizedBox(height: 28),
                                      Text(
                                        item.title,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFF5F2EB),
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        item.subtitle,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFA39E93),
                                          fontSize: 15,
                                          height: 1.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(pages.length, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFD4AF37)
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (isLast) {
                            widget.onFinish();
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: const Color(0xFF0A0A0D),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          isLast
                              ? (isAr ? 'ابدأ تجربتك العطرية' : 'Enter SILLAGE')
                              : (isAr ? 'التالي' : 'Next'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
