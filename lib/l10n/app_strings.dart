/// Centralized bilingual UI string catalog for ATRA | عَطْرَا (Arabic RTL default + English LTR).
class AppStrings {
  const AppStrings({required this.isArabic});

  final bool isArabic;

  String t(String ar, String en) => isArabic ? ar : en;

  // Brand
  String get appTitle => t('عَطْرَا', 'ATRA');
  String get appSubtitle =>
      t('خزانة العطور الفاخرة ومختبر التطيّب', 'Haute Parfumerie Wardrobe & Layer Lab');

  // Navigation Tabs
  String get navWardrobe => t('الخزانة', 'Wardrobe');
  String get navLayerLab => t('المختبر', 'Layer Lab');
  String get navDailyScent => t('اليوم', 'Daily Scent');
  String get navSettings => t('الإعدادات', 'Settings');

  // Wardrobe Screen
  String get wardrobeTitle => t('خزانتي العطرية', 'My Wardrobe');
  String get totalBottles => t('الزجاجات', 'Bottles');
  String get totalRemainingMl => t('المتبقي الكلي', 'Remaining');
  String get lowStockCount => t('مخزون منخفض', 'Low Stock');
  String get searchHint => t('ابحث بالاسم، الدار، أو النوتة...', 'Search perfume, house, or note...');
  String get filterAll => t('الكل', 'All');
  String get filterFavorites => t('المفضلة', 'Favorites');
  String get addPerfume => t('إضافة عطر', 'Add Perfume');
  String get noPerfumesMatch =>
      t('لا توجد عطور مطابقة للبحث الحالي.', 'No fragrances match your current filter.');
  String get lowStockLabel => t('مخزون منخفض', 'Low Stock');
  String get mlUnit => t('مل', 'ml');

  // Add Perfume Sheet
  String get addPerfumeTitle => t('إضافة عطر إلى الخزانة', 'Add to Wardrobe');
  String get perfumeNameEn => t('اسم العطر (بالإنجليزية)', 'Fragrance Name (English)');
  String get perfumeNameAr => t('اسم العطر (بالعربية)', 'Fragrance Name (Arabic)');
  String get brandNameEn => t('الدار / العلامة (بالإنجليزية)', 'House / Brand (English)');
  String get brandNameAr => t('الدار / العلامة (بالعربية)', 'House / Brand (Arabic)');
  String get concentrationLabel => t('التركيز', 'Concentration');
  String get familyLabel => t('العائلة العطرية', 'Olfactory Family');
  String get bottleSizeLabel => t('حجم الزجاجة (مل)', 'Bottle Size (ml)');
  String get remainingLabel => t('الكمية المتبقية (مل)', 'Remaining (ml)');
  String get liquidColorLabel => t('لون السائل العطري', 'Liquid Tint');
  String get topNotesLabel => t('الافتتاحية (Top Notes)', 'Top Notes');
  String get heartNotesLabel => t('قلب العطر (Heart Notes)', 'Heart Notes');
  String get baseNotesLabel => t('القاعدة (Base Notes)', 'Base Notes');
  String get notesInputHint =>
      t('افصل النوتات بفاصلة مثل: Bergamot, Oud', 'Comma-separated notes, e.g. Bergamot, Oud');
  String get savePerfume => t('حفظ في الخزانة', 'Save to Wardrobe');
  String get requiredFieldError => t('هذا الحقل مطلوب', 'This field is required');
  String get invalidNumberError => t('أدخل رقماً صحيحاً', 'Enter a valid number');
  String get perfumeAddedMessage => t('تمت إضافة العطر إلى خزانتك بنجاح.', 'Fragrance added to your wardrobe.');

