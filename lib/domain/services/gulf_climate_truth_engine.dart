import '../entities/enums.dart';
import '../entities/perfume.dart';

/// Represents a distinct Gulf regional climate profile affecting scent evaporation & projection.
class GulfCityProfile {
  const GulfCityProfile({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.climateTagAr,
    required this.climateTagEn,
    required this.tempC,
    required this.humidityPct,
    required this.physicsNoteAr,
    required this.physicsNoteEn,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String climateTagAr;
  final String climateTagEn;
  final int tempC;
  final int humidityPct;
  final String physicsNoteAr;
  final String physicsNoteEn;

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
  String localizedTag(bool isArabic) => isArabic ? climateTagAr : climateTagEn;
  String localizedPhysics(bool isArabic) =>
      isArabic ? physicsNoteAr : physicsNoteEn;

  static const List<GulfCityProfile> presets = [
    GulfCityProfile(
      id: 'jeddah',
      nameAr: 'جدة',
      nameEn: 'Jeddah',
      climateTagAr: 'ساحلي رطب',
      climateTagEn: 'Coastal Humid',
      tempC: 37,
      humidityPct: 74,
      physicsNoteAr:
          'الرطوبة العالية (74%) تكثّف النوتات الثقيلة والسويت وتجعلها خانقة، بينما تحافظ على ثبات العطور الحمضية والمسك النظيف لفترة أطول.',
      physicsNoteEn:
          'High coastal humidity (74%) amplifies dense/sweet scents into cloying clouds while helping clean musks and citruses cling longer.',
    ),
    GulfCityProfile(
      id: 'riyadh',
      nameAr: 'الرياض',
      nameEn: 'Riyadh',
      climateTagAr: 'حر جاف',
      climateTagEn: 'Extreme Dry Heat',
      tempC: 44,
      humidityPct: 15,
      physicsNoteAr:
          'الحر الجاف (44°C) يسرّع تبخّر الافتتاحية الحمضية خلال 40 دقيقة على البشرة؛ الرش على الملابس وترطيب الجلد يضاعف الثبات.',
      physicsNoteEn:
          'Extreme dry heat (44°C) flash-evaporates citrus tops off skin within 40 minutes; moisturizing and spraying fabric dramatically extend wear.',
    ),
    GulfCityProfile(
      id: 'dammam',
      nameAr: 'الدمام والخبر',
      nameEn: 'Dammam & Khobar',
      climateTagAr: 'شرقي رطب حار',
      climateTagEn: 'Hot & Humid Gulf',
      tempC: 41,
      humidityPct: 68,
      physicsNoteAr:
          'اجتماع الحرارة والرطوبة العالية يتطلب عطور أروماتيك وحمضيات بقاعدة خشبية متوازنة مع تقليل الرشات القريبة من الرقبة.',
      physicsNoteEn:
          'Combined heat and 68% humidity favor crisp aromatic-woody structures with lighter neck application.',
    ),
    GulfCityProfile(
      id: 'dubai',
      nameAr: 'دبي وأبوظبي',
      nameEn: 'Dubai & Abu Dhabi',
      climateTagAr: 'ساحلي / تكييف بارد',
      climateTagEn: 'Coastal / Strong AC',
      tempC: 39,
      humidityPct: 66,
      physicsNoteAr:
          'الانتقال المتكرر بين الحر الخارجي والتكييف البارد يبرز العطور المتعددة الطبقات (حمضيات في القمة وعنبر خفيف أو مسك في القاعدة).',
      physicsNoteEn:
          'Shifting between outdoor heat and cold indoor AC rewards multi-layered scents with fresh tops and clean amber/musk bases.',
    ),
    GulfCityProfile(
      id: 'abha_taif',
      nameAr: 'أبها والطائف',
      nameEn: 'Abha & Taif',
      climateTagAr: 'جبلي معتدل',
      climateTagEn: 'Cool Highland',
      tempC: 22,
      humidityPct: 48,
      physicsNoteAr:
          'أجواء معتدلة مثالية تسمح بتدرّج الهرم العطري بالكامل ببطء وثبات متوازن للورد الطائفي والعود والعطور الزهرية والتوابل.',
      physicsNoteEn:
          'Balanced highland air lets full olfactory pyramids unfold slowly—ideal for Taif rose, florals, spices, and refined oud.',
    ),
    GulfCityProfile(
      id: 'gulf_winter',
      nameAr: 'شتاء الخليج',
      nameEn: 'Gulf Winter Night',
      climateTagAr: 'بارد جاف',
      climateTagEn: 'Crisp Dry Winter',
      tempC: 13,
      humidityPct: 35,
      physicsNoteAr:
          'ذروة أداء دهن العود والتبغ والعنبر والفانيليا والجلود؛ البرودة تبطئ التبخر وتمنحك فوحاناً ملكياً يدوم لأكثر من 10 ساعات.',
      physicsNoteEn:
          'Peak season for Dehn Al-Oud, tobacco, amber, vanilla, and leather—cool dry air slows evaporation for 10h+ royal projection.',
    ),
  ];

  static GulfCityProfile byId(String id) {
    for (final city in presets) {
      if (city.id == id) return city;
    }
    return presets.first;
  }

  static GulfCityProfile fromLiveWeather({
    required int tempC,
    required int humidityPct,
  }) {
    final bool isHot = tempC >= 34;
    final bool isHumid = humidityPct >= 60;
    final String tagAr;
    final String tagEn;
    final String noteAr;
    final String noteEn;

    if (isHot && isHumid) {
      tagAr = 'حار ورطب حالياً';
      tagEn = 'Hot & Humid Live';
      noteAr =
          'الطقس الحالي ($tempC°C • رطوبة $humidityPct%) يثقّل العطور الحلوة والدخانية ويكافئ العطور النظيفة والمسك والحمضيات.';
      noteEn =
          'Current climate ($tempC°C • $humidityPct% RH) turns heavy sweets cloying and favors clean musks and fresh citruses.';
    } else if (isHot) {
      tagAr = 'حار وجاف حالياً';
      tagEn = 'Hot & Dry Live';
      noteAr =
          'الحرارة الجافة ($tempC°C • رطوبة $humidityPct%) تسرّع تطاير العطور الخفيفة عن البشرة؛ وزّع أغلب الرشات على الملابس لثبات أطول.';
      noteEn =
          'Dry heat ($tempC°C • $humidityPct% RH) evaporates light scents off skin fast; shift sprays onto clothing for longer hold.';
    } else if (tempC <= 18) {
      tagAr = 'بارد ومثالي للعود';
      tagEn = 'Cool Oud Weather';
      noteAr =
          'الأجواء الباردة ($tempC°C) تبرز عمق العود والعنبر والتبغ والتوابل بأعلى ثبات وفوحان دون أي ثقل مزعج.';
      noteEn =
          'Cool air ($tempC°C) unlocks peak longevity and depth for oud, amber, tobacco, and spicy compositions.';
    } else {
      tagAr = 'معتدل ومتوازن';
      tagEn = 'Mild & Balanced';
      noteAr =
          'درجة الحرارة المعتدلة ($tempC°C • رطوبة $humidityPct%) مناسبة لمعظم العائلات العطرية بجرعات متوازنة.';
      noteEn =
          'Mild conditions ($tempC°C • $humidityPct% RH) suit almost every olfactory family with balanced spraying.';
    }

    return GulfCityProfile(
      id: 'live',
      nameAr: 'طقس اليوم',
      nameEn: 'Live Weather',
      climateTagAr: tagAr,
      climateTagEn: tagEn,
      tempC: tempC,
      humidityPct: humidityPct,
      physicsNoteAr: noteAr,
      physicsNoteEn: noteEn,
    );
  }
}

/// Performance verdict in Gulf conditions.
enum GulfClimateFit {
  ideal,
  manageable,
  heatTrap,
}

/// Complete Gulf reality evaluation for a single bottle against a Gulf city climate.
class GulfBottleTruth {
  const GulfBottleTruth({
    required this.perfume,
    required this.city,
    required this.fit,
    required this.fitScore,
    required this.europeanRatedHours,
    required this.gulfSkinHours,
    required this.gulfFabricHours,
    required this.skinSprays,
    required this.fabricSprays,
    required this.projectionLabelAr,
    required this.projectionLabelEn,
    required this.realitySummaryAr,
    required this.realitySummaryEn,
    required this.proTipAr,
    required this.proTipEn,
    required this.benefitsFromMaceration,
  });

  final Perfume perfume;
  final GulfCityProfile city;
  final GulfClimateFit fit;

  /// Survival & comfort score in this Gulf climate (0..100).
  final int fitScore;

  /// Typical European/cool-climate review rating in hours.
  final double europeanRatedHours;

  /// Realistic Gulf longevity on bare skin in hours.
  final double gulfSkinHours;

  /// Realistic Gulf longevity on fabric (Thobe/Clothes) in hours.
  final double gulfFabricHours;

  final int skinSprays;
  final int fabricSprays;
  final String projectionLabelAr;
  final String projectionLabelEn;
  final String realitySummaryAr;
  final String realitySummaryEn;
  final String proTipAr;
  final String proTipEn;
  final bool benefitsFromMaceration;

  int get totalSprays => skinSprays + fabricSprays;
}

/// Deterministic offline engine powering ATRA's Value #4:
/// Hyper-Local Gulf Climate Truth (real Gulf longevity, evaporation & dosage).
class GulfClimateTruthEngine {
  GulfClimateTruthEngine._();

  static GulfBottleTruth evaluate({
    required Perfume perfume,
    required GulfCityProfile city,
  }) {
    final notesLower = perfume.allNotes.join(' ').toLowerCase();
    final isOil = perfume.concentration.isOil;

    // 1. Baseline European cool-climate longevity estimate (hours)
    double euroHours = 5.5;
    switch (perfume.concentration) {
      case PerfumeConcentration.edt:
        euroHours = 5.0;
      case PerfumeConcentration.edp:
        euroHours = 7.5;
      case PerfumeConcentration.parfum:
        euroHours = 9.0;
      case PerfumeConcentration.extrait:
        euroHours = 10.5;
      case PerfumeConcentration.oil:
        euroHours = 11.5;
    }

    if (perfume.family.isHeavy) {
      euroHours += 1.5;
    } else if (perfume.family == OlfactoryFamily.citrus) {
      euroHours -= 1.0;
    }
    euroHours = euroHours.clamp(4.0, 14.0);

    // 2. Gulf Thermal Evaporation & Humidity Multipliers
    double skinMultiplier = 1.0;
    double fabricMultiplier = 1.15;
    int fitScore = 76;

    final bool extremeDryHeat = city.tempC >= 38 && city.humidityPct <= 30;
    final bool hotHumid = city.tempC >= 33 && city.humidityPct >= 58;
    final bool coolWeather = city.tempC <= 20;

    final bool hasHeavySweet = _hasAny(notesLower, const [
      'vanilla',
      'praline',
      'caramel',
      'honey',
      'chocolate',
      'dates',
      'tonka',
      'فانيليا',
      'عسل',
      'كراميل',
    ]);
    final bool hasOudSmoke = _hasAny(notesLower, const [
      'oud',
      'agarwood',
      'incense',
      'tobacco',
      'leather',
      'عود',
      'بخور',
      'تبغ',
      'جلد',
    ]);
    final bool hasFreshCitrusMusk = _hasAny(notesLower, const [
      'bergamot',
      'lemon',
      'orange',
      'grapefruit',
      'mint',
      'neroli',
      'white musk',
      'sea',
      'برغموت',
      'ليمون',
      'مسك',
    ]);

    if (extremeDryHeat) {
      // Riyadh-style 44°C dry heat: skin evaporates volatile molecules fast
      if (perfume.family.isFresh) {
        skinMultiplier = isOil ? 0.85 : 0.56;
        fabricMultiplier = isOil ? 0.95 : 0.82;
        fitScore = hasFreshCitrusMusk ? 88 : 80;
      } else if (perfume.family.isHeavy) {
        skinMultiplier = isOil ? 0.90 : 0.72;
        fabricMultiplier = isOil ? 1.0 : 0.90;
        fitScore = (hasHeavySweet || hasOudSmoke) ? 44 : 58;
      } else {
        skinMultiplier = 0.68;
        fabricMultiplier = 0.86;
        fitScore = 74;
      }
    } else if (hotHumid) {
      // Jeddah / Dammam / Dubai humid heat: heavy sweets & smoky oud turn cloying
      if (perfume.family.isFresh || hasFreshCitrusMusk) {
        skinMultiplier = isOil ? 0.92 : 0.74;
        fabricMultiplier = isOil ? 1.0 : 0.92;
        fitScore = 92;
      } else if (perfume.family.isHeavy) {
        skinMultiplier = isOil ? 0.95 : 0.82;
        fabricMultiplier = isOil ? 1.05 : 0.95;
        fitScore = hasHeavySweet ? 38 : (hasOudSmoke ? 46 : 56);
      } else {
        skinMultiplier = 0.80;
        fabricMultiplier = 0.94;
        fitScore = 76;
      }
    } else if (coolWeather) {
      // Gulf Winter / Abha cool nights: heavy orientals shine, light citruses feel subdued
      if (perfume.family.isHeavy || hasOudSmoke || hasHeavySweet) {
        skinMultiplier = 1.08;
        fabricMultiplier = 1.25;
        fitScore = 96;
      } else if (perfume.family == OlfactoryFamily.citrus) {
        skinMultiplier = 0.78;
        fabricMultiplier = 0.92;
        fitScore = 62;
      } else {
        skinMultiplier = 0.96;
        fabricMultiplier = 1.12;
        fitScore = 84;
      }
    } else {
      // Mild highland / transition weather
      skinMultiplier = 0.92;
      fabricMultiplier = 1.10;
      fitScore = 88;
    }

    // Oils hold up significantly better on skin in dry heat
    if (isOil && extremeDryHeat) {
      fitScore = (fitScore + 10).clamp(35, 96);
    }

    final gulfSkin = double.parse(
      (euroHours * skinMultiplier).clamp(2.0, 14.0).toStringAsFixed(1),
    );
    final gulfFabric = double.parse(
      (euroHours * fabricMultiplier).clamp(gulfSkin + 0.5, 16.0).toStringAsFixed(1),
    );

    // 3. Exact Skin vs. Fabric Dosage Calibration
    int skinSprays;
    int fabricSprays;

    if (isOil) {
      skinSprays = (hotHumid && perfume.family.isHeavy) ? 1 : 2;
      fabricSprays = 0;
    } else if (extremeDryHeat) {
      if (perfume.family.isFresh) {
        skinSprays = 2;
        fabricSprays = 4; // Shift majority to Thobe/clothes to beat dry heat
      } else if (perfume.family.isHeavy) {
        skinSprays = 1;
        fabricSprays = 1;
      } else {
        skinSprays = 2;
        fabricSprays = 3;
      }
    } else if (hotHumid) {
      if (perfume.family.isFresh) {
        skinSprays = 2;
        fabricSprays = 3;
      } else if (perfume.family.isHeavy) {
        skinSprays = 1;
        fabricSprays = 1;
      } else {
        skinSprays = 2;
        fabricSprays = 2;
      }
    } else if (coolWeather) {
      skinSprays = perfume.family.isHeavy ? 2 : 3;
      fabricSprays = perfume.family.isHeavy ? 3 : 2;
    } else {
      skinSprays = 2;
      fabricSprays = 2;
    }

    // 4. Verdict, Projection & Actionable Pro Tip
    final GulfClimateFit fit;
    if (fitScore >= 78) {
      fit = GulfClimateFit.ideal;
    } else if (fitScore >= 55) {
      fit = GulfClimateFit.manageable;
    } else {
      fit = GulfClimateFit.heatTrap;
    }

    final String projAr;
    final String projEn;
    final String summaryAr;
    final String summaryEn;
    final String tipAr;
    final String tipEn;

    if (fit == GulfClimateFit.heatTrap) {
      projAr = hotHumid ? 'ثقيل ومكتوم في الرطوبة' : 'حاد جداً مع الحرارة';
      projEn = hotHumid ? 'Cloying in Humidity' : 'Overbearing in Heat';
      summaryAr =
          'رغم تقييمه العالي أوروبياً (${euroHours.toStringAsFixed(1)} س)، إلا أن نوتاته الثقيلة تصبح حادة في أجواء ${city.nameAr} (${city.tempC}°C). يُنصح بحفظه للمساء والمكيفات أو تخفيفه جداً.';
      summaryEn =
          'Despite strong cool-climate ratings (${euroHours.toStringAsFixed(1)}h), its dense notes turn heavy in ${city.nameEn} (${city.tempC}°C). Save for AC nights or apply minimally.';
      tipAr = isOil
          ? 'اكتفِ بمسحة واحدة خلف الأذن فقط وتجنب منطقة الصدر في هذا الجو.'
          : 'لا تتجاوز ${skinSprays + fabricSprays} رشات بعيداً عن الرقبة، أو استبدله بعطر حمضي/مسكي لنهار ${city.nameAr}.';
      tipEn = isOil
          ? 'Limit to 1 dab behind the ears and avoid the chest in this climate.'
          : 'Cap at ${skinSprays + fabricSprays} sprays away from the neck, or switch to a fresh scent for ${city.nameEn} daytime.';
    } else if (extremeDryHeat && perfume.family.isFresh && !isOil) {
      projAr = 'انتعاش فوري • تبخر سريع عن الجلد';
      projEn = 'Crisp Opening • Fast Skin Evaporation';
      summaryAr =
          'يناسبك تماماً في نهار ${city.nameAr}، لكن الجفاف (${city.humidityPct}%) يقلّص ثباته على البشرة من ${euroHours.toStringAsFixed(1)} س إلى $gulfSkin س فقط، بينما يصل على الثوب إلى $gulfFabric س.';
      summaryEn =
          'Great match for ${city.nameEn}, but ${city.humidityPct}% dry air trims skin hold from ${euroHours.toStringAsFixed(1)}h down to ${gulfSkin}h—while fabric holds ${gulfFabric}h.';
      tipAr =
          'رطّب البشرة بكريم غير معطّر قبل الرش، ووجّه $fabricSprays رشات على الكتفين والملابس لمضاعفة الثبات.';
      tipEn =
          'Moisturize skin with unscented lotion first and place $fabricSprays sprays on clothing shoulders to double longevity.';
    } else if (fit == GulfClimateFit.ideal) {
      projAr = coolWeather
          ? 'فوحان ملكي وثبات متكامل'
          : 'فوحان متوازن ومنعش لأجواء المدينة';
      projEn = coolWeather
          ? 'Royal Sillage & Full Longevity'
          : 'Balanced & Refreshing Gulf Sillage';
      summaryAr =
          'خيار مثالي لأجواء ${city.nameAr} (${city.tempC}°C • رطوبة ${city.humidityPct}%)؛ يمنحك ثباتاً فعلياً $gulfSkin س على البشرة وحتى $gulfFabric س على الملابس.';
      summaryEn =
          'Ideal match for ${city.nameEn} (${city.tempC}°C • ${city.humidityPct}% RH); expect ${gulfSkin}h realistic skin wear and up to ${gulfFabric}h on fabric.';
      tipAr = isOil
          ? 'مسحتان على نقاط النبض الدافئة (المعصم وخلف الأذن) تمنحك انتشاراً متزناً دون إثقال.'
          : 'الجرعة الذهبية: $skinSprays رشات على نقاط النبض + $fabricSprays رشات على الملابس لأداء مستقر طوال اليوم.';
      tipEn = isOil
          ? '2 dabs on warm pulse points (wrists & behind ears) deliver refined, effortless sillage.'
          : 'Golden dosage: $skinSprays pulse-point sprays + $fabricSprays garment sprays for steady all-day wear.';
    } else {
      projAr = 'أداء متوسط يحتاج ضبط الجرعة';
      projEn = 'Moderate — Needs Dosage Tuning';
      summaryAr =
          'يعمل بشكل جيد في ${city.nameAr} بمتوسط ثبات $gulfSkin س على البشرة و$gulfFabric س على الملابس بشرط الالتزام بعدد الرشات المقترح.';
      summaryEn =
          'Performs well in ${city.nameEn} at ${gulfSkin}h on skin and ${gulfFabric}h on clothes when keeping dosage controlled.';
      tipAr =
          'استخدمه في الفترات المسائية أو داخل الأماكن المكيفة للحصول على أفضل تدرّج لنوتاته.';
      tipEn =
          'Best worn in evenings or air-conditioned venues so the heart and base unfold cleanly.';
    }

    final bool benefitsMaceration = perfume.family.isHeavy ||
        perfume.concentration == PerfumeConcentration.extrait ||
        perfume.concentration == PerfumeConcentration.parfum ||
        hasOudSmoke ||
        hasHeavySweet;

    return GulfBottleTruth(
      perfume: perfume,
      city: city,
      fit: fit,
      fitScore: fitScore,
      europeanRatedHours: euroHours,
      gulfSkinHours: gulfSkin,
      gulfFabricHours: gulfFabric,
      skinSprays: skinSprays,
      fabricSprays: fabricSprays,
      projectionLabelAr: projAr,
      projectionLabelEn: projEn,
      realitySummaryAr: summaryAr,
      realitySummaryEn: summaryEn,
      proTipAr: tipAr,
      proTipEn: tipEn,
      benefitsFromMaceration: benefitsMaceration,
    );
  }

  /// Ranks the user's entire wardrobe from strongest survivor to heat-trap in a Gulf city.
  static List<GulfBottleTruth> rankWardrobe({
    required List<Perfume> wardrobe,
    required GulfCityProfile city,
  }) {
    final results = wardrobe
        .map((p) => evaluate(perfume: p, city: city))
        .toList(growable: false)
      ..sort((a, b) => b.fitScore.compareTo(a.fitScore));
    return results;
  }

  static bool _hasAny(String text, List<String> terms) {
    for (final t in terms) {
      if (text.contains(t)) return true;
    }
    return false;
  }
}
