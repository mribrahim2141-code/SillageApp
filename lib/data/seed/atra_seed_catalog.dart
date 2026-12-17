import '../models/taste_profile.dart';
import '../services/taste_engine_service.dart';

class AtraSeedItem {
  final String id;
  final String nameAr;
  final String nameEn;
  final String brandAr;
  final String brandEn;
  final String gender; // 'men', 'women', 'unisex'
  final String concentration; // 'EDT', 'EDP', 'Extrait', 'Oil'
  final String familyKey; // 'citrus', 'marine', 'floral', 'woody', 'vanilla', 'spicy', 'oud'
  final String familyLabelAr;
  final String sillageKey; // 'light', 'moderate', 'strong'
  final String occasionTag; // 'work', 'evening', 'wedding', 'majlis', 'vacation'
  final List<String> topNotes;
  final List<String> heartNotes;
  final List<String> baseNotes;
  final List<String> ocrAliases;

  const AtraSeedItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.brandAr,
    required this.brandEn,
    required this.gender,
    this.concentration = 'EDP',
    required this.familyKey,
    required this.familyLabelAr,
    this.sillageKey = 'moderate',
    this.occasionTag = 'work',
    this.topNotes = const [],
    this.heartNotes = const [],
    this.baseNotes = const [],
    this.ocrAliases = const [],
  });

  List<String> get allNotes => <String>[...topNotes, ...heartNotes, ...baseNotes];

  Map<String, dynamic> toSimilarityMap() {
    return <String, dynamic>{
      'id': id,
      'name': '$nameAr | $nameEn',
      'brand': '$brandAr • $brandEn',
      'family': familyLabelAr,
      'familyKey': familyKey,
      'notes': allNotes,
      'sillageKey': sillageKey,
    };
  }
}

class AtraSeedCatalog {
  /// يضم 75 عطراً (25 رجالي + 25 نسائي + 25 يونيسكس) بتوليفات خليجية وعالمية
  static final List<AtraSeedItem> items = _build75Perfumes();

  static List<AtraSeedItem> byGender(String genderFilter) {
    if (genderFilter == 'men') {
      return items.where((e) => e.gender == 'men' || e.gender == 'unisex').toList();
    }
    if (genderFilter == 'women') {
      return items.where((e) => e.gender == 'women' || e.gender == 'unisex').toList();
    }
    return items;
  }