  // Perfume Detail & Pyramid
  String get olfactoryPyramid => t('الهرم العطري التفاعلي', 'Interactive Olfactory Pyramid');
  String get pyramidHint =>
      t('اضغط على أي نوتة لمعرفة دورها العطري', 'Tap any note chip to inspect its olfactory tier');
  String get topTierTitle => t('القمة — الافتتاحية', 'TOP — Opening Impression');
  String get heartTierTitle => t('القلب — جوهر العطر', 'HEART — Core Accord');
  String get baseTierTitle => t('القاعدة — الثبات والفوحان', 'BASE — Drydown & Sillage');
  String get topTierDesc => t(
    'تظهر خلال أول 15 دقيقة لتمنح الانطباع الفوري والانتعاش الأول.',
    'Volatile opening notes experienced in the first 15 minutes.',
  );
  String get heartTierDesc => t(
    'تشكّل شخصية العطر الأساسية وتستمر من ساعة إلى 4 ساعات.',
    'The signature personality that blooms from 15 minutes to 4 hours.',
  );
  String get baseTierDesc => t(
    'الجزيئات الأثقل التي تمنح الثبات الطويل وتصنع أثر الفوحان.',
    'Deep anchor molecules that define longevity and sillage trail.',
  );
  String get idealSeasons => t('المواسم المثالية', 'Ideal Seasons');
  String get bottleTracker => t('متتبع الزجاجة الذكي', 'Smart Bottle Tracker');
  String get logWearButton => t('سجّل استخداماً', 'Log Wear');
  String get lowStockAlertBanner => t(
    'تنبيه: مستوى السائل أقل من 15%! يُنصح بإعادة التزويد قريباً.',
    'Low-stock alert: Remaining liquid is below 15%. Consider restocking soon.',
  );
  String get spraysCount => t('عدد الرشات', 'Sprays');
  String get dabsCount => t('عدد المسحات', 'Dabs');
  String get estimatedDeduction => t('الخصم المقدر', 'Estimated deduction');
  String get confirmLogWear => t('تأكيد تسجيل الاستخدام', 'Confirm Wear Log');
  String get wearLoggedSuccess => t('تم تسجيل الاستخدام وتحديث مستوى الزجاجة.', 'Wear logged and bottle volume updated.');
  String get recentWearHistory => t('سجل الاستخدام الأخير', 'Recent Wear History');
  String get noWearHistory => t('لم يُسجل استخدام لهذا العطر بعد.', 'No wear history logged yet.');
  String get deletePerfume => t('حذف العطر', 'Delete Fragrance');
  String get deleteConfirmTitle => t('تأكيد الحذف', 'Confirm Deletion');
  String get deleteConfirmBody => t(
    'هل أنت متأكد من إزالة هذا العطر من خزانتك؟',
    'Are you sure you want to remove this fragrance from your wardrobe?',
  );
  String get cancel => t('إلغاء', 'Cancel');
  String get delete => t('حذف', 'Delete');
  String get favoriteAdd => t('إضافة إلى المفضلة', 'Add to favorites');
  String get favoriteRemove => t('إزالة من المفضلة', 'Remove from favorites');

  // Layer Lab Screen
  String get layerLabTitle => t('مختبر الدمج العطري', 'Olfactory Layer Lab');
  String get selectBase => t('اختر الأساس', 'Select Base');
  String get selectTop => t('اختر الطبقة الثانية', 'Select Top');
  String get smartAutoMatch => t('اقتراح ذكي', 'Smart Auto-Match');
  String get compatibilityScore => t('درجة التوافق', 'Compatibility');
  String get tierMasterpiece => t('توليفة استثنائية', 'Masterpiece');
  String get tierHarmonious => t('متناغم فاخر', 'Harmonious');
  String get tierBalanced => t('متوازن قابل للتجربة', 'Balanced');
  String get tierCaution => t('تعارض محتمل', 'Challenging');
  String get anchorFirst => t('الأساس أولاً', 'Anchor First');
  String get liftSecond => t('الطبقة الثانية', 'Lift Second');
  String get bridgeNotesTitle => t('نوتات الجسر الذهبية', 'Golden Bridge Notes');
  String get noBridgeNotes =>
      t('دمج تبايني بدون نوتات جسر مشتركة مباشرة', 'Contrast pairing with no direct bridge notes');
  String get protocolTitle => t('بروتوكول التطبيق المقترح', 'Application Protocol');
  String get mergedPyramidTitle => t('الهرم العطري المدمج', 'Merged Olfactory Pyramid');
  String get saveRecipeButton => t('حفظ التوليفة', 'Save Recipe');
  String get savedRecipesTitle => t('التوليفات المحفوظة', 'Saved Recipes');
  String get noSavedRecipes =>
      t('لا توجد توليفات محفوظة بعد. جرّب الاقتراح الذكي واحفظ توليفتك المفضلة!',
        'No saved recipes yet. Try Smart Auto-Match and save your signature duo!');
  String get personalRating => t('تقييمك الشخصي', 'Personal Rating');
  String get longevityLabel => t('الثبات المقدر (ساعات)', 'Estimated Longevity (Hours)');
  String get hoursShort => t('ساعة', 'h');
  String get recipeSavedMessage => t('تم حفظ التوليفة في مختبرك بنجاح.', 'Layering recipe saved to your lab.');
  String get choosePerfumeSheetTitle => t('اختر عطراً من خزانتك', 'Choose From Wardrobe');
  String get swapPair => t('تبديل العطرين', 'Swap fragrances');
  String get pickTwoPrompt => t(
    'اختر عطرين أو اضغط "اقتراح ذكي" لحساب التوافق الفوري.',
    'Select two fragrances or tap Smart Auto-Match to compute compatibility.',
  );

