/// Offline 75-fragrance Gulf & Niche catalog with bilingual OCR fuzzy matching,
/// gender filtering, and GS1 barcode origin detection for ATRA (عَطْرَا).
class CatalogFragrance {
  const CatalogFragrance({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.brandEn,
    required this.brandAr,
    required this.concentrationCode,
    required this.familyHint,
    required this.gender,
    required this.defaultSizeMl,
    required this.liquidColorHex,
    required this.topNotes,
    required this.heartNotes,
    required this.baseNotes,
    required this.idealSeasons,
    required this.keywords,
    this.barcodes = const [],
    this.isGulfHouse = false,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;
  final String concentrationCode;
  final String familyHint;

  /// 'men', 'women', or 'unisex'
  final String gender;

  final int defaultSizeMl;
  final int liquidColorHex;
  final List<String> topNotes;
  final List<String> heartNotes;
  final List<String> baseNotes;
  final List<String> idealSeasons;
  final List<String> keywords;
  final List<String> barcodes;
  final bool isGulfHouse;

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
  String localizedBrand(bool isArabic) => isArabic ? brandAr : brandEn;

  String localizedGender(bool isArabic) {
    switch (gender) {
      case 'men':
        return isArabic ? 'رجالي' : 'Men';
      case 'women':
        return isArabic ? 'نسائي' : 'Women';
      default:
        return isArabic ? 'يونيسكس' : 'Unisex';
    }
  }
}

class CatalogMatchResult {
  const CatalogMatchResult({
    required this.fragrance,
    required this.confidence,
    required this.matchedBy,
  });

  final CatalogFragrance fragrance;

  /// Match confidence from 0 to 100.
  final int confidence;

  /// 'barcode', 'ocr_exact', 'ocr_fuzzy', or 'search'.
  final String matchedBy;
}

class BarcodeOriginHint {
  const BarcodeOriginHint({
    required this.countryAr,
    required this.countryEn,
    required this.isGulfOrigin,
  });

  final String countryAr;
  final String countryEn;
  final bool isGulfOrigin;
}

class GulfNicheCatalogService {
  GulfNicheCatalogService._();

  static const Set<String> _noiseTokens = {
    'eau',
    'de',
    'parfum',
    'toilette',
    'cologne',
    'extrait',
    'intense',
    'spray',
    'natural',
    'vaporisateur',
    'pour',
    'homme',
    'femme',
    'fl',
    'oz',
    'ml',
    '100ml',
    '50ml',
    '75ml',
    '200ml',
    'عطر',
    'مل',
    'او',
    'دو',
    'بارفيوم',
    'بيرفيوم',
    'تواليت',
    'بخاخ',
    'اصلي',
  };

  /// Complete 75-bottle offline catalog covering Gulf houses, niche icons & designer staples.
  static const List<CatalogFragrance> entries = [
    // ── 1. إبراهيم القرشي (Ibrahim Al Qurashi) [6] ──────────────────────────
    CatalogFragrance(
      id: 'ibraq_blue_oud',
      nameEn: 'Blue Oud',
      nameAr: 'العود الأزرق',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Bergamot', 'Iris', 'Cardamom'],
      heartNotes: ['Indian Oud', 'Incense', 'Leather'],
      baseNotes: ['Amber', 'Sandalwood', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['blue oud', 'ibrahim', 'ibraq', 'qurashi', 'العود الازرق', 'ابراهيم القرشي', 'ابراق'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ibraq_cullinan_diamond_iris',
      nameEn: 'Cullinan Diamond Iris',
      nameAr: 'كولينان دايموند آيريس',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Bergamot', 'Pink Pepper', 'Violet'],
      heartNotes: ['Iris', 'Jasmine', 'Rose'],
      baseNotes: ['White Musk', 'Cedarwood', 'Amber'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['cullinan', 'diamond iris', 'ibraq', 'كولينان', 'دايموند ايريس', 'ابراهيم القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ibraq_white_regent_diamond',
      nameEn: 'White Regent Diamond',
      nameAr: 'وايت ريجنت دايموند',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFD9B24C,
      topNotes: ['Saffron', 'Bergamot', 'Mandarin'],
      heartNotes: ['Leather', 'Jasmine', 'Caramel'],
      baseNotes: ['Amber', 'Oud', 'Vanilla'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['white regent', 'regent diamond', 'وايت ريجنت', 'ريجنت دايموند', 'ابراهيم القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ibraq_spanish_tobacco',
      nameEn: 'Spanish Tobacco',
      nameAr: 'توباكو سبانش',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 200,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Cinnamon', 'Cardamom', 'Apple'],
      heartNotes: ['Tobacco', 'Honey', 'Iris'],
      baseNotes: ['Vanilla', 'Tonka Bean', 'Amber'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['spanish tobacco', 'tobacco', 'سبانش توباكو', 'توباكو سبانش', 'ابراهيم القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ibraq_special_musk',
      nameEn: 'Musk Al Khass',
      nameAr: 'المسك الخاص',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      concentrationCode: 'Oil',
      familyHint: 'floral_musk',
      gender: 'unisex',
      defaultSizeMl: 12,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['White Flowers', 'Aldehydes'],
      heartNotes: ['Powdery Rose', 'Lily'],
      baseNotes: ['White Musk', 'Sandalwood'],
      idealSeasons: ['Spring', 'Summer', 'Autumn', 'Winter'],
      keywords: ['musk al khass', 'special musk', 'المسك الخاص', 'مسك ابراهيم القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ibraq_arabian_tobacco',
      nameEn: 'Arabian Tobacco',
      nameAr: 'أرابيان توباكو',
      brandEn: 'Ibrahim Al Qurashi',
      brandAr: 'إبراهيم القرشي',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Ginger', 'Cardamom', 'Pink Pepper'],
      heartNotes: ['Tobacco Leaf', 'Cacao', 'Incense'],
      baseNotes: ['Amber', 'Oud', 'Vanilla'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['arabian tobacco', 'ارابيان توباكو', 'توباكو عربي', 'ابراهيم القرشي'],
      isGulfHouse: true,
    ),

    // ── 2. عبدالصمد القرشي (Abdul Samad Al Qurashi) [5] ─────────────────────
    CatalogFragrance(
      id: 'asq_safari_extreme',
      nameEn: 'Safari Extreme',
      nameAr: 'سفاري إكستريم',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 75,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Bergamot', 'Spices', 'Cardamom'],
      heartNotes: ['Vanilla', 'Woody Notes', 'Incense'],
      baseNotes: ['Oud', 'Amber', 'Sandalwood'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['safari extreme', 'asq', 'abdul samad', 'سفاري اكستريم', 'سفاري', 'عبدالصمد القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'asq_body_musk',
      nameEn: 'Body Musk',
      nameAr: 'مسك الجسم',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
      concentrationCode: 'Oil',
      familyHint: 'floral_musk',
      gender: 'unisex',
      defaultSizeMl: 12,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Clean Aldehydes', 'White Rose'],
      heartNotes: ['Jasmine', 'Lily of the Valley'],
      baseNotes: ['White Musk', 'Ambergris'],
      idealSeasons: ['Spring', 'Summer', 'Autumn', 'Winter'],
      keywords: ['body musk', 'asq musk', 'مسك الجسم', 'مسك العروس', 'عبدالصمد القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'asq_qurashi_blend',
      nameEn: 'Al Qurashi Blend',
      nameAr: 'خلطة القرشي',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 90,
      liquidColorHex: 0xFFD4AF37,
      topNotes: ['Taif Rose', 'Saffron'],
      heartNotes: ['Amber', 'Musk', 'Cedarwood'],
      baseNotes: ['Aged Oud', 'Sandalwood', 'Frankincense'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['qurashi blend', 'خلطة القرشي', 'خلطه القرشي', 'عبدالصمد القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'asq_kalakassi_oud',
      nameEn: 'Kalakassi Aged Oud Oil',
      nameAr: 'دهن عود كلاكاسي معتّق',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
      concentrationCode: 'Oil',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 12,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Smoky Oud', 'Woody Resins'],
      heartNotes: ['Warm Leather', 'Sweet Woods'],
      baseNotes: ['Aged Indian Oud', 'Amber'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['kalakassi', 'oud oil', 'كلاكاسي', 'دهن عود كلاكاسي', 'عبدالصمد القرشي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'asq_ramaan',
      nameEn: 'Ramaan',
      nameAr: 'رمان',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبدالصمد القرشي',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Pomegranate', 'Red Berries', 'Bergamot'],
      heartNotes: ['Damask Rose', 'Peony'],
      baseNotes: ['White Musk', 'Vanilla', 'Cedarwood'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['ramaan', 'رمان', 'عبدالصمد القرشي'],
      isGulfHouse: true,
    ),

    // ── 3. العربية للعود (Arabian Oud) [7] ──────────────────────────────────
    CatalogFragrance(
      id: 'ao_kalemat',
      nameEn: 'Kalemat',
      nameAr: 'كلمات',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFD4AF37,
      topNotes: ['Blueberry', 'Anise'],
      heartNotes: ['Rosemary', 'Cashmere Wood', 'Honey'],
      baseNotes: ['Amber', 'Musk', 'Vanilla'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['kalemat', 'arabian oud', 'كلمات', 'العربية للعود', 'العربيه للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ao_resala',
      nameEn: 'Resala',
      nameAr: 'رسالة',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Saffron'],
      heartNotes: ['Rose', 'Oud'],
      baseNotes: ['Dark Chocolate', 'Vanilla'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['resala', 'arabian oud', 'رسالة', 'رساله', 'العربية للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ao_madawi',
      nameEn: 'Madawi',
      nameAr: 'مضاوي',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 90,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Peach', 'Apple Blossom'],
      heartNotes: ['Pineapple Blossom'],
      baseNotes: ['Wild Rose', 'Musk', 'Patchouli'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['madawi', 'arabian oud', 'مضاوي', 'العربية للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ao_diwan',
      nameEn: 'Diwan',
      nameAr: 'ديوان',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Cardamom', 'Coffee'],
      heartNotes: ['Nutmeg', 'Amber'],
      baseNotes: ['Vanilla', 'Sandalwood', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['diwan', 'arabian oud', 'ديوان', 'العربية للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ao_sultani',
      nameEn: 'Sultani',
      nameAr: 'سلطاني',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      concentrationCode: 'EDP',
      familyHint: 'fresh_citrus',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF39A7B8,
      topNotes: ['Bergamot', 'Mandarin', 'Cardamom', 'Pink Pepper'],
      heartNotes: ['Damask Rose', 'Freesia', 'Red Berries'],
      baseNotes: ['Amber', 'White Musk', 'Sandalwood', 'Patchouli'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['sultani', 'arabian oud', 'سلطاني', 'العربية للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ao_amiri',
      nameEn: 'Amiri',
      nameAr: 'أميري',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      concentrationCode: 'EDP',
      familyHint: 'fresh_citrus',
      gender: 'men',
      defaultSizeMl: 75,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Bergamot', 'Tangerine', 'Pink Pepper'],
      heartNotes: ['Nutmeg', 'Patchouli', 'Cedarwood'],
      baseNotes: ['Vanilla', 'Amber', 'Musk'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['amiri', 'arabian oud', 'اميري', 'العربية للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ao_solid_black',
      nameEn: 'Solid Black',
      nameAr: 'سوليد بلاك',
      brandEn: 'Arabian Oud',
      brandAr: 'العربية للعود',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Bergamot', 'Lavender', 'Cardamom'],
      heartNotes: ['Cedarwood', 'Patchouli'],
      baseNotes: ['Amber', 'Musk', 'Vetiver'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['solid black', 'arabian oud', 'سوليد بلاك', 'العربية للعود'],
      isGulfHouse: true,
    ),

    // ── 4. عساف (Assaf) [6] ─────────────────────────────────────────────────
    CatalogFragrance(
      id: 'assaf_wild_colt',
      nameEn: 'Wild Colt',
      nameAr: 'وايلد كولت',
      brandEn: 'Assaf',
      brandAr: 'عساف',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Bergamot', 'Black Pepper', 'Incense'],
      heartNotes: ['Leather', 'Patchouli', 'Vetiver'],
      baseNotes: ['Amber', 'Oud', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['wild colt', 'assaf', 'وايلد كولت', 'عساف'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'assaf_grasse',
      nameEn: 'Grasse',
      nameAr: 'غراس',
      brandEn: 'Assaf',
      brandAr: 'عساف',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFD4AF37,
      topNotes: ['Bergamot', 'Saffron'],
      heartNotes: ['Rose', 'Jasmine', 'Praline'],
      baseNotes: ['Amber', 'Oakmoss', 'Musk'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['grasse', 'assaf', 'غراس', 'جراس', 'عساف'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'assaf_pink_diamond',
      nameEn: 'Pink Diamond',
      nameAr: 'بينك دايموند',
      brandEn: 'Assaf',
      brandAr: 'عساف',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Lychee', 'Rhubarb', 'Bergamot'],
      heartNotes: ['Turkish Rose', 'Peony', 'Vanilla'],
      baseNotes: ['White Musk', 'Cashmeran', 'Cedarwood'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['pink diamond', 'assaf', 'بينك دايموند', 'عساف'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'assaf_frankel',
      nameEn: 'Frankel',
      nameAr: 'فرانكل',
      brandEn: 'Assaf',
      brandAr: 'عساف',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFC84B31,
      topNotes: ['Cardamom', 'Bergamot', 'Pink Pepper'],
      heartNotes: ['Lavender', 'Cinnamon', 'Iris'],
      baseNotes: ['Vanilla', 'Tonka Bean', 'Amber'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['frankel', 'assaf', 'فرانكل', 'عساف'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'assaf_arrogate',
      nameEn: 'Arrogate',
      nameAr: 'أروجيت',
      brandEn: 'Assaf',
      brandAr: 'عساف',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Saffron', 'Bergamot'],
      heartNotes: ['Rose', 'Patchouli', 'Leather'],
      baseNotes: ['Oud', 'Amber', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['arrogate', 'assaf', 'اروجيت', 'عساف'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'assaf_miss_sakura',
      nameEn: 'Miss Sakura',
      nameAr: 'مس ساكورا',
      brandEn: 'Assaf',
      brandAr: 'عساف',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Cherry Blossom', 'Mandarin', 'Pear'],
      heartNotes: ['Jasmine', 'Rose'],
      baseNotes: ['White Musk', 'Vanilla', 'Sandalwood'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['miss sakura', 'sakura', 'assaf', 'مس ساكورا', 'ساكورا', 'عساف'],
      isGulfHouse: true,
    ),

    // ── 5. ريف للعطور (Reef Perfumes) [6] ───────────────────────────────────
    CatalogFragrance(
      id: 'reef_33',
      nameEn: 'Reef 33',
      nameAr: 'ريف 33',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFD4AF37,
      topNotes: ['Saffron'],
      heartNotes: ['Rosemary'],
      baseNotes: ['Oud'],
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      keywords: ['reef 33', 'reef33', 'ريف 33', 'ريف33', 'ريف للعطور'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'reef_19',
      nameEn: 'Reef 19',
      nameAr: 'ريف 19',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Lily of the Valley'],
      heartNotes: ['Jasmine'],
      baseNotes: ['White Musk'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['reef 19', 'reef19', 'ريف 19', 'ريف19', 'ريف للعطور'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'reef_11',
      nameEn: 'Reef 11',
      nameAr: 'ريف 11',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Pink Pepper'],
      heartNotes: ['Jasmine'],
      baseNotes: ['Sandalwood'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['reef 11', 'reef11', 'ريف 11', 'ريف11', 'ريف للعطور'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'reef_31',
      nameEn: 'Reef 31',
      nameAr: 'ريف 31',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFC84B31,
      topNotes: ['Saffron'],
      heartNotes: ['Amber'],
      baseNotes: ['Vanilla'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['reef 31', 'reef31', 'ريف 31', 'ريف31', 'ريف للعطور'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'reef_arab_obaya',
      nameEn: 'Arab Obaya',
      nameAr: 'عربية عبية',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Pineapple', 'Bergamot'],
      heartNotes: ['Leather', 'Cedarwood'],
      baseNotes: ['Oud', 'Amber', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['arab obaya', 'obaya', 'عربية عبية', 'عبيه', 'ريف'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'reef_summer_pink',
      nameEn: 'Summer Pink',
      nameAr: 'سمر بينك',
      brandEn: 'Reef Perfumes',
      brandAr: 'ريف للعطور',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Red Berries', 'Pear'],
      heartNotes: ['Rose', 'Orange Blossom'],
      baseNotes: ['White Musk', 'Vanilla'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['summer pink', 'سمر بينك', 'ريف'],
      isGulfHouse: true,
    ),

    // ── 6. لافيرن (Laverne) [4] ─────────────────────────────────────────────
    CatalogFragrance(
      id: 'laverne_blue',
      nameEn: 'Blue Laverne',
      nameAr: 'بلو لافيرن',
      brandEn: 'Laverne',
      brandAr: 'لافيرن',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Bergamot', 'Mandarin', 'Frankincense'],
      heartNotes: ['Leather', 'Rose', 'Cedarwood'],
      baseNotes: ['Patchouli', 'Amber', 'Musk'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['blue laverne', 'laverne', 'بلو لافيرن', 'لافيرن'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'laverne_sense',
      nameEn: 'Sense',
      nameAr: 'سنس',
      brandEn: 'Laverne',
      brandAr: 'لافيرن',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Black Currant', 'Mandarin'],
      heartNotes: ['Jasmine', 'Iris', 'Cashmeran'],
      baseNotes: ['White Musk', 'Vanilla'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['sense', 'laverne', 'سنس', 'سينس', 'لافيرن'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'laverne_miss_laverne',
      nameEn: 'Miss Laverne',
      nameAr: 'مس لافيرن',
      brandEn: 'Laverne',
      brandAr: 'لافيرن',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Orange Blossom', 'Raspberry'],
      heartNotes: ['Rose', 'Jasmine', 'Iris'],
      baseNotes: ['Musk', 'Tonka Bean', 'Patchouli'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['miss laverne', 'مس لافيرن', 'لافيرن'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'laverne_bakhoor',
      nameEn: 'Bakhoor Laverne',
      nameAr: 'بخور لافيرن',
      brandEn: 'Laverne',
      brandAr: 'لافيرن',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Bergamot', 'Incense', 'Pink Pepper'],
      heartNotes: ['Myrrh', 'Rose', 'Saffron'],
      baseNotes: ['Oud', 'Amber', 'Sandalwood'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['bakhoor laverne', 'بخور لافيرن', 'لافيرن'],
      isGulfHouse: true,
    ),

    // ── 7. الماجد للعود (Al Majed for Oud) [4] ──────────────────────────────
    CatalogFragrance(
      id: 'majed_wood_white',
      nameEn: 'Wood White',
      nameAr: 'وود وايت',
      brandEn: 'Al Majed for Oud',
      brandAr: 'الماجد للعود',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Bergamot', 'Mandarin'],
      heartNotes: ['Cardamom', 'Rose'],
      baseNotes: ['Oud', 'Sandalwood', 'White Musk'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['wood white', 'al majed', 'majed oud', 'وود وايت', 'الماجد للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'majed_noir',
      nameEn: 'Noir',
      nameAr: 'نوار',
      brandEn: 'Al Majed for Oud',
      brandAr: 'الماجد للعود',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Bergamot', 'Pink Pepper'],
      heartNotes: ['Leather', 'Amber'],
      baseNotes: ['Patchouli', 'Vanilla', 'Cedarwood'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['noir', 'al majed', 'نوار', 'الماجد للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'majed_prestige_ruby',
      nameEn: 'Prestige Ruby',
      nameAr: 'برستيج روبي',
      brandEn: 'Al Majed for Oud',
      brandAr: 'الماجد للعود',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 75,
      liquidColorHex: 0xFFC84B31,
      topNotes: ['Red Berries', 'Bergamot'],
      heartNotes: ['Rose', 'Jasmine', 'Saffron'],
      baseNotes: ['Amber', 'Musk', 'Vanilla'],
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      keywords: ['prestige ruby', 'ruby', 'برستيج روبي', 'روبي', 'الماجد للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'majed_reema',
      nameEn: 'Reema',
      nameAr: 'ريما',
      brandEn: 'Al Majed for Oud',
      brandAr: 'الماجد للعود',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 75,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Saffron', 'Peach'],
      heartNotes: ['Damask Rose', 'Cardamom'],
      baseNotes: ['Oud', 'Musk', 'Amber'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['reema', 'ريما', 'الماجد للعود'],
      isGulfHouse: true,
    ),

    // ── 8. قصة (Gissah) [4] ─────────────────────────────────────────────────
    CatalogFragrance(
      id: 'gissah_imperial_valley',
      nameEn: 'Imperial Valley',
      nameAr: 'إمبريال فالي',
      brandEn: 'Gissah',
      brandAr: 'قصة',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFD4AF37,
      topNotes: ['Sicilian Bergamot', 'Pink Pepper', 'Davana'],
      heartNotes: ['White Amber', 'African Rosemary', 'Oud'],
      baseNotes: ['Leather', 'Musk', 'Haitian Vetiver'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['imperial valley', 'gissah', 'امبريال فالي', 'قصه', 'قصة'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'gissah_hudson_valley',
      nameEn: 'Hudson Valley',
      nameAr: 'هدسون فالي',
      brandEn: 'Gissah',
      brandAr: 'قصة',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Black Currant', 'Saffron'],
      heartNotes: ['Rose', 'Amber'],
      baseNotes: ['Patchouli', 'Cedarwood', 'Musk'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['hudson valley', 'gissah', 'هدسون فالي', 'قصة'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'gissah_la_luna',
      nameEn: 'La Luna',
      nameAr: 'لا لونا',
      brandEn: 'Gissah',
      brandAr: 'قصة',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 200,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Peach', 'Bergamot', 'Pear'],
      heartNotes: ['Jasmine', 'Rose', 'Tuberose'],
      baseNotes: ['White Musk', 'Vanilla', 'Cedarwood'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['la luna', 'gissah', 'لا لونا', 'قصة'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'gissah_capri',
      nameEn: 'Capri',
      nameAr: 'كابري',
      brandEn: 'Gissah',
      brandAr: 'قصة',
      concentrationCode: 'EDP',
      familyHint: 'fresh_citrus',
      gender: 'unisex',
      defaultSizeMl: 200,
      liquidColorHex: 0xFF39A7B8,
      topNotes: ['Lemon', 'Bergamot', 'Mandarin'],
      heartNotes: ['Neroli', 'Jasmine', 'Sea Notes'],
      baseNotes: ['Ambergris', 'White Musk', 'Cedarwood'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['capri', 'gissah', 'كابري', 'قصة'],
      isGulfHouse: true,
    ),

    // ── 9. دخون الإماراتية والدخيل للعود [4] ─────────────────────────────────
    CatalogFragrance(
      id: 'dukhoon_sheikh',
      nameEn: 'Sheikh Al Shuyukh',
      nameAr: 'شيخ الشيوخ',
      brandEn: 'Dukhoon Al Emaratiah',
      brandAr: 'دخون الإماراتية',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Saffron', 'Cardamom', 'Bergamot'],
      heartNotes: ['Rose', 'Incense', 'Leather'],
      baseNotes: ['Oud', 'Amber', 'Sandalwood'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['sheikh al shuyukh', 'dukhoon', 'شيخ الشيوخ', 'دخون الاماراتية', 'دخون'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'dukhoon_royal',
      nameEn: 'Dukhoon Royal',
      nameAr: 'دخون رويال',
      brandEn: 'Dukhoon Al Emaratiah',
      brandAr: 'دخون الإماراتية',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFD9B24C,
      topNotes: ['Saffron', 'Pink Pepper'],
      heartNotes: ['Taif Rose', 'Amberwood'],
      baseNotes: ['Oud', 'Musk', 'Vanilla'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['dukhoon royal', 'دخون رويال', 'دخون الاماراتية', 'دخون'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'dakheel_sultan_oud',
      nameEn: 'Sultan Al Oud',
      nameAr: 'سلطان العود',
      brandEn: 'Al Dakheel Oud',
      brandAr: 'الدخيل للعود',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Cardamom', 'Saffron'],
      heartNotes: ['Rose', 'Cedarwood'],
      baseNotes: ['Aged Oud', 'Amber', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['sultan al oud', 'dakheel', 'سلطان العود', 'الدخيل للعود'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'dakheel_almas',
      nameEn: 'Almas',
      nameAr: 'ألماس',
      brandEn: 'Al Dakheel Oud',
      brandAr: 'الدخيل للعود',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Bergamot', 'Mandarin'],
      heartNotes: ['White Rose', 'Jasmine'],
      baseNotes: ['White Musk', 'Sandalwood', 'Amber'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['almas', 'dakheel', 'الماس', 'الدخيل للعود'],
      isGulfHouse: true,
    ),

    // ── 10. الرصاصي، أجمل، لطافة (Rasasi, Ajmal, Lattafa) [6] ────────────────
    CatalogFragrance(
      id: 'rasasi_hawas',
      nameEn: 'Hawas for Him',
      nameAr: 'هوس للرجال',
      brandEn: 'Rasasi',
      brandAr: 'الرصاصي',
      concentrationCode: 'EDP',
      familyHint: 'fresh_citrus',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF39A7B8,
      topNotes: ['Apple', 'Bergamot', 'Lemon', 'Cinnamon'],
      heartNotes: ['Watery Notes', 'Plum', 'Orange Blossom', 'Cardamom'],
      baseNotes: ['Ambergris', 'Musk', 'Driftwood', 'Patchouli'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['hawas', 'rasasi', 'هوس', 'الرصاصي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'rasasi_la_yuqawam',
      nameEn: 'La Yuqawam Pour Homme',
      nameAr: 'لا يقاوم',
      brandEn: 'Rasasi',
      brandAr: 'الرصاصي',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 75,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Raspberry', 'Saffron', 'Thyme'],
      heartNotes: ['Olibanum', 'Jasmine', 'Artemisia'],
      baseNotes: ['Leather', 'Suede', 'Woody Notes', 'Amber'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['la yuqawam', 'rasasi', 'لا يقاوم', 'الرصاصي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'rasasi_shuhrah',
      nameEn: 'Shuhrah Pour Homme',
      nameAr: 'شهرة',
      brandEn: 'Rasasi',
      brandAr: 'الرصاصي',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 90,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Tomato Leaf', 'Freesia', 'Rose'],
      heartNotes: ['Rose', 'Sandalwood', 'Jasmine', 'Cedarwood'],
      baseNotes: ['Leather', 'Oud', 'Musk', 'Oakmoss', 'Amber'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['shuhrah', 'rasasi', 'شهرة', 'شهره', 'الرصاصي'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'ajmal_wisal_dhahab',
      nameEn: 'Wisal Dhahab',
      nameAr: 'وصال ذهب',
      brandEn: 'Ajmal',
      brandAr: 'أجمل',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'unisex',
      defaultSizeMl: 50,
      liquidColorHex: 0xFFD9B24C,
      topNotes: ['Pear', 'Apple', 'Peach', 'Grapefruit', 'Mandarin'],
      heartNotes: ['Rose', 'Jasmine', 'Orchid', 'Geranium'],
      baseNotes: ['Sandalwood', 'Musk', 'Patchouli', 'Cedarwood'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['wisal dhahab', 'wisal', 'ajmal', 'وصال ذهب', 'وصال', 'اجمل'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'lattafa_khamrah',
      nameEn: 'Khamrah',
      nameAr: 'خمرة',
      brandEn: 'Lattafa',
      brandAr: 'لطافة',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFC84B31,
      topNotes: ['Cinnamon', 'Nutmeg', 'Bergamot'],
      heartNotes: ['Dates', 'Praline', 'Tuberose', 'Mahonial'],
      baseNotes: ['Vanilla', 'Tonka Bean', 'Amberwood', 'Myrrh', 'Benzoin'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['khamrah', 'lattafa', 'خمرة', 'خمره', 'لطافة', 'لطافه'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'lattafa_yara',
      nameEn: 'Yara',
      nameAr: 'يارا',
      brandEn: 'Lattafa',
      brandAr: 'لطافة',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Orchid', 'Heliotrope', 'Tangerine'],
      heartNotes: ['Gourmand Accord', 'Tropical Fruits'],
      baseNotes: ['Vanilla', 'Musk', 'Sandalwood'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['yara', 'lattafa', 'يارا', 'لطافة', 'لطافه'],
      isGulfHouse: true,
    ),

    // ── 11. أمواج (Amouage) [4] ─────────────────────────────────────────────
    CatalogFragrance(
      id: 'amouage_reflection_man',
      nameEn: 'Reflection Man',
      nameAr: 'ريفليكشن مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Rosemary', 'Red Pepper Berries', 'Bitter Orange Leaves'],
      heartNotes: ['Neroli', 'Orris Root', 'Jasmine', 'Ylang-Ylang'],
      baseNotes: ['Vetiver', 'Patchouli', 'Sandalwood', 'Cedarwood'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['reflection man', 'amouage', 'ريفليكشن', 'ريفلكشن', 'امواج'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'amouage_interlude_man',
      nameEn: 'Interlude Man',
      nameAr: 'إنترلود مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Oregano', 'Pimento Berry', 'Bergamot'],
      heartNotes: ['Incense', 'Opoponax', 'Amber', 'Labdanum'],
      baseNotes: ['Oud', 'Leather', 'Sandalwood', 'Patchouli'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['interlude', 'amouage', 'انترلود', 'امواج'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'amouage_guidance',
      nameEn: 'Guidance',
      nameAr: 'قايدنس',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Pear', 'Frankincense', 'Hazelnut'],
      heartNotes: ['Osmanthus', 'Rose', 'Saffron', 'Jasmine Sambac'],
      baseNotes: ['Sandalwood', 'Vanilla', 'Akigalawood', 'Ambergris'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['guidance', 'amouage', 'قايدنس', 'جايدنس', 'امواج'],
      isGulfHouse: true,
    ),
    CatalogFragrance(
      id: 'amouage_royal_tobacco',
      nameEn: 'Opus XIV Royal Tobacco',
      nameAr: 'رويال توباكو',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Frankincense', 'Anise', 'Cardamom', 'Basil'],
      heartNotes: ['Tobacco', 'Licorice', 'Fenugreek', 'Rose'],
      baseNotes: ['Myrrh', 'Bourbon Vanilla', 'Oud', 'Birch Tar'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['royal tobacco', 'opus xiv', 'amouage', 'رويال توباكو', 'امواج'],
      isGulfHouse: true,
    ),

    // ── 12. زيرجوف (Xerjoff) [4] ────────────────────────────────────────────
    CatalogFragrance(
      id: 'xerjoff_naxos',
      nameEn: 'XJ 1861 Naxos',
      nameAr: 'ناكسوس',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFD4AF37,
      topNotes: ['Bergamot', 'Lemon', 'Lavender'],
      heartNotes: ['Honey', 'Cinnamon', 'Cashmeran', 'Jasmine'],
      baseNotes: ['Tobacco Leaf', 'Tonka Bean', 'Vanilla'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['naxos', '1861', 'xerjoff', 'ناكسوس', 'زيرجوف'],
    ),
    CatalogFragrance(
      id: 'xerjoff_alexandria_ii',
      nameEn: 'Alexandria II',
      nameAr: 'ألكسندريا 2',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Palisander Rosewood', 'Lavender', 'Cinnamon', 'Apple'],
      heartNotes: ['Rose', 'Cedarwood', 'Lily of the Valley'],
      baseNotes: ['Oud', 'Sandalwood', 'Amber', 'Vanilla', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['alexandria', 'alexandria ii', 'xerjoff', 'الكسندريا', 'زيرجوف'],
    ),
    CatalogFragrance(
      id: 'xerjoff_erba_pura',
      nameEn: 'Erba Pura',
      nameAr: 'إيربا بورا',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
      concentrationCode: 'EDP',
      familyHint: 'fresh_citrus',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF39A7B8,
      topNotes: ['Sicilian Orange', 'Calabrian Bergamot', 'Sicilian Lemon'],
      heartNotes: ['Mediterranean Fruits'],
      baseNotes: ['White Musk', 'Madagascar Vanilla', 'Amber'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['erba pura', 'xerjoff', 'ايربا بورا', 'اربا بورا', 'زيرجوف'],
    ),
    CatalogFragrance(
      id: 'xerjoff_torino21',
      nameEn: 'Torino21',
      nameAr: 'تورينو 21',
      brandEn: 'Xerjoff',
      brandAr: 'زيرجوف',
      concentrationCode: 'EDP',
      familyHint: 'fresh_citrus',
      gender: 'unisex',
      defaultSizeMl: 50,
      liquidColorHex: 0xFF39A7B8,
      topNotes: ['Mint', 'Lemon', 'Basil', 'Thyme'],
      heartNotes: ['Black Currant', 'Rosemary', 'Lavender', 'Jasmine'],
      baseNotes: ['Lemon Verbena', 'Musk'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['torino21', 'torino 21', 'xerjoff', 'تورينو', 'تورينو 21', 'زيرجوف'],
    ),

    // ── 13. بارفان دو مارلي (Parfums de Marly) [5] ──────────────────────────
    CatalogFragrance(
      id: 'pdm_layton',
      nameEn: 'Layton',
      nameAr: 'لايتون',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 125,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Apple', 'Lavender', 'Bergamot', 'Mandarin'],
      heartNotes: ['Geranium', 'Violet', 'Jasmine'],
      baseNotes: ['Vanilla', 'Cardamom', 'Sandalwood', 'Pepper', 'Patchouli'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['layton', 'parfums de marly', 'pdm', 'marly', 'لايتون', 'مارلي', 'بارفان دو مارلي'],
    ),
    CatalogFragrance(
      id: 'pdm_althair',
      nameEn: 'Althaïr',
      nameAr: 'ألثير',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 125,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Cinnamon', 'Cardamom', 'Orange Blossom', 'Bergamot'],
      heartNotes: ['Bourbon Vanilla', 'Elemi'],
      baseNotes: ['Praline', 'Musk', 'Ambroxan', 'Guaiac Wood'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['althair', 'althaïr', 'parfums de marly', 'pdm', 'الثير', 'الثاير', 'مارلي'],
    ),
    CatalogFragrance(
      id: 'pdm_haltane',
      nameEn: 'Haltane',
      nameAr: 'هالتان',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'men',
      defaultSizeMl: 125,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Clary Sage', 'Lavender', 'Bergamot'],
      heartNotes: ['Saffron', 'Praline', 'Cedarwood'],
      baseNotes: ['Oud', 'Leather', 'Musk', 'Vetiver'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['haltane', 'parfums de marly', 'pdm', 'هالتان', 'مارلي'],
    ),
    CatalogFragrance(
      id: 'pdm_delina',
      nameEn: 'Delina',
      nameAr: 'ديلينا',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 75,
      liquidColorHex: 0xFFB03A5B,
      topNotes: ['Lychee', 'Rhubarb', 'Bergamot', 'Nutmeg'],
      heartNotes: ['Turkish Rose', 'Peony', 'Musk', 'Vanilla'],
      baseNotes: ['Cashmeran', 'Incense', 'Cedarwood', 'Haitian Vetiver'],
      idealSeasons: ['Spring', 'Summer'],
      keywords: ['delina', 'parfums de marly', 'pdm', 'ديلينا', 'مارلي'],
    ),
    CatalogFragrance(
      id: 'pdm_pegasus',
      nameEn: 'Pegasus',
      nameAr: 'بيجاسوس',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 125,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Heliotrope', 'Cumin', 'Bergamot'],
      heartNotes: ['Bitter Almond', 'Lavender', 'Jasmine'],
      baseNotes: ['Vanilla', 'Sandalwood', 'Amber'],
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      keywords: ['pegasus', 'parfums de marly', 'pdm', 'بيجاسوس', 'مارلي'],
    ),

    // ── 14. أيقونات النيش والعالمية الرائجة في الخليج [10] ──────────────────
    CatalogFragrance(
      id: 'creed_aventus',
      nameEn: 'Aventus',
      nameAr: 'أفينتوس',
      brandEn: 'Creed',
      brandAr: 'كريد',
      concentrationCode: 'EDP',
      familyHint: 'fresh_citrus',
      gender: 'men',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFE6D59A,
      topNotes: ['Pineapple', 'Bergamot', 'Black Currant', 'Apple'],
      heartNotes: ['Birch', 'Patchouli', 'Moroccan Jasmine', 'Rose'],
      baseNotes: ['Musk', 'Oakmoss', 'Ambergris', 'Vanilla'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['aventus', 'creed', 'افينتوس', 'افنتوس', 'كريد'],
    ),
    CatalogFragrance(
      id: 'mfk_br540',
      nameEn: 'Baccarat Rouge 540',
      nameAr: 'باكارا روج 540',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'ميسون فرانسيس كوركدجيان',
      concentrationCode: 'Extrait',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 70,
      liquidColorHex: 0xFFC84B31,
      topNotes: ['Saffron', 'Jasmine'],
      heartNotes: ['Amberwood', 'Ambergris'],
      baseNotes: ['Fir Resin', 'Cedarwood'],
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      keywords: ['baccarat', 'rouge 540', '540', 'mfk', 'kurkdjian', 'باكارا روج', 'بكارات روج'],
    ),
    CatalogFragrance(
      id: 'mfk_oud_satin_mood',
      nameEn: 'Oud Satin Mood',
      nameAr: 'عود ساتان مود',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'ميسون فرانسيس كوركدجيان',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 70,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Bulgarian Rose', 'Violet'],
      heartNotes: ['Turkish Rose', 'Benzoin'],
      baseNotes: ['Oud', 'Vanilla', 'Amber'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['oud satin mood', 'satin mood', 'mfk', 'عود ساتان مود', 'ساتان مود'],
    ),
    CatalogFragrance(
      id: 'nishane_hacivat',
      nameEn: 'Hacivat',
      nameAr: 'هاشيفات',
      brandEn: 'Nishane',
      brandAr: 'نيشاني',
      concentrationCode: 'Extrait',
      familyHint: 'fresh_citrus',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFD4AF37,
      topNotes: ['Pineapple', 'Grapefruit', 'Bergamot'],
      heartNotes: ['Cedarwood', 'Patchouli', 'Jasmine'],
      baseNotes: ['Oakmoss', 'Woody Notes'],
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      keywords: ['hacivat', 'nishane', 'هاشيفات', 'هاجيفات', 'نيشاني'],
    ),
    CatalogFragrance(
      id: 'initio_oud_for_greatness',
      nameEn: 'Oud for Greatness',
      nameAr: 'عود فور جريتنس',
      brandEn: 'Initio Parfums Privés',
      brandAr: 'إنيشيو',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 90,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Saffron', 'Nutmeg', 'Lavender'],
      heartNotes: ['Oud'],
      baseNotes: ['Patchouli', 'Musk'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['oud for greatness', 'initio', 'عود فور جريتنس', 'انيشيو'],
    ),
    CatalogFragrance(
      id: 'lv_ombre_nomade',
      nameEn: 'Ombre Nomade',
      nameAr: 'أومبري نوماد',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFF6B3E17,
      topNotes: ['Raspberry', 'Saffron'],
      heartNotes: ['Rose', 'Incense', 'Geranium'],
      baseNotes: ['Oud', 'Amberwood', 'Benzoin', 'Birch'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['ombre nomade', 'louis vuitton', 'nomade', 'اومبري نوماد', 'لويس فويتون'],
    ),
    CatalogFragrance(
      id: 'tf_oud_wood',
      nameEn: 'Oud Wood',
      nameAr: 'عود وود',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      concentrationCode: 'EDP',
      familyHint: 'woody_oud',
      gender: 'unisex',
      defaultSizeMl: 100,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Cardamom', 'Rosewood', 'Sichuan Pepper'],
      heartNotes: ['Oud', 'Sandalwood', 'Vetiver'],
      baseNotes: ['Tonka Bean', 'Vanilla', 'Amber'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['oud wood', 'tom ford', 'عود وود', 'توم فورد'],
    ),
    CatalogFragrance(
      id: 'dior_sauvage_elixir',
      nameEn: 'Sauvage Elixir',
      nameAr: 'سوفاج إلكسير',
      brandEn: 'Dior',
      brandAr: 'ديور',
      concentrationCode: 'Extrait',
      familyHint: 'amber_spicy',
      gender: 'men',
      defaultSizeMl: 60,
      liquidColorHex: 0xFF3C5388,
      topNotes: ['Nutmeg', 'Cinnamon', 'Cardamom', 'Grapefruit'],
      heartNotes: ['Lavender'],
      baseNotes: ['Licorice', 'Sandalwood', 'Amber', 'Patchouli', 'Haitian Vetiver'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['sauvage elixir', 'sauvage', 'dior', 'سوفاج الكسير', 'سوفاج', 'ديور'],
    ),
    CatalogFragrance(
      id: 'ysl_libre_intense',
      nameEn: 'Libre Intense',
      nameAr: 'ليبر إنتنس',
      brandEn: 'Yves Saint Laurent',
      brandAr: 'إيف سان لوران',
      concentrationCode: 'EDP',
      familyHint: 'floral_musk',
      gender: 'women',
      defaultSizeMl: 90,
      liquidColorHex: 0xFFD9B24C,
      topNotes: ['Tangerine', 'French Lavender', 'Bergamot'],
      heartNotes: ['Orange Blossom', 'Jasmine Sambac', 'Orchid'],
      baseNotes: ['Madagascar Vanilla', 'Tonka Bean', 'Ambergris', 'Vetiver'],
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      keywords: ['libre intense', 'libre', 'ysl', 'yves saint laurent', 'ليبر انتنس', 'ليبر', 'ايف سان لوران'],
    ),
    CatalogFragrance(
      id: 'kilian_angels_share',
      nameEn: 'Angels\' Share',
      nameAr: 'أنجلز شير',
      brandEn: 'Kilian',
      brandAr: 'كيليان',
      concentrationCode: 'EDP',
      familyHint: 'amber_spicy',
      gender: 'unisex',
      defaultSizeMl: 50,
      liquidColorHex: 0xFFB8864B,
      topNotes: ['Cognac Accord', 'Cinnamon'],
      heartNotes: ['Oak', 'Tonka Bean', 'Hazelnut'],
      baseNotes: ['Vanilla', 'Praline', 'Sandalwood'],
      idealSeasons: ['Autumn', 'Winter'],
      keywords: ['angels share', 'angel share', 'kilian', 'انجلز شير', 'كيليان'],
    ),
  ];

  /// Normalizes Arabic & Latin text for resilient offline OCR matching.
  static String normalize(String input) {
    var text = input.toLowerCase();
    text = text.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
    text = text
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ï', 'i')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e');
    text = text.replaceAll(RegExp(r'[^\u0600-\u06FFa-z0-9\s]'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  /// Identifies fragrance origin country from GS1 EAN-13 barcode prefix.
  static BarcodeOriginHint? detectOriginFromBarcode(String rawBarcode) {
    final digits = rawBarcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 3) return null;
    final prefix3 = int.tryParse(digits.substring(0, 3));
    if (prefix3 == null) return null;

    if (prefix3 == 628) {
      return const BarcodeOriginHint(
        countryAr: 'المملكة العربية السعودية (دور خليجية)',
        countryEn: 'Saudi Arabia (Gulf Fragrance House)',
        isGulfOrigin: true,
      );
    }
    if (prefix3 == 629) {
      return const BarcodeOriginHint(
        countryAr: 'الإمارات العربية المتحدة (دور خليجية)',
        countryEn: 'United Arab Emirates (Gulf House)',
        isGulfOrigin: true,
      );
    }
    if (prefix3 == 627) {
      return const BarcodeOriginHint(
        countryAr: 'الكويت (دور خليجية)',
        countryEn: 'Kuwait (Gulf Fragrance House)',
        isGulfOrigin: true,
      );
    }
    if (prefix3 == 608) {
      return const BarcodeOriginHint(
        countryAr: 'البحرين (دور خليجية)',
        countryEn: 'Bahrain (Gulf Fragrance House)',
        isGulfOrigin: true,
      );
    }
    if (prefix3 >= 300 && prefix3 <= 379) {
      return const BarcodeOriginHint(
        countryAr: 'فرنسا (نيش / ديزاينر فرنسي)',
        countryEn: 'France (French Niche / Designer)',
        isGulfOrigin: false,
      );
    }
    if (prefix3 >= 800 && prefix3 <= 839) {
      return const BarcodeOriginHint(
        countryAr: 'إيطاليا (نيش إيطالي)',
        countryEn: 'Italy (Italian Niche House)',
        isGulfOrigin: false,
      );
    }
    if (prefix3 >= 500 && prefix3 <= 509) {
      return const BarcodeOriginHint(
        countryAr: 'المملكة المتحدة',
        countryEn: 'United Kingdom',
        isGulfOrigin: false,
      );
    }
    if (prefix3 >= 840 && prefix3 <= 849) {
      return const BarcodeOriginHint(
        countryAr: 'إسبانيا',
        countryEn: 'Spain',
        isGulfOrigin: false,
      );
    }
    return null;
  }

  /// Looks up an exact barcode match.
  static CatalogMatchResult? matchByBarcode(String rawBarcode) {
    final cleaned = rawBarcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    for (final item in entries) {
      if (item.barcodes.contains(cleaned)) {
        return CatalogMatchResult(
          fragrance: item,
          confidence: 100,
          matchedBy: 'barcode',
        );
      }
    }
    return null;
  }

  /// Scores offline catalog fragrances against raw Arabic/English camera OCR text.
  static List<CatalogMatchResult> matchFromOcrText(
    String rawOcrText, {
    int limit = 5,
  }) {
    final normalizedInput = normalize(rawOcrText);
    if (normalizedInput.length < 2) return const [];

    final inputTokens = normalizedInput
        .split(' ')
        .where((t) => t.length >= 2 && !_noiseTokens.contains(t))
        .toSet();

    final scored = <CatalogMatchResult>[];

    for (final item in entries) {
      int score = 0;
      String matchType = 'ocr_fuzzy';

      final normNameEn = normalize(item.nameEn);
      final normNameAr = normalize(item.nameAr);
      final normBrandEn = normalize(item.brandEn);
      final normBrandAr = normalize(item.brandAr);

      if (normNameEn.length >= 3 && normalizedInput.contains(normNameEn)) {
        score += 75;
        matchType = 'ocr_exact';
      }
      if (normNameAr.length >= 3 && normalizedInput.contains(normNameAr)) {
        score += 75;
        matchType = 'ocr_exact';
      }
      if (normBrandEn.length >= 3 && normalizedInput.contains(normBrandEn)) {
        score += 30;
      }
      if (normBrandAr.length >= 3 && normalizedInput.contains(normBrandAr)) {
        score += 30;
      }

      for (final kw in item.keywords) {
        final normKw = normalize(kw);
        if (normKw.length >= 3 && normalizedInput.contains(normKw)) {
          score += 45;
          break;
        }
      }

      if (inputTokens.isNotEmpty) {
        final candidateTokens = <String>{
          ...normNameEn.split(' '),
          ...normNameAr.split(' '),
          ...normBrandEn.split(' '),
          ...normBrandAr.split(' '),
        }..removeWhere((t) => t.length < 2 || _noiseTokens.contains(t));

        int tokenHits = 0;
        for (final token in inputTokens) {
          if (candidateTokens.contains(token)) {
            tokenHits++;
          } else if (token.length >= 4 &&
              candidateTokens.any(
                (ct) => ct.startsWith(token) || token.startsWith(ct),
              )) {
            tokenHits++;
          }
        }
        score += tokenHits * 18;
      }

      if (score >= 30) {
        scored.add(
          CatalogMatchResult(
            fragrance: item,
            confidence: score.clamp(30, 99),
            matchedBy: matchType,
          ),
        );
      }
    }

    scored.sort((a, b) => b.confidence.compareTo(a.confidence));
    return scored.take(limit).toList(growable: false);
  }

  /// Instant offline catalog search with Gulf & gender filters.
  static List<CatalogFragrance> searchCatalog(
    String query, {
    bool gulfOnly = false,
    String? genderFilter,
  }) {
    Iterable<CatalogFragrance> pool = entries;
    if (gulfOnly) {
      pool = pool.where((e) => e.isGulfHouse);
    }
    if (genderFilter != null && genderFilter.isNotEmpty) {
      pool = pool.where((e) => e.gender == genderFilter);
    }

    final q = normalize(query);
    if (q.isEmpty) return pool.toList(growable: false);

    return pool.where((item) {
      final haystack = normalize(
        '${item.nameEn} ${item.nameAr} ${item.brandEn} ${item.brandAr} ${item.keywords.join(' ')} ${item.topNotes.join(' ')} ${item.baseNotes.join(' ')}',
      );
      return haystack.contains(q);
    }).toList(growable: false);
  }
}
