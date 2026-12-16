# سياسة الخصوصية — تطبيق عَطْرَا (ATRA)
**آخر تحديث:** ديسمبر 2026  
**المقر:** جدة، المملكة العربية السعودية  
**الموقع الإلكتروني:** [atra.sa](https://atra.sa)  
**التواصل:** privacy@atra.sa

---

## 1. نظرة عامة ومبدأ السيادة على البيانات
صُمّم تطبيق **عَطْرَا (ATRA)** وفق بنية **العمل المحلي أولاً (Offline-First)** لتمكين المستخدم من إدارة خزانته العطرية، وحماية محفظته من الشراء المكرر، وتنسيق خلطات العود والبخور دون الحاجة إلى إنشاء حساب أو تسجيل الدخول. تبقى بياناتك العطرية ملكاً لك وتُخزَّن محلياً على جهازك.

---

## 2. البيانات المحفوظة محلياً على جهازك
يحفظ التطبيق البيانات التالية داخل قاعدة بيانات محلية معزولة (`SQLite`) ومساحة التخزين الخاصة بالتطبيق على هاتفك فقط:
* **محتويات الخزانة العطرية:** أسماء العطور، الدور والعلامات التجارية، التركيزات، النوتات العطرية، الأحجام بالمليلتر، والكميات المتبقية.
* **سجلات الاستخدام والتقويم:** تواريخ التطيّب، عدد الرشات أو المسحات، والمناسبات المختارة.
* **مختبر الدمج والتعتيق:** التوليفات المحفوظة، تقييماتك الشخصية، ومؤقتات تعتيق العطور (`Maceration`).
* **قائمة الأمنيات والتفضيلات:** العطور المضافة لقائمة الأمنيات، وإعدادات اللغة والمظهر (`Obsidian Noir` / `Alabaster Silk`).

لا يقوم التطبيق برفع هذه البيانات أو نسخها تلقائياً إلى أي خوادم خارجية.

---

## 3. أذونات الجهاز وكيفية استخدامها
يطلب تطبيق **عَطْرَا (ATRA)** الحد الأدنى من الأذونات التقنية اللازمة لتشغيل ميزاته:

1. **الكاميرا (`android.permission.CAMERA`):**
   * **الغرض:** قراءة رموز الباركود (`Barcode`) والتعرف الضوئي على النصوص المطبوعة على ملصقات زجاجات العطور (`On-Device OCR`) لتعبئة بيانات العطر بسرعة.
   * **المعالجة:** تتم معالجة الصور والنصوص بالكامل على معالج هاتفك محلياً عبر مكتبة التعرف المدمجة، ولا يتم حفظ الصور على خوادم خارجية أو مشاركتها مع أي طرف ثالث.
2. **الوصول إلى الإنترنت (`android.permission.INTERNET`):**
   * **الغرض:** جلب بيانات الطقس اللحظية (درجة الحرارة ونسبة الرطوبة) عند استخدام مستشار العطر اليومي ومعايرة الأداء المناخي لمدن الخليج.
   * **المعالجة:** يتصل التطبيق بخدمة الطقس المفتوحة **Open-Meteo** لإرسال إحداثيات الطقس فقط دون إرسال أي معرّفات شخصية أو بيانات من خزانتك.

---

## 4. النسخ الاحتياطي المشفّر (`ATRA-VAULT-V1`)
يوفر التطبيق أداة تصدير واستعادة يدوية تحت تحكمك الكامل:
* يمكنك تصدير خزانتك وقائمة أمنياتك بصيغة نصية مشفّرة (`ATRA-VAULT-V1`) محمية برمز سري (`PIN`) تختاره بنفسك، ويتم التشفير وفك التشفير محلياً على جهازك.
* أنت وحدك من يحتفظ بالرمز السري وبملف النسخة الاحتياطية عند مشاركته أو نقله إلى جهاز آخر.

---

## 5. مشاركة بطاقات الخلطات ودليل الهدايا (`atra.sa/gift`)
* عند اختيارك مشاركة **بطاقة خلطة عطرية** أو **دليل الهدايا بلا تكرار** مع الأهل والأصدقاء، يقوم التطبيق بتوليد نص أو رابط يحتوي فقط على العناصر التي حددتها للمشاركة (مثل قائمة الأمنيات أو العطور المستبعدة من التكرار).
* لا يتم إنشاء ملف شخصي عام أو تخزين بياناتك في قواعد بيانات سحابية عند توليد الرابط.

---

## 6. الإعلانات والتتبع وخدمات الطرف الثالث
* **لا إعلانات ولا تتبع سلوكي:** لا يتضمن تطبيق **عَطْرَا (ATRA)** أي شبكات إعلانية أو أدوات تتبع إعلاني (`Ad SDKs`).
* **مزود بيانات الطقس:** تُستخدم واجهة برمجة تطبيقات **Open-Meteo** حصرياً للحصول على قراءات الحرارة والرطوبة، وتخضع طلبات الطقس لسياسة الخصوصية الخاصة بخدمة Open-Meteo.

---

## 7. خصوصية الأطفال
تطبيق **عَطْرَا (ATRA)** موجّه للمهتمين بالعطور ومقتنيها، ولا يجمع عن قصد أي بيانات شخصية من الأطفال دون سن 13 عاماً.

---

## 8. حقوقك في حذف البيانات والتواصل معنا
بما أن جميع بياناتك مخزنة محلياً على جهازك، يمكنك في أي وقت:
* تعديل أو حذف أي عطر أو سجل استخدام من داخل التطبيق.
* إعادة ضبط الخزانة إلى الوضع الافتراضي من شاشة **الإعدادات**.
* مسح بيانات التطبيق بالكامل عبر إعدادات نظام أندرويد أو إلغاء تثبيت التطبيق.

للاستفسارات المتعلقة بالخصوصية وحماية البيانات (بما يتوافق مع مبادئ نظام حماية البيانات الشخصية في المملكة العربية السعودية)، يمكنك التواصل عبر:
* **البريد الإلكتروني:** privacy@atra.sa
* **مستودع المشروع الرسمي:** [github.com/mribrahim2141-code/SillageApp](https://github.com/mribrahim2141-code/SillageApp)

---
---

# Privacy Policy — ATRA (عَطْرَا)
**Last Updated:** December 2026  
**Location:** Jeddah, Kingdom of Saudi Arabia  
**Website:** [atra.sa](https://atra.sa)  
**Contact:** privacy@atra.sa

---

## 1. Overview & Data Sovereignty
**ATRA (عَطْرَا)** is engineered with an **Offline-First** architecture to help fragrance enthusiasts organize their wardrobe, avoid duplicate purchases, and layer Oud and Bakhoor safely—without requiring user registration or account creation. Your collection data remains on your device under your direct control.

---

## 2. Data Stored Locally on Your Device
ATRA stores your fragrance records in an isolated local `SQLite` database and app-private storage on your device:
* **Fragrance Wardrobe:** Perfume names, houses/brands, concentrations, olfactory notes, bottle sizes, and remaining milliliter levels.
* **Wear Logs & Calendar:** Wear dates, spray/dab counts, and selected occasions.
* **Layer Lab & Maceration:** Saved layering recipes, personal ratings, and maceration resting timers.
* **Wishlist & App Preferences:** Saved wishlist items, language preference (Arabic/English), and visual theme (`Obsidian Noir` / `Alabaster Silk`).

ATRA does not automatically upload or sync your personal wardrobe to remote servers.

---

## 3. Device Permissions & Usage
ATRA requests only the permissions required for its core features:

1. **Camera (`android.permission.CAMERA`):**
   * **Purpose:** Scanning perfume box barcodes and performing on-device Optical Character Recognition (`OCR`) on bottle labels to auto-fill fragrance details.
   * **Processing:** All image and text recognition runs locally on your device. Camera frames are not uploaded to external servers or shared with third parties.
2. **Internet Access (`android.permission.INTERNET`):**
   * **Purpose:** Fetching live temperature and humidity readings for the Daily Scent Advisor and Gulf Climate Performance tools.
   * **Processing:** ATRA queries the **Open-Meteo** weather API with location weather parameters only, without transmitting personal identifiers or wardrobe contents.

---

## 4. Encrypted Backup Vault (`ATRA-VAULT-V1`)
ATRA provides user-controlled local backup and restore tools:
* You can export your wardrobe and wishlist as a PIN-encrypted vault string (`ATRA-VAULT-V1`) or plain JSON.
* Encryption and decryption are performed locally on your device using your chosen passphrase. Only you hold the passphrase and the exported backup file.

---

## 5. Blend Cards & Zero-Guesswork Gift Links (`atra.sa/gift`)
* When you choose to share a **Layering Blend Card** or a **Zero-Guesswork Gift Guide**, ATRA encodes only the items you explicitly select to share (such as wishlist items, scent DNA preferences, and optional owned exclusions) into a portable message or self-contained link.
* Generating a gift link does not create a public user profile or store personal records on remote servers.

---

## 6. Advertising, Analytics & Third-Party Services
* **No Ads or Ad Trackers:** ATRA contains no third-party advertising SDKs or behavioral tracking libraries.
* **Weather Data Provider:** **Open-Meteo** is used solely to retrieve real-time temperature and humidity values.

---

## 7. Children's Privacy
ATRA is intended for general fragrance enthusiasts and does not knowingly collect personal information from children under the age of 13.

---

## 8. Data Deletion & Contact
Because your data resides locally on your device, you can delete individual bottles, clear wear logs, reset the collection from **Settings**, or remove all local data at any time by clearing app storage or uninstalling the app.

For privacy inquiries, contact us at:
* **Email:** privacy@atra.sa
* **Official Repository:** [github.com/mribrahim2141-code/SillageApp](https://github.com/mribrahim2141-code/SillageApp)