  // Daily Scent Advisor
  String get dailyScentTitle => t('توصية اليوم والمناخ', 'Daily Scent Advisor');
  String get climateInputTitle => t('الطقس والمناسبة', 'Climate & Occasion');
  String get climatePresets => t('أجواء جاهزة', 'Climate Presets');
  String get temperatureLabel => t('درجة الحرارة', 'Temperature');
  String get humidityLabel => t('الرطوبة', 'Humidity');
  String get occasionLabel => t('المناسبة', 'Occasion');
  String get topSinglePerfumes => t('أفضل 3 عطور منفردة لليوم', 'Top 3 Single Fragrances Today');
  String get topLayeringPairs => t('أفضل توليفتين للدمج اليوم', 'Top 2 Layering Combos Today');
  String get openInLab => t('فتح في المختبر', 'Open in Lab');
  String get matchLabel => t('توافق', 'Match');
  String get savedBadge => t('محفوظة', 'Saved');
  String get aiPickBadge => t('اقتراح ذكي', 'Lab Pick');

  // Settings Screen
  String get settingsTitle => t('الإعدادات', 'Settings');
  String get languageSection => t('اللغة والاتجاه', 'Language & Direction');
  String get arabicOption => 'العربية (RTL)';
  String get englishOption => 'English (LTR)';
  String get appearanceSection => t('المظهر الفاخر', 'Luxury Appearance');
  String get darkGlassTitle => t('الزجاج الأسود الليلي (Obsidian Noir)', 'Obsidian Noir (Dark Glass)');
  String get lightGlassTitle => t('حرير المرمر الفاتح (Alabaster Silk)', 'Alabaster Silk (Light Glass)');
  String get dataBackupSection => t('البيانات والنسخ الاحتياطي', 'Data & Backup');
  String get exportJsonTitle => t('تصدير الخزانة إلى JSON', 'Export Wardrobe JSON');
  String get exportJsonSubtitle => t(
    'نسخ كامل الخزانة والتوليفات وسجل الاستخدام إلى الحافظة',
    'Copy your complete wardrobe, recipes & wear logs to clipboard',
  );
  String get copyBackupButton => t('نسخ JSON', 'Copy JSON');
  String get viewJsonButton => t('معاينة', 'Preview');
  String get jsonCopiedMessage =>
      t('تم نسخ النسخة الاحتياطية JSON إلى الحافظة.', 'Wardrobe JSON backup copied to clipboard.');
  String get resetDemoTitle => t('استعادة العطور الافتراضية (16 عطراً)', 'Reset Demo Collection (16 Fragrances)');
  String get resetDemoSubtitle => t(
    'إعادة تهيئة قاعدة البيانات المحلية بالعطور العالمية والشرقية الافتراضية',
    'Restore the local SQLite database to the 16 curated global & Middle Eastern fragrances',
  );
  String get resetButton => t('استعادة', 'Reset');
  String get resetConfirmBody => t(
    'سيتم استبدال التعديلات الحالية بالبيانات الافتراضية. هل ترغب بالمتابعة؟',
    'This will replace current entries with the 16 default fragrances. Continue?',
  );
  String get resetCompleteMessage =>
      t('تمت استعادة الخزانة الافتراضية بنجاح.', 'Default wardrobe restored.');
  String get aboutTitle => t('عن تطبيق عَطْرَا', 'About ATRA');
  String get aboutBody => t(
    'عَطْرَا (ATRA) يعمل 100% دون اتصال بالإنترنت عبر قاعدة بيانات SQLite محلية، مع محرك دمج عطري حتمي ومختبر التطيّب الخليجي وتوافق كامل مع قارئات الشاشة.',
    'ATRA runs 100% offline with local SQLite storage, a deterministic olfactory layering engine, Gulf perfuming rituals, and full screen-reader accessibility.',
  );
  String get statsRecipes => t('التوليفات', 'Recipes');
  String get statsWears => t('الاستخدامات', 'Wears');
}
