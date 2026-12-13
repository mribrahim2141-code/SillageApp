/// Concentration tiers ordered from lightest mist to purest oil extract.
enum PerfumeConcentration {
  edt(
    code: 'EDT',
    labelEn: 'Eau de Toilette',
    labelAr: 'أو دو تواليت',
    shortEn: 'EDT',
    shortAr: 'تواليت',
    anchorWeight: 1.0,
    mlPerApplication: 0.1,
    isOil: false,
  ),
  edp(
    code: 'EDP',
    labelEn: 'Eau de Parfum',
    labelAr: 'أو دو بارفان',
    shortEn: 'EDP',
    shortAr: 'بارفان',
    anchorWeight: 2.0,
    mlPerApplication: 0.1,
    isOil: false,
  ),
  parfum(
    code: 'PARFUM',
    labelEn: 'Parfum',
    labelAr: 'بارفان مركز',
    shortEn: 'PARFUM',
    shortAr: 'مركز',
    anchorWeight: 3.0,
    mlPerApplication: 0.1,
    isOil: false,
  ),
  extrait(
    code: 'EXTRAIT',
    labelEn: 'Extrait de Parfum',
    labelAr: 'إكستريت دو بارفان',
    shortEn: 'EXTRAIT',
    shortAr: 'إكستريت',
    anchorWeight: 4.0,
    mlPerApplication: 0.1,
    isOil: false,
  ),
  oil(
    code: 'OIL',
    labelEn: 'Pure Perfume Oil',
    labelAr: 'دهن عطري نقي',
    shortEn: 'OIL',
    shortAr: 'دهن',
    anchorWeight: 5.0,
    mlPerApplication: 0.1,
    isOil: true,
  );

  const PerfumeConcentration({
    required this.code,
    required this.labelEn,
    required this.labelAr,
    required this.shortEn,
    required this.shortAr,
    required this.anchorWeight,
    required this.mlPerApplication,
    required this.isOil,
  });

  final String code;
  final String labelEn;
  final String labelAr;
  final String shortEn;
  final String shortAr;
  final double anchorWeight;
  final double mlPerApplication;
  final bool isOil;

  String localizedLabel(bool isArabic) => isArabic ? labelAr : labelEn;
  String localizedShort(bool isArabic) => isArabic ? shortAr : shortEn;

  static PerfumeConcentration fromCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final value in PerfumeConcentration.values) {
      if (value.code == normalized) {
        return value;
      }
    }
    return PerfumeConcentration.edp;
  }
}

/// Primary olfactory families covering niche, designer, and Middle Eastern perfumery.
enum OlfactoryFamily {
  woodyOud(
    code: 'WOODY_OUD',
    labelEn: 'Woody & Oud',
    labelAr: 'خشبي وعود',
    densityWeight: 5.0,
    isHeavy: true,
    isFresh: false,
  ),
  amberOriental(
    code: 'AMBER_ORIENTAL',
    labelEn: 'Amber Oriental',
    labelAr: 'عنبر شرقي',
    densityWeight: 4.5,
    isHeavy: true,
    isFresh: false,
  ),
  citrus(
    code: 'CITRUS',
    labelEn: 'Citrus',
    labelAr: 'حمضي منعش',
    densityWeight: 1.0,
    isHeavy: false,
    isFresh: true,
  ),
  floral(
    code: 'FLORAL',
    labelEn: 'Floral',
    labelAr: 'زهري',
    densityWeight: 2.2,
    isHeavy: false,
    isFresh: true,
  ),
  spicy(
    code: 'SPICY',
    labelEn: 'Spicy',
    labelAr: 'تابلي دافئ',
    densityWeight: 3.5,
    isHeavy: true,
    isFresh: false,
  ),
  aromatic(
    code: 'AROMATIC',
    labelEn: 'Aromatic',
    labelAr: 'عطري أروماتيك',
    densityWeight: 2.0,
    isHeavy: false,
    isFresh: true,
  ),
  leather(
    code: 'LEATHER',
    labelEn: 'Leather',
    labelAr: 'جلدي فاخر',
    densityWeight: 4.8,
    isHeavy: true,
    isFresh: false,
  ),
  gourmand(
    code: 'GOURMAND',
    labelEn: 'Gourmand',
    labelAr: 'جورماند حلو',
    densityWeight: 4.2,
    isHeavy: true,
    isFresh: false,
  );

  const OlfactoryFamily({
    required this.code,
    required this.labelEn,
    required this.labelAr,
    required this.densityWeight,
    required this.isHeavy,
    required this.isFresh,
  });

  final String code;
  final String labelEn;
  final String labelAr;
  final double densityWeight;
  final bool isHeavy;
  final bool isFresh;

  String localizedLabel(bool isArabic) => isArabic ? labelAr : labelEn;

  static OlfactoryFamily fromCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final value in OlfactoryFamily.values) {
      if (value.code == normalized) {
        return value;
      }
    }
    return OlfactoryFamily.woodyOud;
  }
}

/// Occasions supported by the Daily Scent & Weather Advisor and Wear Log.
enum ScentOccasion {
  work(code: 'work', labelEn: 'Work', labelAr: 'العمل'),
  evening(code: 'evening', labelEn: 'Evening', labelAr: 'سهرة'),
  formal(code: 'formal', labelEn: 'Formal', labelAr: 'رسمي'),
  summerDay(code: 'summer_day', labelEn: 'Summer Day', labelAr: 'نهار صيفي');

  const ScentOccasion({
    required this.code,
    required this.labelEn,
    required this.labelAr,
  });

  final String code;
  final String labelEn;
  final String labelAr;

  String localizedLabel(bool isArabic) => isArabic ? labelAr : labelEn;

  static ScentOccasion fromCode(String code) {
    final normalized = code.trim().toLowerCase();
    for (final value in ScentOccasion.values) {
      if (value.code == normalized) {
        return value;
      }
    }
    return ScentOccasion.work;
  }
}

/// Realistic offline weather presets for quick climate simulation.
class ClimatePreset {
  const ClimatePreset({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.tempC,
    required this.humidityPct,
    required this.defaultOccasion,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final int tempC;
  final int humidityPct;
  final ScentOccasion defaultOccasion;

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;

  static const List<ClimatePreset> defaults = [
    ClimatePreset(
      id: 'riyadh_summer',
      nameEn: 'Riyadh Dry Heat',
      nameAr: 'صيف الرياض الجاف',
      tempC: 42,
      humidityPct: 16,
      defaultOccasion: ScentOccasion.summerDay,
    ),
    ClimatePreset(
      id: 'dubai_humid',
      nameEn: 'Dubai Coastal',
      nameAr: 'دبي الساحلي الرطب',
      tempC: 36,
      humidityPct: 72,
      defaultOccasion: ScentOccasion.summerDay,
    ),
    ClimatePreset(
      id: 'spring_mild',
      nameEn: 'Mild Spring',
      nameAr: 'ربيع معتدل',
      tempC: 23,
      humidityPct: 45,
      defaultOccasion: ScentOccasion.work,
    ),
    ClimatePreset(
      id: 'paris_autumn',
      nameEn: 'Paris Autumn',
      nameAr: 'خريف باريس',
      tempC: 14,
      humidityPct: 60,
      defaultOccasion: ScentOccasion.formal,
    ),
    ClimatePreset(
      id: 'winter_gala',
      nameEn: 'Crisp Winter Night',
      nameAr: 'ليلة شتوية باردة',
      tempC: 9,
      humidityPct: 52,
      defaultOccasion: ScentOccasion.evening,
    ),
  ];
}
