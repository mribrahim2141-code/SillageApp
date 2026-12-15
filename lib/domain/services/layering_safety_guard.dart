import '../entities/perfume.dart';

/// Social proximity & venue settings common in Gulf daily life.
enum SocialVenue {
  closedOffice(
    labelAr: 'مكتب / اجتماع',
    labelEn: 'Office / Meeting',
    maxIntensity: 5.5,
  ),
  carTransit(
    labelAr: 'سيارة / مشوار',
    labelEn: 'Car / Close Space',
    maxIntensity: 4.8,
  ),
  majlis(
    labelAr: 'مجلس وضيافة',
    labelEn: 'Gulf Majlis',
    maxIntensity: 8.2,
  ),
  weddingGala(
    labelAr: 'زواج ومناسبة',
    labelEn: 'Wedding / Gala',
    maxIntensity: 9.8,
  ),
  outdoorNight(
    labelAr: 'جلسة خارجية',
    labelEn: 'Outdoor Night',
    maxIntensity: 8.8,
  );

  const SocialVenue({
    required this.labelAr,
    required this.labelEn,
    required this.maxIntensity,
  });

  final String labelAr;
  final String labelEn;
  final double maxIntensity;

  String localizedLabel(bool isArabic) => isArabic ? labelAr : labelEn;
}

/// Preventive safety rating before spraying a layering combination.
enum LayerSafetyStatus {
  safeGreen,
  cautionAmber,
  clashRed,
}

/// Structured preventive report protecting the user from clashing or cloying blends.
class LayeringSafetyReport {
  const LayeringSafetyReport({
    required this.status,
    required this.headlineAr,
    required this.headlineEn,
    required this.sillageRadiusAr,
    required this.sillageRadiusEn,
    required this.safeBaseSprays,
    required this.safeTopSprays,
    required this.warningsAr,
    required this.warningsEn,
    required this.ritualStepsAr,
    required this.ritualStepsEn,
  });

  final LayerSafetyStatus status;
  final String headlineAr;
  final String headlineEn;
  final String sillageRadiusAr;
  final String sillageRadiusEn;
  final int safeBaseSprays;
  final int safeTopSprays;
  final List<String> warningsAr;
  final List<String> warningsEn;
  final List<String> ritualStepsAr;
  final List<String> ritualStepsEn;
}

/// Deterministic preventive guard powering ATRA's Value #2:
/// Risk-Free Layering & Social Sillage Protection.
class LayeringSafetyGuard {
  LayeringSafetyGuard._();

