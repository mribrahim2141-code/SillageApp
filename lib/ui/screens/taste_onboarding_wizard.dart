import 'dart:ui';
import 'package:flutter/material.dart';
import '../../data/models/taste_profile.dart';
import '../../data/services/taste_engine_service.dart';

class TasteOnboardingWizard extends StatefulWidget {
  final TasteProfile initialProfile;
  final VoidCallback onCompleted;

  const TasteOnboardingWizard({
    super.key,
    required this.initialProfile,
    required this.onCompleted,
  });

  @override
  State<TasteOnboardingWizard> createState() => _TasteOnboardingWizardState();
}

class _TasteOnboardingWizardState extends State<TasteOnboardingWizard> {
  final TasteEngineService _engine = TasteEngineService();
  final PageController _pageController = PageController();
  int _currentStep = 0;

  late String _gender;
  late String _ageRange;
  late List<String> _families;
  late String _sillage;
  late List<String> _occasions;

  static const _familyOptions = [
    {'key': 'citrus', 'title': 'حمضيات', 'sub': 'برغموت، ليمون، جريب فروت', 'icon': Icons.wb_sunny_outlined},
    {'key': 'marine', 'title': 'نسيم البحر', 'sub': 'نعناع، نسيم البحر، قطن نظيف', 'icon': Icons.waves_outlined},
    {'key': 'floral', 'title': 'زهور', 'sub': 'ورد طائفي، ياسمين، سوسن', 'icon': Icons.local_florist_outlined},
    {'key': 'woody', 'title': 'أخشاب', 'sub': 'أرز، صندل، فيتيفر', 'icon': Icons.park_outlined},
    {'key': 'vanilla', 'title': 'فانيليا وعنبر', 'sub': 'فانيليا، كراميل، عنبر دافئ', 'icon': Icons.auto_awesome_outlined},
    {'key': 'spicy', 'title': 'توابل', 'sub': 'فلفل، هيل، زعفران', 'icon': Icons.whatshot_outlined},
    {'key': 'oud', 'title': 'عود ودخان وجلد', 'sub': 'دهن عود، بخور، جلود فاخرة', 'icon': Icons.local_fire_department_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _gender = widget.initialProfile.genderPreference;
    _ageRange = widget.initialProfile.ageRange;
    _families = List<String>.from(widget.initialProfile.preferredFamilies);
    _sillage = widget.initialProfile.sillagePreference;
    _occasions = List<String>.from(widget.initialProfile.occasions);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish({bool skipped = false}) async {
    final updated = widget.initialProfile.copyWith(
      genderPreference: skipped ? widget.initialProfile.genderPreference : _gender,
      ageRange: skipped ? widget.initialProfile.ageRange : _ageRange,
      preferredFamilies: skipped ? widget.initialProfile.preferredFamilies : _families,
      sillagePreference: skipped ? widget.initialProfile.sillagePreference : _sillage,
      occasions: skipped ? widget.initialProfile.occasions : _occasions,
      onboardingCompleted: true,
    );
    await _engine.saveProfile(updated);
    if (mounted) widget.onCompleted();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFEAD07A) : const Color(0xFFA87C22);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B0A0E) : const Color(0xFFF6F2EA),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: Skip & Step Counter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => _finish(skipped: true),
                    child: Text('تخطي', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
                  ),
                  Text(
                    'ذوقك • ${_currentStep + 1} من 4',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            // Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_currentStep + 1) / 4,
                  minHeight: 5,
                  backgroundColor: gold.withOpacity(0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(gold),
                ),
              ),
            ),
            // Wizard Steps
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (idx) => setState(() => _currentStep = idx),
                children: [
                  _buildGenderStep(gold, isDark),
                  _buildAgeStep(gold, isDark),
                  _buildFamiliesStep(gold, isDark),
                  _buildSillageAndOccasionStep(gold, isDark),
                ],
              ),
            ),
            // Bottom Action Bar
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: () => _pageController.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                      child: const Text('رجوع'),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: isDark ? const Color(0xFF0B0A0E) : Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    onPressed: _nextStep,
                    child: Text(
                      _currentStep == 3 ? 'عرض مجموعتي' : 'التالي',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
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

  Widget _buildGenderStep(Color gold, bool isDark) {
    final options = [
      {'key': 'men', 'title': 'رجالي', 'sub': 'وعطور للجنسين أيضاً'},
      {'key': 'women', 'title': 'نسائي', 'sub': 'وعطور للجنسين أيضاً'},
      {'key': 'both', 'title': 'مزيج من الاثنين', 'sub': 'رجالي ونسائي وللجنسين'},
      {'key': 'any', 'title': 'لا تفضيل', 'sub': 'الرائحة وحدها هي المعيار'},
    ];
    return _stepContainer(
      title: 'أي عطور تضعها عادةً؟',
      subtitle: 'يحدد هذا ما نقترحه أولاً، وسترى كل شيء رغم ذلك.',
      child: Column(
        children: options.map((opt) {
          final selected = _gender == opt['key'];
          return _glassOptionTile(
            title: opt['title']!,
            subtitle: opt['sub']!,
            selected: selected,
            gold: gold,
            isDark: isDark,
            onTap: () => setState(() => _gender = opt['key']!),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAgeStep(Color gold, bool isDark) {
    final ages = [
      {'key': '18-24', 'label': '18–24'},
      {'key': '25-34', 'label': '25–34'},
      {'key': '35-44', 'label': '35–44'},
      {'key': '45-54', 'label': '45–54'},
      {'key': '55+', 'label': '55 فأكثر'},
      {'key': 'undisclosed', 'label': 'أفضّل عدم الإجابة'},
    ];
    return _stepContainer(
      title: 'كم عمرك؟',
      subtitle: 'حتى لا نقترح عطوراً تبدو أصغر أو أنضج من عمرك. يمكنك تغيير ذلك في أي وقت.',
      child: Column(
        children: ages.map((item) {
          final selected = _ageRange == item['key'];
          return _glassOptionTile(
            title: item['label']!,
            selected: selected,
            gold: gold,
            isDark: isDark,
            onTap: () => setState(() => _ageRange = item['key']!),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFamiliesStep(Color gold, bool isDark) {
    return _stepContainer(
      title: 'ما الذي تميل إليه؟',
      subtitle: 'اختر ثلاثاً كحد أقصى (${_families.length}/3).',
      child: Column(
        children: _familyOptions.map((fam) {
          final key = fam['key'] as String;
          final selected = _families.contains(key);
          return _glassOptionTile(
            title: fam['title'] as String,
            subtitle: fam['sub'] as String,
            icon: fam['icon'] as IconData,
            selected: selected,
            gold: gold,
            isDark: isDark,
            onTap: () {
              setState(() {
                if (selected) {
                  _families.remove(key);
                } else if (_families.length < 3) {
                  _families.add(key);
                }
              });
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSillageAndOccasionStep(Color gold, bool isDark) {
    final strengths = [
      {'key': 'light', 'title': 'خفيف', 'sub': 'قريب من البشرة؛ يُلاحظ عند العناق'},
      {'key': 'moderate', 'title': 'معتدل', 'sub': 'يُلاحظ حين يقترب منك أحد'},
      {'key': 'strong', 'title': 'قوي', 'sub': 'يترك أثراً؛ ويسألك الناس عن عطرك'},
    ];
    final times = [
      {'key': 'day', 'title': 'النهار والعمل'},
      {'key': 'evening', 'title': 'السهرات والمجالس'},
      {'key': 'special', 'title': 'الأيام المميزة والمناسبات'},
    ];
    return _stepContainer(
      title: 'قوة الفوحان ومتى تضعه؟',
      subtitle: 'هذا يحدد نقطة البداية، وتقييماتك تضبطه بدقة.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...strengths.map((s) => _glassOptionTile(
                title: s['title']!,
                subtitle: s['sub']!,
                selected: _sillage == s['key'],
                gold: gold,
                isDark: isDark,
                onTap: () => setState(() => _sillage = s['key']!),
              )),
          const SizedBox(height: 14),
          Text('أوقات التطيّب المفضلة:', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: times.map((t) {
              final key = t['key']!;
              final active = _occasions.contains(key);
              return FilterChip(
                label: Text(t['title']!),
                selected: active,
                selectedColor: gold.withOpacity(0.25),
                checkmarkColor: gold,
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _occasions.add(key);
                    } else if (_occasions.length > 1) {
                      _occasions.remove(key);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _stepContainer({required String title, required String subtitle, required Widget child}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey.shade400)),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }

  Widget _glassOptionTile({
    required String title,
    String? subtitle,
    IconData? icon,
    required bool selected,
    required Color gold,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: selected
                    ? gold.withOpacity(isDark ? 0.16 : 0.12)
                    : (isDark ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.75)),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? gold : (isDark ? Colors.white12 : Colors.black12),
                  width: selected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: selected ? gold : Colors.grey,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(subtitle, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400)),
                        ],
                      ],
                    ),
                  ),
                  if (icon != null) Icon(icon, color: gold.withOpacity(0.85)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