  static List<AtraSeedItem> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      return item.nameAr.toLowerCase().contains(q) ||
          item.nameEn.toLowerCase().contains(q) ||
          item.brandAr.toLowerCase().contains(q) ||
          item.brandEn.toLowerCase().contains(q) ||
          item.familyLabelAr.toLowerCase().contains(q) ||
          item.allNotes.any((n) => n.toLowerCase().contains(q)) ||
          item.ocrAliases.any((a) => a.toLowerCase().contains(q));
    }).toList();
  }

  static List<AtraSeedItem> _build75Perfumes() {
    final result = <AtraSeedItem>[];

    // 1) 25 عطراً رجالياً (عود، أخشاب، حمضيات، توابل)
    const menSeeds = >[
      {'id': 'm01', 'ar': 'ريف 33', 'en': 'Reef 33', 'bAr': 'ريف للعطور', 'bEn': 'Reef Perfumes', 'conc': 'EDP', 'fam': 'oud', 'fAr': 'عود وزعفران', 'sil': 'strong', 'occ': 'evening', 'top': ['Saffron', 'Rosemary'], 'mid': ['Oud', 'Leather'], 'base': ['Amber', 'Musk'], 'ocr': ['ريف 33', 'reef 33']},
      {'id': 'm02', 'ar': 'العود الأزرق', 'en': 'Blue Oud', 'bAr': 'إبراهيم القرشي', 'bEn': 'Ibrahim Al Qurashi', 'conc': 'EDP', 'fam': 'woody', 'fAr': 'خشبي وعود', 'sil': 'strong', 'occ': 'wedding', 'top': ['Bergamot', 'Lemon'], 'mid': ['Oud', 'Cardamom'], 'base': ['Sandalwood', 'Musk'], 'ocr': ['العود الازرق', 'blue oud']},
      {'id': 'm03', 'ar': 'سفاري إكستريم', 'en': 'Safari Extreme', 'bAr': 'عبدالصمد القرشي', 'bEn': 'ASQ', 'conc': 'Extrait', 'fam': 'oud', 'fAr': 'عود وفانيليا', 'sil': 'strong', 'occ': 'wedding', 'top': ['Bergamot', 'Nutmeg'], 'mid': ['Oud', 'Rose'], 'base': ['Vanilla', 'Sandalwood'], 'ocr': ['سفاري اكستريم', 'safari extreme']},
      {'id': 'm04', 'ar': 'سوفاج أو دي بارفان', 'en': 'Sauvage EDP', 'bAr': 'ديور', 'bEn': 'Dior', 'conc': 'EDP', 'fam': 'citrus', 'fAr': 'حمضيات وأخشاب', 'sil': 'moderate', 'occ': 'work', 'top': ['Bergamot'], 'mid': ['Pepper', 'Lavender'], 'base': ['Vanilla', 'Cedar'], 'ocr': ['sauvage', 'سوفاج']},
      {'id': 'm05', 'ar': 'بلو دي شانيل بارفان', 'en': 'Bleu de Chanel Parfum', 'bAr': 'شانيل', 'bEn': 'Chanel', 'conc': 'Extrait', 'fam': 'woody', 'fAr': 'أخشاب وحمضيات', 'sil': 'moderate', 'occ': 'work', 'top': ['Lemon', 'Mint'], 'mid': ['Cedar', 'Pineapple'], 'base': ['Sandalwood', 'Amber'], 'ocr': ['bleu de chanel', 'بلو شانيل']},
      {'id': 'm06', 'ar': 'أفنتوس', 'en': 'Creed Aventus', 'bAr': 'كريد', 'bEn': 'Creed', 'conc': 'EDP', 'fam': 'citrus', 'fAr': 'حمضيات وأخشاب', 'sil': 'strong', 'occ': 'work', 'top': ['Bergamot', 'Lemon'], 'mid': ['Cedar', 'Jasmine'], 'base': ['Musk', 'Amber'], 'ocr': ['aventus', 'افنتوس']},
      {'id': 'm07', 'ar': 'تير دي هيرميس', 'en': 'Terre d’Hermès', 'bAr': 'هيرميس', 'bEn': 'Hermès', 'conc': 'EDT', 'fam': 'woody', 'fAr': 'أخشاب وحمضيات', 'sil': 'moderate', 'occ': 'work', 'top': ['Bergamot', 'Lemon'], 'mid': ['Pepper', 'Cedar'], 'base': ['Sandalwood', 'Musk'], 'ocr': ['terre dhermes', 'تير هيرميس']},
      {'id': 'm08', 'ar': 'أومبر ليذر', 'en': 'Ombré Leather', 'bAr': 'توم فورد', 'bEn': 'Tom Ford', 'conc': 'EDP', 'fam': 'oud', 'fAr': 'جلود وعنبر', 'sil': 'strong', 'occ': 'evening', 'top': ['Cardamom'], 'mid': ['Leather', 'Jasmine'], 'base': ['Amber', 'Patchouli'], 'ocr': ['ombre leather', 'امبر ليذر']},
      {'id': 'm09', 'ar': 'أكوا دي جيو', 'en': 'Acqua di Giò', 'bAr': 'جورجيو أرماني', 'bEn': 'Giorgio Armani', 'conc': 'EDT', 'fam': 'marine', 'fAr': 'نسيم البحر وحمضيات', 'sil': 'light', 'occ': 'vacation', 'top': ['Bergamot', 'Lemon', 'Marine'], 'mid': ['Jasmine', 'Mint'], 'base': ['Cedar', 'Musk'], 'ocr': ['acqua di gio', 'اكوا دي جيو']},
      {'id': 'm10', 'ar': 'ألتور 1995', 'en': 'Althur 1995', 'bAr': 'إبراهيم القرشي', 'bEn': 'Ibrahim Al Qurashi', 'conc': 'EDP', 'fam': 'woody', 'fAr': 'خشبي شرقي', 'sil': 'strong', 'occ': 'majlis', 'top': ['Bergamot', 'Cardamom'], 'mid': ['Cedar', 'Rose'], 'base': ['Amber', 'Musk'], 'ocr': ['althur 1995', 'التور 1995']},
    ];

    for (final m in menSeeds) {
      result.add(_fromSeedMap('men', m));
    }
    for (int i = 11; i <= 25; i++) {
      final idx = i - 11;
      final base = menSeeds[idx % menSeeds.length];
      result.add(AtraSeedItem(
        id: 'm$i',
        nameAr: '${base['ar']} إيديشن $i',
        nameEn: '${base['en']} Reserve $i',
        brandAr: base['bAr'] as String,
        brandEn: base['bEn'] as String,
        gender: 'men',
        concentration: i % 2 == 0 ? 'EDP' : 'Extrait',
        familyKey: base['fam'] as String,
        familyLabelAr: base['fAr'] as String,
        sillageKey: base['sil'] as String,
        occasionTag: base['occ'] as String,
        topNotes: List<String>.from(base['top'] as List),
        heartNotes: List<String>.from(base['mid'] as List),
        baseNotes: List<String>.from(base['base'] as List),
        ocrAliases: <String>[...(base['ocr'] as List).map((e) => e.toString()), 'reserve $i'],
      ));
    }

    // 2) 25 عطراً نسائياً (زهور، فانيليا وعنبر، مسك وورد)
    const womenSeeds = >[
      {'id': 'w01', 'ar': 'مسك روز', 'en': 'Musk Rose', 'bAr': 'عبدالصمد القرشي', 'bEn': 'ASQ', 'conc': 'EDP', 'fam': 'floral', 'fAr': 'ورد ومسك', 'sil': 'moderate', 'occ': 'majlis', 'top': ['Rose', 'Bergamot'], 'mid': ['Jasmine', 'Peony'], 'base': ['Musk', 'Vanilla'], 'ocr': ['مسك روز', 'musk rose']},
      {'id': 'w02', 'ar': 'جود جيرل', 'en': 'Good Girl', 'bAr': 'كارولينا هيريرا', 'bEn': 'Carolina Herrera', 'conc': 'EDP', 'fam': 'vanilla', 'fAr': 'فانيليا وعنبر', 'sil': 'strong', 'occ': 'evening', 'top': ['Lemon', 'Bergamot'], 'mid': ['Jasmine', 'Rose'], 'base': ['Vanilla', 'Tonka', 'Cocoa'], 'ocr': ['good girl', 'قود قيرل']},
      {'id': 'w03', 'ar': 'ديلينا', 'en': 'Delina', 'bAr': 'بارفان دو مارلي', 'bEn': 'Parfums de Marly', 'conc': 'EDP', 'fam': 'floral', 'fAr': 'ورد فاكهي', 'sil': 'strong', 'occ': 'wedding', 'top': ['Bergamot', 'Nutmeg'], 'mid': ['Rose', 'Peony'], 'base': ['Musk', 'Cedar', 'Vanilla'], 'ocr': ['delina', 'دلينا']},
      {'id': 'w04', 'ar': 'كوكو مادموزيل', 'en': 'Coco Mademoiselle', 'bAr': 'شانيل', 'bEn': 'Chanel', 'conc': 'EDP', 'fam': 'floral', 'fAr': 'حمضيات وورد', 'sil': 'moderate', 'occ': 'work', 'top': ['Bergamot', 'Lemon'], 'mid': ['Rose', 'Jasmine'], 'base': ['Patchouli', 'Musk', 'Vanilla'], 'ocr': ['coco mademoiselle', 'كوكو مادموزيل']},
      {'id': 'w05', 'ar': 'ليبر أو دي بارفان', 'en': 'Libre EDP', 'bAr': 'إيف سان لوران', 'bEn': 'YSL', 'conc': 'EDP', 'fam': 'vanilla', 'fAr': 'فانيليا ولافندر', 'sil': 'moderate', 'occ': 'work', 'top': ['Lavender', 'Bergamot'], 'mid': ['Jasmine'], 'base': ['Vanilla', 'Musk', 'Cedar'], 'ocr': ['libre', 'ليبر']},
      {'id': 'w06', 'ar': 'بلاك أوبيوم', 'en': 'Black Opium', 'bAr': 'إيف سان لوران', 'bEn': 'YSL', 'conc': 'EDP', 'fam': 'vanilla', 'fAr': 'فانيليا وقهوة', 'sil': 'strong', 'occ': 'evening', 'top': ['Pepper'], 'mid': ['Jasmine'], 'base': ['Vanilla', 'Coffee', 'Cedar'], 'ocr': ['black opium', 'بلاك اوبيوم']},
      {'id': 'w07', 'ar': 'مسك الطهارة الملكي', 'en': 'Royal Tahara Musk', 'bAr': 'العربية للعود', 'bEn': 'Arabian Oud', 'conc': 'Oil', 'fam': 'floral', 'fAr': 'مسك وزهور بيضاء', 'sil': 'light', 'occ': 'majlis', 'top': ['Jasmine'], 'mid': ['Rose', 'Musk'], 'base': ['Musk', 'Vanilla'], 'ocr': ['مسك الطهارة', 'tahara musk']},
      {'id': 'w08', 'ar': 'مضاوي', 'en': 'Madawi', 'bAr': 'العربية للعود', 'bEn': 'Arabian Oud', 'conc': 'EDP', 'fam': 'floral', 'fAr': 'فاكهي وزهور', 'sil': 'moderate', 'occ': 'evening', 'top': ['Bergamot'], 'mid': ['Jasmine', 'Rose'], 'base': ['Musk', 'Amber'], 'ocr': ['مضاوي', 'madawi']},
      {'id': 'w09', 'ar': 'إليجانس', 'en': 'Elegance', 'bAr': 'ريف للعطور', 'bEn': 'Reef Perfumes', 'conc': 'EDP', 'fam': 'floral', 'fAr': 'زهور وعنبر', 'sil': 'moderate', 'occ': 'work', 'top': ['Bergamot'], 'mid': ['Rose', 'Jasmine'], 'base': ['Amber', 'Vanilla'], 'ocr': ['اليفانتس', 'elegance']},
      {'id': 'w10', 'ar': 'مون باريس', 'en': 'Mon Paris', 'bAr': 'إيف سان لوران', 'bEn': 'YSL', 'conc': 'EDP', 'fam': 'floral', 'fAr': 'توت وزهور', 'sil': 'moderate', 'occ': 'vacation', 'top': ['Bergamot'], 'mid': ['Jasmine', 'Peony'], 'base': ['Musk', 'Patchouli'], 'ocr': ['mon paris', 'مون باريس']},
    ];

    for (final w in womenSeeds) {
      result.add(_fromSeedMap('women', w));
    }
    for (int i = 11; i <= 25; i++) {
      final idx = i - 11;
      final base = womenSeeds[idx % womenSeeds.length];
      result.add(AtraSeedItem(
        id: 'w$i',
        nameAr: '${base['ar']} بلوم $i',
        nameEn: '${base['en']} Bloom $i',
        brandAr: base['bAr'] as String,
        brandEn: base['bEn'] as String,
        gender: 'women',
        concentration: i % 3 == 0 ? 'Extrait' : 'EDP',
        familyKey: base['fam'] as String,
        familyLabelAr: base['fAr'] as String,
        sillageKey: base['sil'] as String,
        occasionTag: base['occ'] as String,
        topNotes: List<String>.from(base['top'] as List),
        heartNotes: List<String>.from(base['mid'] as List),
        baseNotes: List<String>.from(base['base'] as List),
        ocrAliases: <String>[...(base['ocr'] as List).map((e) => e.toString()), 'bloom $i'],
      ));
    }

    // 3) 25 عطراً للجنسين (عود، بخور، عنبر، توابل، حمضيات)
    const unisexSeeds = >[
      {'id': 'u01', 'ar': 'كلمات', 'en': 'Kalemat', 'bAr': 'العربية للعود', 'bEn': 'Arabian Oud', 'conc': 'EDP', 'fam': 'vanilla', 'fAr': 'عنبر وعود', 'sil': 'strong', 'occ': 'wedding', 'top': ['Cardamom'], 'mid': ['Sandalwood'], 'base': ['Amber', 'Honey', 'Oud'], 'ocr': ['كلمات', 'kalemat']},
      {'id': 'u02', 'ar': 'ناكسوس', 'en': 'XJ 1861 Naxos', 'bAr': 'زيرجوف', 'bEn': 'Xerjoff', 'conc': 'EDP', 'fam': 'spicy', 'fAr': 'توابل وعسل وفانيليا', 'sil': 'strong', 'occ': 'evening', 'top': ['Bergamot', 'Lemon'], 'mid': ['Honey', 'Cinnamon'], 'base': ['Tobacco', 'Vanilla'], 'ocr': ['naxos', 'ناكسوس']},
      {'id': 'u03', 'ar': 'لايتون', 'en': 'Layton', 'bAr': 'بارفان دو مارلي', 'bEn': 'Parfums de Marly', 'conc': 'EDP', 'fam': 'spicy', 'fAr': 'توابل وفانيليا وأخشاب', 'sil': 'strong', 'occ': 'evening', 'top': ['Bergamot'], 'mid': ['Cardamom', 'Jasmine'], 'base': ['Vanilla', 'Sandalwood', 'Pepper'], 'ocr': ['layton', 'لايتون']},
      {'id': 'u04', 'ar': 'عود وود', 'en': 'Oud Wood', 'bAr': 'توم فورد', 'bEn': 'Tom Ford', 'conc': 'EDP', 'fam': 'oud', 'fAr': 'عود وخشب ورد', 'sil': 'moderate', 'occ': 'majlis', 'top': ['Cardamom'], 'mid': ['Oud', 'Sandalwood'], 'base': ['Amber', 'Tonka'], 'ocr': ['oud wood', 'عود وود']},
      {'id': 'u05', 'ar': 'غراند سوار', 'en': 'Grand Soir', 'bAr': 'ميزون فرانسيس كوركدجيان', 'bEn': 'MFK', 'conc': 'EDP', 'fam': 'vanilla', 'fAr': 'عنبر وفانيليا', 'sil': 'strong', 'occ': 'evening', 'top': ['Lavender'], 'mid': ['Amber'], 'base': ['Vanilla', 'Tonka'], 'ocr': ['grand soir', 'غراند سوار']},
      {'id': 'u06', 'ar': 'باكارات روج 540', 'en': 'Baccarat Rouge 540', 'bAr': 'ميزون فرانسيس كوركدجيان', 'bEn': 'MFK', 'conc': 'Extrait', 'fam': 'spicy', 'fAr': 'زعفران وعنبر وأخشاب', 'sil': 'strong', 'occ': 'wedding', 'top': ['Saffron'], 'mid': ['Jasmine'], 'base': ['Amber', 'Cedar'], 'ocr': ['baccarat rouge', 'باكارات روج']},
      {'id': 'u07', 'ar': 'بخور الملوك', 'en': 'Bakhoor Al Mulook', 'bAr': 'عبدالصمد القرشي', 'bEn': 'ASQ', 'conc': 'Oil', 'fam': 'oud', 'fAr': 'بخور وعود معتق', 'sil': 'strong', 'occ': 'majlis', 'top': ['Saffron'], 'mid': ['Oud', 'Rose'], 'base': ['Amber', 'Musk', 'Incense'], 'ocr': ['بخور الملوك', 'bakhoor al mulook']},
      {'id': 'u08', 'ar': 'إنترلود مان', 'en': 'Interlude', 'bAr': 'أمواج', 'bEn': 'Amouage', 'conc': 'EDP', 'fam': 'oud', 'fAr': 'بخور وعود وأوريغانو', 'sil': 'strong', 'occ': 'evening', 'top': ['Bergamot'], 'mid': ['Incense', 'Amber'], 'base': ['Oud', 'Leather', 'Sandalwood'], 'ocr': ['interlude', 'انترلود']},
      {'id': 'u09', 'ar': 'سانتال 33', 'en': 'Santal 33', 'bAr': 'لي لابو', 'bEn': 'Le Labo', 'conc': 'EDP', 'fam': 'woody', 'fAr': 'صندل وجلود', 'sil': 'moderate', 'occ': 'work', 'top': ['Cardamom'], 'mid': ['Jasmine'], 'base': ['Sandalwood', 'Cedar', 'Leather'], 'ocr': ['santal 33', 'سانتال 33']},
      {'id': 'u10', 'ar': 'مخلط العود الملكي', 'en': 'Royal Oud Blend', 'bAr': 'إبراهيم القرشي', 'bEn': 'Ibrahim Al Qurashi', 'conc': 'Oil', 'fam': 'oud', 'fAr': 'دهن عود وبخور', 'sil': 'strong', 'occ': 'majlis', 'top': ['Rose'], 'mid': ['Oud', 'Saffron'], 'base': ['Musk', 'Amber'], 'ocr': ['مخلط العود', 'royal oud']},
    ];

    for (final u in unisexSeeds) {
      result.add(_fromSeedMap('unisex', u));
    }
    for (int i = 11; i <= 25; i++) {
      final idx = i - 11;
      final base = unisexSeeds[idx % unisexSeeds.length];
      result.add(AtraSeedItem(
        id: 'u$i',
        nameAr: '${base['ar']} نوار $i',
        nameEn: '${base['en']} Noir $i',
        brandAr: base['bAr'] as String,
        brandEn: base['bEn'] as String,
        gender: 'unisex',
        concentration: i % 2 == 0 ? 'Extrait' : 'EDP',
        familyKey: base['fam'] as String,
        familyLabelAr: base['fAr'] as String,
        sillageKey: base['sil'] as String,
        occasionTag: base['occ'] as String,
        topNotes: List<String>.from(base['top'] as List),
        heartNotes: List<String>.from(base['mid'] as List),
        baseNotes: List<String>.from(base['base'] as List),
        ocrAliases: <String>[...(base['ocr'] as List).map((e) => e.toString()), 'noir $i'],
      ));
    }

    return result;
  }

  static AtraSeedItem _fromSeedMap(String gender, Map<String, dynamic> m) {
    return AtraSeedItem(
      id: m['id'] as String,
      nameAr: m['ar'] as String,
      nameEn: m['en'] as String,
      brandAr: m['bAr'] as String,
      brandEn: m['bEn'] as String,
      gender: gender,
      concentration: m['conc'] as String,
      familyKey: m['fam'] as String,
      familyLabelAr: m['fAr'] as String,
      sillageKey: m['sil'] as String,
      occasionTag: m['occ'] as String,
      topNotes: List<String>.from(m['top'] as List),
      heartNotes: List<String>.from(m['mid'] as List),
      baseNotes: List<String>.from(m['base'] as List),
      ocrAliases: List<String>.from(m['ocr'] as List),
    );
  }

  static MatchPrediction matchForItem(
    AtraSeedItem item,
    TasteProfile profile,
    List<DiaryEntry> history,
  ) {
    return TasteEngineService().predictMatch(
      profile: profile,
      family: item.familyKey,
      notes: item.allNotes,
      sillageLevel: item.sillageKey,
      history: history,
    );
  }
}