  static LayeringSafetyReport evaluate({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required int compatibilityScore,
    required int baseRecommendedSprays,
    required int topRecommendedSprays,
    required List<String> bridgeNotes,
    required SocialVenue venue,
    required int tempC,
    required int humidityPct,
    required bool withBakhoor,
  }) {
    final baseNotesText = basePerfume.allNotes.join(' ').toLowerCase();
    final topNotesText = topPerfume.allNotes.join(' ').toLowerCase();
    final combinedText = '$baseNotesText $topNotesText';

    final hasSmokyOud = _containsAny(combinedText, const [
      'oud',
      'agarwood',
      'incense',
      'olibanum',
      'birch',
      'smoke',
      'عود',
      'بخور',
      'لبان',
    ]);
    final hasAquaticMarine = _containsAny(combinedText, const [
      'sea',
      'marine',
      'aquatic',
      'watery',
      'ozonic',
      'calone',
      'بحري',
      'مائي',
    ]);
    final hasHeavySweet = _containsAny(combinedText, const [
      'vanilla',
      'praline',
      'caramel',
      'honey',
      'chocolate',
      'dates',
      'tonka',
      'فانيليا',
      'كراميل',
      'عسل',
      'شوكولاتة',
    ]);
    final hasSharpLeatherTobacco = _containsAny(combinedText, const [
      'leather',
      'suede',
      'tobacco',
      'جلد',
      'تبغ',
      'توباكو',
    ]);
    final hasCleanMusk = _containsAny(combinedText, const [
      'musk',
      'مسك',
    ]);

    final warningsAr = <String>[];
    final warningsEn = <String>[];
    int riskPoints = 0;

    // 1. Direct Olfactory Clashes
    if (hasSmokyOud && hasAquaticMarine) {
      riskPoints += 45;
      warningsAr.add(
        'تضارب عطري حاد: دمج العود أو البخور الدخاني مع النوتات البحرية/المائية يولّد رائحة معدنية غير متجانسة.',
      );
      warningsEn.add(
        'Sharp olfactory clash: smoky oud/incense paired with aquatic/marine notes often turns metallic or harsh.',
      );
    }

    if (hasSharpLeatherTobacco && hasAquaticMarine && bridgeNotes.isEmpty) {
      riskPoints += 35;
      warningsAr.add(
        'تباين منفر محتمل: الجلد والتبغ الثقيل لا ينسجمان مع النوتات المائية بدون نوتة جسرية (مثل العنبر أو المسك).',
      );
      warningsEn.add(
        'Harsh contrast risk: heavy leather/tobacco clashes with watery notes without a bridging musk or amber.',
      );
    }

    if (compatibilityScore < 58) {
      riskPoints += 35;
      warningsAr.add(
        'نسبة التوافق الكيميائي منخفضة ($compatibilityScore%)؛ يُنصح بعدم المجازفة بهذه الخلطة قبل مناسبة مهمة.',
      );
      warningsEn.add(
        'Low chemical compatibility ($compatibilityScore%); avoid risking this pair before an important event.',
      );
    }

    // 2. Density & Venue Overload Calculation
    double combinedIntensity = basePerfume.family.densityWeight +
        topPerfume.family.densityWeight +
        (basePerfume.concentration.anchorWeight * 0.35) +
        (topPerfume.concentration.anchorWeight * 0.25);

    if (withBakhoor) {
      combinedIntensity += 2.2;
    }

    final isTightSpace =
        venue == SocialVenue.closedOffice || venue == SocialVenue.carTransit;

    if (combinedIntensity > venue.maxIntensity + 2.2) {
      riskPoints += 35;
      warningsAr.add(
        'فوحان خانق للمكان: كثافة هذه الخلطة${withBakhoor ? ' مع البخور' : ''} مرتفعة جداً على (${venue.labelAr}) وقد تسبب إزعاجاً للمحيطين.',
      );
      warningsEn.add(
        'Projection overload: this blend${withBakhoor ? ' + bakhoor' : ''} is too dense for (${venue.labelEn}) and may overwhelm nearby people.',
      );
    } else if (combinedIntensity > venue.maxIntensity) {
      riskPoints += 18;
      warningsAr.add(
        'كثافة ملحوظة: يفضّل تقليل عدد الرشات وتوزيعها بعيداً عن الصدر والرقبة لتناسب (${venue.labelAr}).',
      );
      warningsEn.add(
        'Noticeable density: trim spray count and keep away from the chest/neck to suit (${venue.labelEn}).',
      );
    }

    // 3. Gulf Heat & Coastal Humidity Trap
    if (tempC >= 35 && hasHeavySweet && isTightSpace) {
      riskPoints += 25;
      warningsAr.add(
        'تحذير حرارة الخليج ($tempC°C): النوتات الحلوة الثقيلة تتضاعف حدّتها مع الحر داخل الأماكن المغلقة.',
      );
      warningsEn.add(
        'Gulf heat alert ($tempC°C): heavy sweet notes turn cloying quickly in high heat and enclosed spaces.',
      );
    }

    if (humidityPct >= 65 && (hasSmokyOud || withBakhoor) && isTightSpace) {
      riskPoints += 20;
      warningsAr.add(
        'تنبيه رطوبة عالية ($humidityPct%): الرطوبة تحبس دخان العود والبخور حول الجسم؛ اكتفِ بتبخير خفيف عن بُعد.',
      );
      warningsEn.add(
        'High humidity alert ($humidityPct%): humid air traps oud & smoke close to the body; bakhoor lightly from a distance.',
      );
    }

    // 4. Venue-Calibrated Safe Dosage
    int safeBase = baseRecommendedSprays;
    int safeTop = topRecommendedSprays;

    if (isTightSpace) {
      safeBase = basePerfume.concentration.isOil
          ? 1
          : (baseRecommendedSprays - 1).clamp(1, 2);
      safeTop = topPerfume.concentration.isOil
          ? 1
          : (topRecommendedSprays - 1).clamp(1, 2);
    } else if (venue == SocialVenue.weddingGala) {
      safeBase = basePerfume.concentration.isOil
          ? 2
          : baseRecommendedSprays.clamp(2, 4);
      safeTop = topPerfume.concentration.isOil
          ? 2
          : (topRecommendedSprays + 1).clamp(2, 4);
    }

    if (withBakhoor && safeBase > 1) {
      safeBase = (safeBase - 1).clamp(1, 3);
    }

    // 5. Final Verdict & Sillage Radius
    final LayerSafetyStatus status;
    final String headlineAr;
    final String headlineEn;

    if (riskPoints >= 40) {
      status = LayerSafetyStatus.clashRed;
      headlineAr = 'توقف قبل الرش — خطر تضارب أو ثقل محرج';
      headlineEn = 'Stop Before Spraying — Clash or Overload Risk';
    } else if (riskPoints >= 18) {
      status = LayerSafetyStatus.cautionAmber;
      headlineAr = 'آمن بشرط التخفيف — التزم بالجرعة المخففة أدناه';
      headlineEn = 'Safe With Restraint — Follow Trimmed Dosage Below';
    } else {
      status = LayerSafetyStatus.safeGreen;
      headlineAr = 'توليفة آمنة ومضمونة الحضور لـ (${venue.labelAr})';
      headlineEn = 'Risk-Free & Balanced Presence for (${venue.labelEn})';
    }

    final String sillageAr;
    final String sillageEn;
    if (combinedIntensity >= 9.0) {
      sillageAr = 'واسع وقوي (يمتد لمساحة المجلس)';
      sillageEn = 'Wide & Commanding (Room-Filling)';
    } else if (combinedIntensity >= 6.5) {
      sillageAr = 'متوازن وواضح (ذراع إلى مترين)';
      sillageEn = 'Balanced & Refined (Arm\'s Length)';
    } else {
      sillageAr = 'قريب وهادئ (مثالي للاجتماعات والعمل)';
      sillageEn = 'Intimate & Clean (Ideal for Close Spaces)';
    }

    // 6. Preventive Step-by-Step Ritual Ordering
    final baseUnitAr = basePerfume.concentration.isOil ? 'مسحة' : 'رشات';
    final topUnitAr = topPerfume.concentration.isOil ? 'مسحة' : 'رشات';
    final baseUnitEn = basePerfume.concentration.isOil ? 'dab(s)' : 'spray(s)';
    final topUnitEn = topPerfume.concentration.isOil ? 'dab(s)' : 'spray(s)';

    final ritualAr = <String>[
      if (withBakhoor)
        '1. التبخير أولاً: بخّر الملابس من مسافة 25 سم قبل ارتدائها بـ 3 دقائق حتى يبرد الدخان ولا يتكتم مع الرش.',
      '${withBakhoor ? '2' : '1'}. طبقة الأساس: ضع ($safeBase $baseUnitAr) من «${basePerfume.nameAr}» على نقاط النبض الداخلية (المعصم وخلف الأذن) وانتظر 45 ثانية.',
      '${withBakhoor ? '3' : '2'}. طبقة التوازن: وزّع ($safeTop $topUnitAr) من «${topPerfume.nameAr}» على الملابس (الكتفين أو الشماغ) دون رش الطبقتين على نفس البقعة.',
      if (riskPoints >= 40 && !hasCleanMusk)
        'تنبيه وقائي: إذا رغبت في تليين الحدة، أضف مسحة خفيفة من المسك الأبيض كفاصل بين الطبقتين أو جرّب التوليفة على المعصم أولاً.',
    ];

    final ritualEn = <String>[
      if (withBakhoor)
        '1. Bakhoor First: Scent garments from 25 cm away 3 minutes before dressing so smoke settles cleanly.',
      '${withBakhoor ? '2' : '1'}. Anchor Layer: Apply $safeBase $baseUnitEn of "${basePerfume.nameEn}" to pulse points and wait 45 seconds.',
      '${withBakhoor ? '3' : '2'}. Lift Layer: Apply $safeTop $topUnitEn of "${topPerfume.nameEn}" onto shoulders/outerwear without overlapping the exact same spot.',
      if (riskPoints >= 40 && !hasCleanMusk)
        'Preventive Tip: Add a light touch of White Musk as a buffer between layers, or test on one wrist before dressing.',
    ];

    return LayeringSafetyReport(
      status: status,
      headlineAr: headlineAr,
      headlineEn: headlineEn,
      sillageRadiusAr: sillageAr,
      sillageRadiusEn: sillageEn,
      safeBaseSprays: safeBase,
      safeTopSprays: safeTop,
      warningsAr: warningsAr,
      warningsEn: warningsEn,
      ritualStepsAr: ritualAr,
      ritualStepsEn: ritualEn,
    );
  }

  static bool _containsAny(String haystack, List<String> terms) {
    for (final term in terms) {
      if (haystack.contains(term)) return true;
    }
    return false;
  }
}
