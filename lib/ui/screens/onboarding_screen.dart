import 'dart:ui';

import 'package:flutter/material.dart';

class _AtraSlide {
  const _AtraSlide({
    required this.icon,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.highlights,
    required this.accentHex,
  });

  final IconData icon;
  final String badge;
  final String title;
  final String subtitle;
  final List<String> highlights;
  final int accentHex;
}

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
    final pages = <_AtraSlide>[
      _AtraSlide(
        icon: Icons.inventory_2_outlined,
        badge: isAr ? 'خزانتك العطرية الذكية' : 'SMART FRAGRANCE WARDROBE',
        title: isAr ? 'كل زجاجاتك ودهن العود\nفي مكان واحد' : 'Your Luxury Scent &\nOud Wardrobe',
        subtitle: isAr
            ? 'نظّم عطورك العالمية والشرقية دون الحاجة للإنترنت، وتابع المتبقي بالمليلتر وفترة تعتيق زجاجاتك الجديدة بدقة.'
            : 'Curate your niche, designer, and oriental collection offline with precise milliliter tracking and maturation timers.',
        highlights: isAr
            ? const [
                'إضافة سريعة عبر مسح الباركود أو قراءة الملصق بالكاميرا',
                'مؤقت التعتيق والراحة (Maceration) لضمان ذروة الثبات',
                'تنبيهات تلقائية قبل انخفاض مستوى الزجاجة عن 15%',
              ]
            : const [
                'Instant bottle entry via Barcode & Camera OCR scanner',
                'Maceration resting timer for peak scent maturation',
                'Automatic low-stock alerts below 15% remaining volume',
              ],
        accentHex: 0xFFD9B24C,
      ),
      _AtraSlide(
        icon: Icons.science_outlined,
        badge: isAr ? 'مختبر الدمج العطري' : 'OLFACTORY LAYER LAB',
        title: isAr ? 'ابتكر توقيعك الخاص\nبدقة كيميائية' : 'Craft Signature Blends\nWith Precision',
        subtitle: isAr
            ? 'احسب نسبة التوافق بين أي عطرين واكتشف نوتات الجسر الذهبية والنوتة المفقودة التي تفتح لك توليفات جديدة.'
            : 'Compute compatibility between any two bottles, uncover golden bridge notes, and discover missing notes for new blends.',
        highlights: isAr
            ? const [
                'اقتراح ذكي فوري لأفضل توليفة من خزانتك لطقس اليوم',
                'مكتشف النوتة المفقودة لفتح توليفات جديدة بتوافق عالٍ',
                'مشاركة بطاقات الخلطات بتصميم زجاجي فاخر بضغطة واحدة',
              ]
            : const [
                'Smart Auto-Match pairing tuned to live weather',
                'Missing Note Discovery unlocking high-harmony combos',
                'Shareable Liquid Glass blend cards in one tap',
              ],
        accentHex: 0xFF39A7B8,
      ),
      _AtraSlide(
        icon: Icons.local_fire_department_outlined,
        badge: isAr ? 'هندسة التطيّب الخليجي' : 'GULF PERFUMING RITUALS',
        title: isAr ? 'أتقن التطيّب بالعود\nوالبخور والنيش' : 'Master Dehn Al-Oud,\nBakhoor & Niche',
        subtitle: isAr
            ? 'أول مختبر يربط دهن العود وحاسبة التولة بنوع كسرة البخور ودرجة حرارة الجمر والختام بالعطر الفرنسي أو النيش.'
            : 'The first ritual lab pairing Dehn Al-Oud Tola dosing with agarwood ember-heat physics and niche finishing sprays.',
        highlights: isAr
            ? const [
                'معايرة حرارة الجمر (مرمد، متوسط، مباشر) لحماية العود',
                'ضبط عدد الرشات حسب المناسبة: مجلس، زواج، أو دوام',
                'بروتوكول زمني من 4 خطوات لأطول ثبات وفوحان ملكي',
              ]
            : const [
                'Ember heat calibration to avoid scorching fine agarwood',
                'Dosage tuned for Majlis, Wedding Gala, or Office wear',
                '4-step chronological ritual for royal longevity',
              ],
        accentHex: 0xFFC84B31,
      ),
      _AtraSlide(
        icon: Icons.bolt_rounded,
        badge: isAr ? 'الطقس والتطيّب السريع' : 'DAILY SCENT & DECANTS',
        title: isAr ? 'سجّل يومك واطلب\nعيناتك بضغطة زر' : 'One-Tap Check-in &\nDecant Concierge',
        subtitle: isAr
            ? 'يرشّح لك عَطْرَا العطر الأنسب للطقس الحي، ويسجّل استخدامك في التقويم اليومي مع خيار طلب عينات التقسيم مباشرة.'
            : 'Get live weather recommendations, log your daily scent to the calendar in one tap, and request decants anytime.',
        highlights: isAr
            ? const [
                'بطاقة تطيّب سريع أعلى الشاشة لخصم الرشات وتحديث التقويم',
                'توصيات يومية دقيقة حسب درجة الحرارة والرطوبة الحية',
                'قائمة أمنيات وطلب عينات تقسيم (Decants) وإعادة تعبئة',
              ]
            : const [
                'Home Quick Wear card syncing stock & calendar instantly',
                'Real-time temperature & humidity fragrance guidance',
                'Wishlist & 2ml/5ml Decant or full-bottle restock requests',
              ],
        accentHex: 0xFF6DD58C,
      ),
    ];

    final activeSlide = pages[_currentPage];
    final activeAccent = Color(activeSlide.accentHex);
    final isLast = _currentPage == pages.length - 1;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0A0E),
        body: Stack(
          children: [
            // Dynamic Ambient Luxury Glow matching active feature slide
            AnimatedPositioned(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              top: -110,
              right: isAr ? -70 : null,
              left: isAr ? null : -70,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                width: 310,
                height: 310,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: activeAccent.withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              bottom: -110,
              left: isAr ? -80 : null,
              right: isAr ? null : -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD9B24C).withValues(alpha: 0.09),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Top Bar: Language Toggle + Skip
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton.icon(
                          onPressed: widget.onToggleLanguage,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFEAD07A),
                            side: BorderSide(
                              color: const Color(0xFFD9B24C)
                                  .withValues(alpha: 0.45),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.translate_rounded, size: 17),
                          label: Text(isAr ? 'English' : 'العربية'),
                        ),
                        TextButton(
                          onPressed: widget.onFinish,
                          child: Text(
                            isAr ? 'تخطي' : 'Skip',
                            style: const TextStyle(
                              color: Color(0xFFA8A196),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ATRA Signature Emblem + Wordmark
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color:
                              const Color(0xFFD9B24C).withValues(alpha: 0.14),
                          border: Border.all(
                            color:
                                const Color(0xFFD9B24C).withValues(alpha: 0.55),
                          ),
                        ),
                        child: const CustomPaint(
                          painter: _AtraOnboardingEmblemPainter(
                            accentColor: Color(0xFFEAD07A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isAr ? 'عَطْرَا  |  ATRA' : 'ATRA  |  عَطْرَا',
                        style: const TextStyle(
                          color: Color(0xFFEAD07A),
                          fontSize: 18,
                          letterSpacing: 2.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),

                  // Feature Carousel
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: pages.length,
                      onPageChanged: (i) => setState(() => _currentPage = i),
                      itemBuilder: (_, index) {
                        final item = pages[index];
                        final slideAccent = Color(item.accentHex);

                        return Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 16,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 20,
                                  sigmaY: 20,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: slideAccent.withValues(alpha: 0.32),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 74,
                                        height: 74,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: slideAccent.withValues(
                                            alpha: 0.15,
                                          ),
                                          border: Border.all(
                                            color: slideAccent.withValues(
                                              alpha: 0.55,
                                            ),
                                          ),
                                        ),
                                        child: Icon(
                                          item.icon,
                                          size: 34,
                                          color: const Color(0xFFEAD07A),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: slideAccent.withValues(
                                            alpha: 0.14,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: slideAccent.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          item.badge,
                                          style: const TextStyle(
                                            color: Color(0xFFEAD07A),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        item.title,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFF6F3EC),
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        item.subtitle,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFA8A196),
                                          fontSize: 14,
                                          height: 1.55,
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.24),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.08),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children:
                                              item.highlights.map((point) {
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8,
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Padding(
                                                    padding: EdgeInsets.only(
                                                      top: 2,
                                                    ),
                                                    child: Icon(
                                                      Icons
                                                          .auto_awesome_rounded,
                                                      size: 15,
                                                      color: Color(0xFFD9B24C),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      point,
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xFFE7E2D8),
                                                        fontSize: 13,
                                                        height: 1.4,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(growable: false),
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

                  // Page Indicators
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
                              ? const Color(0xFFD9B24C)
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),

                  // Bottom Action Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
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
                          backgroundColor: const Color(0xFFD9B24C),
                          foregroundColor: const Color(0xFF0B0A0E),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          isLast
                              ? (isAr ? 'ابدأ استخدام عَطْرَا' : 'Enter ATRA')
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

class _AtraOnboardingEmblemPainter extends CustomPainter {
  const _AtraOnboardingEmblemPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final fill = Paint()
      ..color = accentColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    final cx = size.width * 0.5;
    final capRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.24),
        width: size.width * 0.26,
        height: size.height * 0.12,
      ),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(capRect, fill);
    canvas.drawRRect(capRect, stroke);

    canvas.drawLine(
      Offset(cx, size.height * 0.30),
      Offset(cx, size.height * 0.38),
      stroke,
    );

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.60),
        width: size.width * 0.48,
        height: size.height * 0.42,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(bodyRect, fill);
    canvas.drawRRect(bodyRect, stroke);

    final dropPath = Path()
      ..moveTo(cx, size.height * 0.48)
      ..quadraticBezierTo(
        cx + size.width * 0.12,
        size.height * 0.61,
        cx,
        size.height * 0.70,
      )
      ..quadraticBezierTo(
        cx - size.width * 0.12,
        size.height * 0.61,
        cx,
        size.height * 0.48,
      );
    canvas.drawPath(dropPath, stroke);
  }

  @override
  bool shouldRepaint(covariant _AtraOnboardingEmblemPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}
