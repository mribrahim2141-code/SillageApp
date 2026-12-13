/// Bilingual dictionary of luxury perfumery notes (English canonical key -> Arabic).
class NoteTranslations {
  NoteTranslations._();

  static const Map<String, String> _enToAr = {
    'Oud': 'العود',
    'Cambodian Oud': 'العود الكمبودي',
    'Agarwood': 'خشب العود',
    'Rosewood': 'خشب الورد',
    'Cardamom': 'الهيل',
    'Sandalwood': 'خشب الصندل',
    'Vetiver': 'نجيل الهند (الفيتيفر)',
    'Tonka Bean': 'حبوب التونكا',
    'Amber': 'العنبر',
    'Saffron': 'الزعفران',
    'Bitter Almond': 'اللوز المر',
    'Egyptian Jasmine': 'الياسمين المصري',
    'Jasmine': 'الياسمين',
    'Cedarwood': 'خشب الأرز',
    'Woody Musk': 'المسك الخشبي',
    'Ambergris': 'العنبر الرمادي',
    'Bergamot': 'البرغموت',
    'Pineapple': 'الأناناس',
    'Blackcurrant': 'الكشمش الأسود',
    'Apple': 'التفاح الأخضر',
    'Birch': 'خشب البتولا المدخن',
    'Patchouli': 'الباتشولي',
    'Moroccan Jasmine': 'الياسمين المغربي',
    'Rose': 'الورد',
    'Turkish Rose': 'الورد التركي',
    'Taif Rose': 'الورد الطائفي',
    'Musk': 'المسك',
    'White Musk': 'المسك الأبيض',
    'Oakmoss': 'طحلب السنديان',
    'Vanilla': 'الفانيليا',
    'Oregano': 'الأوريغانو',
    'Pimento Pepper': 'فلفل البيمنتو',
    'Incense': 'البخور',
    'Opoponax': 'الأوبوبوناكس',
    'Labdanum': 'اللابدانوم',
    'Leather': 'الجلد الفاخر',
    'Smoke': 'الدخان العطري',
    'Raspberry': 'التوت الأحمر',
    'Thyme': 'الزعتر',
    'Olibanum': 'اللبان العماني',
    'Suede': 'الجلد المخملي',
    'Woody Notes': 'نفحات خشبية',
    'Spices': 'التوابل الشرقية',
    'Cinnamon': 'القرفة',
    'Nutmeg': 'جوزة الطيب',
    'Dates': 'التمر الفاخر',
    'Praline': 'البرالين',
    'Tuberose': 'مسك الروم',
    'Benzoin': 'الجاوي',
    'Myrrh': 'المر',
    'Akigalawood': 'خشب الأكيغالا',
    'Clove': 'القرنفل',
    'Black Currant': 'الكشمش الأسود',
    'Frankincense': 'اللبان الذكر',
    'Grapefruit': 'الجريب فروت',
    'Lavender': 'اللافندر',
    'Licorice': 'عرق السوس',
    'Haitian Vetiver': 'فيتيفر هايتي',
    'Cognac': 'أكورد الكونياك الدافئ',
    'Oak': 'خشب البلوط',
    'Neroli': 'النيرولي',
    'Mandarin': 'اليوسفي',
    'Lemon': 'الليمون الإيطالي',
    'Orange Blossom': 'زهر البرتقال',
    'Pittosporum': 'زهر البيتسبوروم',
    'Sea Salt': 'ملح البحر',
    'Aquatic Notes': 'نفحات بحرية',
    'Cotton Flower': 'زهرة القطن',
    'Powdery Notes': 'نفحات بودرية',
    'White Lily': 'الزنبق الأبيض',
    'Violet': 'البنفسج',
    'Iris': 'السوسن',
    'Papyrus': 'ورق البردي',
    'Guaiac Wood': 'خشب الغاياك',
    'Geranium': 'إبرة الراعي',
    'Pepper': 'الفلفل الأسود',
    'Pink Pepper': 'الفلفل الوردي',
    'Birch Tar': 'قطران البتولا',
    'Amberwood': 'خشب العنبر',
    'Cashmeran': 'الكشميران',
    'Honey': 'العسل الذهبي',
    'Caramel': 'الكراميل',
    'Tobacco': 'التبغ الفاخر',
    'Coffee': 'القهوة المحمصة',
  };

  static const Map<String, String> _seasonEnToAr = {
    'Spring': 'الربيع',
    'Summer': 'الصيف',
    'Autumn': 'الخريف',
    'Winter': 'الشتاء',
  };

  /// Returns a localized display string for any note key.
  static String localize(String note, bool isArabic) {
    final trimmed = note.trim();
    if (!isArabic) return trimmed;
    final exact = _enToAr[trimmed];
    if (exact != null) return exact;
    final lower = trimmed.toLowerCase();
    for (final entry in _enToAr.entries) {
      if (entry.key.toLowerCase() == lower) {
        return entry.value;
      }
    }
    return trimmed;
  }

  /// Returns a localized display string for a season name.
  static String localizeSeason(String season, bool isArabic) {
    final trimmed = season.trim();
    if (!isArabic) return trimmed;
    return _seasonEnToAr[trimmed] ?? trimmed;
  }

  /// Quick-pick suggestions for the Add Perfume modal.
  static const List<String> quickPickTopNotes = [
    'Bergamot',
    'Saffron',
    'Cardamom',
    'Pineapple',
    'Neroli',
    'Cinnamon',
    'Raspberry',
    'Grapefruit',
  ];

  static const List<String> quickPickHeartNotes = [
    'Turkish Rose',
    'Jasmine',
    'Oud',
    'Incense',
    'Lavender',
    'Orange Blossom',
    'Praline',
    'Iris',
  ];

  static const List<String> quickPickBaseNotes = [
    'Oud',
    'Amber',
    'Sandalwood',
    'Vanilla',
    'White Musk',
    'Leather',
    'Tonka Bean',
    'Patchouli',
  ];
}
