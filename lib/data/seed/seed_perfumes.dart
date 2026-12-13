import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';

/// 16 iconic global & Middle Eastern fragrances pre-populated on first launch.
/// Covers French Niche, Designer, and Oriental Oud/Musk/Amber houses across
/// all 8 olfactory families and all 5 concentration tiers.
class SeedPerfumes {
  SeedPerfumes._();

  static const List<Perfume> initialCollection = [
    // 1. Tom Ford — Oud Wood
    Perfume(
      nameEn: 'Oud Wood',
      nameAr: 'عود وود',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.woodyOud,
      topNotes: ['Rosewood', 'Cardamom', 'Pepper'],
      heartNotes: ['Oud', 'Sandalwood', 'Vetiver'],
      baseNotes: ['Tonka Bean', 'Amber', 'Vanilla'],
      bottleSizeMl: 100,
      remainingMl: 78.5,
      liquidColorHex: 0xFFB8864B,
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      isFavorite: true,
    ),

    // 2. Maison Francis Kurkdjian — Baccarat Rouge 540 Extrait
    Perfume(
      nameEn: 'Baccarat Rouge 540 Extrait',
      nameAr: 'باكارا روج 540 إكستريت',
      brandEn: 'Maison Francis Kurkdjian',
      brandAr: 'ميزون فرانسيس كوركدجيان',
      concentration: PerfumeConcentration.extrait,
      family: OlfactoryFamily.amberOriental,
      topNotes: ['Bitter Almond', 'Saffron'],
      heartNotes: ['Egyptian Jasmine', 'Cedarwood'],
      baseNotes: ['Ambergris', 'Woody Musk', 'Amberwood'],
      bottleSizeMl: 70,
      remainingMl: 54.0,
      liquidColorHex: 0xFFC84B31,
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      isFavorite: true,
    ),

    // 3. Creed — Aventus
    Perfume(
      nameEn: 'Aventus',
      nameAr: 'أفينتوس',
      brandEn: 'Creed',
      brandAr: 'كريد',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.citrus,
      topNotes: ['Bergamot', 'Pineapple', 'Blackcurrant', 'Apple'],
      heartNotes: ['Birch', 'Patchouli', 'Moroccan Jasmine', 'Rose'],
      baseNotes: ['Musk', 'Oakmoss', 'Ambergris', 'Vanilla'],
      bottleSizeMl: 100,
      remainingMl: 62.4,
      liquidColorHex: 0xFFE6D59A,
      idealSeasons: ['Spring', 'Summer', 'Autumn'],
      isFavorite: true,
    ),

    // 4. Amouage — Interlude Man
    Perfume(
      nameEn: 'Interlude Man',
      nameAr: 'إنترلود مان',
      brandEn: 'Amouage',
      brandAr: 'أمواج',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.spicy,
      topNotes: ['Oregano', 'Pimento Pepper', 'Bergamot'],
      heartNotes: ['Incense', 'Opoponax', 'Amber', 'Labdanum'],
      baseNotes: ['Oud', 'Leather', 'Sandalwood', 'Smoke'],
      bottleSizeMl: 100,
      remainingMl: 84.0,
      liquidColorHex: 0xFF3E5C9A,
      idealSeasons: ['Autumn', 'Winter'],
      isFavorite: false,
    ),

    // 5. Tom Ford — Tuscan Leather
    Perfume(
      nameEn: 'Tuscan Leather',
      nameAr: 'توسكان ليذر',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.leather,
      topNotes: ['Saffron', 'Raspberry', 'Thyme'],
      heartNotes: ['Olibanum', 'Jasmine'],
      baseNotes: ['Leather', 'Suede', 'Amber', 'Woody Notes'],
      bottleSizeMl: 50,
      remainingMl: 6.2, // 12.4% — triggers Low-Stock Alert for instant testing
      liquidColorHex: 0xFF7B4B2A,
      idealSeasons: ['Autumn', 'Winter'],
      isFavorite: false,
    ),

    // 6. Ajmal — Dehnal Oudh Cambodi
    Perfume(
      nameEn: 'Dehnal Oudh Cambodi',
      nameAr: 'دهن العود الكمبودي المعتّق',
      brandEn: 'Ajmal',
      brandAr: 'أجمل',
      concentration: PerfumeConcentration.oil,
      family: OlfactoryFamily.woodyOud,
      topNotes: ['Spices', 'Saffron'],
      heartNotes: ['Cambodian Oud', 'Rose', 'Incense'],
      baseNotes: ['Cambodian Oud', 'Amber', 'Musk'],
      bottleSizeMl: 12,
      remainingMl: 9.6,
      liquidColorHex: 0xFF6B3E17,
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      isFavorite: true,
    ),

    // 7. Lattafa — Khamrah
    Perfume(
      nameEn: 'Khamrah',
      nameAr: 'خمرة',
      brandEn: 'Lattafa',
      brandAr: 'لطافة',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.gourmand,
      topNotes: ['Cinnamon', 'Nutmeg', 'Bergamot'],
      heartNotes: ['Dates', 'Praline', 'Tuberose'],
      baseNotes: ['Vanilla', 'Tonka Bean', 'Benzoin', 'Myrrh', 'Amberwood'],
      bottleSizeMl: 100,
      remainingMl: 91.0,
      liquidColorHex: 0xFFC57B29,
      idealSeasons: ['Autumn', 'Winter'],
      isFavorite: false,
    ),

    // 8. Frederic Malle — Portrait of a Lady
    Perfume(
      nameEn: 'Portrait of a Lady',
      nameAr: 'بورتريه أوف أ ليدي',
      brandEn: 'Frederic Malle',
      brandAr: 'فريدريك مال',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.floral,
      topNotes: ['Turkish Rose', 'Clove', 'Raspberry', 'Blackcurrant'],
      heartNotes: ['Patchouli', 'Frankincense', 'Sandalwood'],
      baseNotes: ['Amber', 'Benzoin', 'White Musk'],
      bottleSizeMl: 100,
      remainingMl: 48.0,
      liquidColorHex: 0xFFB03A5B,
      idealSeasons: ['Autumn', 'Winter', 'Spring'],
      isFavorite: true,
    ),

    // 9. Dior — Sauvage Elixir
    Perfume(
      nameEn: 'Sauvage Elixir',
      nameAr: 'سوفاج إلكسير',
      brandEn: 'Dior',
      brandAr: 'ديور',
      concentration: PerfumeConcentration.parfum,
      family: OlfactoryFamily.aromatic,
      topNotes: ['Cinnamon', 'Nutmeg', 'Cardamom', 'Grapefruit'],
      heartNotes: ['Lavender'],
      baseNotes: ['Licorice', 'Sandalwood', 'Amber', 'Patchouli', 'Haitian Vetiver'],
      bottleSizeMl: 60,
      remainingMl: 41.5,
      liquidColorHex: 0xFF284B7A,
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      isFavorite: false,
    ),

    // 10. Swiss Arabian — Shaghaf Oud
    Perfume(
      nameEn: 'Shaghaf Oud',
      nameAr: 'شغف عود',
      brandEn: 'Swiss Arabian',
      brandAr: 'سويس أربيان',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.amberOriental,
      topNotes: ['Saffron'],
      heartNotes: ['Oud', 'Rose', 'Praline'],
      baseNotes: ['Oud', 'Vanilla', 'Amber'],
      bottleSizeMl: 75,
      remainingMl: 63.0,
      liquidColorHex: 0xFFD4A238,
      idealSeasons: ['Autumn', 'Winter'],
      isFavorite: false,
    ),

    // 11. Kilian — Angels' Share
    Perfume(
      nameEn: "Angels' Share",
      nameAr: 'أنجلز شير',
      brandEn: 'Kilian',
      brandAr: 'كيليان',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.gourmand,
      topNotes: ['Cognac'],
      heartNotes: ['Cinnamon', 'Tonka Bean', 'Oak'],
      baseNotes: ['Praline', 'Vanilla', 'Sandalwood'],
      bottleSizeMl: 50,
      remainingMl: 34.8,
      liquidColorHex: 0xFFA45A2A,
      idealSeasons: ['Autumn', 'Winter'],
      isFavorite: true,
    ),

    // 12. Tom Ford — Neroli Portofino
    Perfume(
      nameEn: 'Neroli Portofino',
      nameAr: 'نيرولي بورتوفينو',
      brandEn: 'Tom Ford',
      brandAr: 'توم فورد',
      concentration: PerfumeConcentration.edt,
      family: OlfactoryFamily.citrus,
      topNotes: ['Bergamot', 'Mandarin', 'Lemon', 'Sea Salt'],
      heartNotes: ['Neroli', 'Orange Blossom', 'Jasmine', 'Lavender'],
      baseNotes: ['Amber', 'White Musk'],
      bottleSizeMl: 100,
      remainingMl: 71.0,
      liquidColorHex: 0xFF39A7B8,
      idealSeasons: ['Spring', 'Summer'],
      isFavorite: false,
    ),

    // 13. Abdul Samad Al Qurashi — Musk Tahara Royal
    Perfume(
      nameEn: 'Musk Tahara Royal',
      nameAr: 'مسك الطهارة الملكي',
      brandEn: 'Abdul Samad Al Qurashi',
      brandAr: 'عبد الصمد القرشي',
      concentration: PerfumeConcentration.oil,
      family: OlfactoryFamily.floral,
      topNotes: ['Cotton Flower', 'Powdery Notes'],
      heartNotes: ['White Lily', 'Jasmine', 'Taif Rose'],
      baseNotes: ['White Musk', 'Sandalwood', 'Amber'],
      bottleSizeMl: 12,
      remainingMl: 10.4,
      liquidColorHex: 0xFFEAE3D2,
      idealSeasons: ['Spring', 'Summer', 'Autumn', 'Winter'],
      isFavorite: true,
    ),

    // 14. Le Labo — Santal 33
    Perfume(
      nameEn: 'Santal 33',
      nameAr: 'سانتال 33',
      brandEn: 'Le Labo',
      brandAr: 'لو لابو',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.woodyOud,
      topNotes: ['Cardamom', 'Violet'],
      heartNotes: ['Iris', 'Papyrus', 'Cedarwood'],
      baseNotes: ['Sandalwood', 'Leather', 'Amber', 'White Musk'],
      bottleSizeMl: 100,
      remainingMl: 58.2,
      liquidColorHex: 0xFFCDB78D,
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      isFavorite: false,
    ),

    // 15. Parfums de Marly — Layton
    Perfume(
      nameEn: 'Layton',
      nameAr: 'لايتون',
      brandEn: 'Parfums de Marly',
      brandAr: 'بارفان دو مارلي',
      concentration: PerfumeConcentration.edp,
      family: OlfactoryFamily.spicy,
      topNotes: ['Apple', 'Bergamot', 'Lavender', 'Mandarin'],
      heartNotes: ['Geranium', 'Violet', 'Jasmine'],
      baseNotes: ['Vanilla', 'Cardamom', 'Sandalwood', 'Pepper', 'Guaiac Wood'],
      bottleSizeMl: 125,
      remainingMl: 95.0,
      liquidColorHex: 0xFF3C5388,
      idealSeasons: ['Spring', 'Autumn', 'Winter'],
      isFavorite: false,
    ),

    // 16. Louis Vuitton — Ombré Nomade
    Perfume(
      nameEn: 'Ombré Nomade',
      nameAr: 'أومبري نوماد',
      brandEn: 'Louis Vuitton',
      brandAr: 'لويس فويتون',
      concentration: PerfumeConcentration.parfum,
      family: OlfactoryFamily.leather,
      topNotes: ['Raspberry', 'Saffron'],
      heartNotes: ['Turkish Rose', 'Incense', 'Geranium'],
      baseNotes: ['Oud', 'Leather', 'Birch Tar', 'Benzoin', 'Amberwood'],
      bottleSizeMl: 100,
      remainingMl: 66.5,
      liquidColorHex: 0xFF5A2B29,
      idealSeasons: ['Autumn', 'Winter'],
      isFavorite: true,
    ),
  ];
}
