import 'package:flutter/material.dart';
import '../../data/models/taste_profile.dart';
import '../../data/services/taste_engine_service.dart';

class DiaryLogScreen extends StatefulWidget {
  final List entries;
  final VoidCallback onOpenToday;
  final ValueChanged<DiaryEntry> onAddEntry;

  const DiaryLogScreen({
    super.key,
    required this.entries,
    required this.onOpenToday,
    required this.onAddEntry,
  });

  @override
  State<DiaryLogScreen> createState() => _DiaryLogScreenState();
}

class _DiaryLogScreenState extends State<DiaryLogScreen> {
  void _showAddDiarySheet(Color gold, bool isDark) {
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String venue = 'work';
    int rating = 5;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF14121A) : const Color(0xFFF6F2EA),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'سجّل تطيّب اليوم',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: gold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم العطر أو الخلطة'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: brandCtrl,
                decoration: const InputDecoration(labelText: 'الدار / الماركة'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: venue,
                decoration: const InputDecoration(labelText: 'أين ذهبت؟'),
                items: const [
                  DropdownMenuItem(value: 'work', child: Text('العمل والمكتب')),
                  DropdownMenuItem(value: 'majlis', child: Text('مجلس وضيافة')),
                  DropdownMenuItem(value: 'evening', child: Text('سهرة وعشاء')),
                  DropdownMenuItem(value: 'occasion', child: Text('مناسبة وزفاف')),
                  DropdownMenuItem(value: 'daily', child: Text('مشاوير يومية')),
                ],
                onChanged: (v) => setSheetState(() => venue = v ?? 'work'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('كيف شعرت؟'),
                  const Spacer(),
                  ...List.generate(5, (i) {
                    final star = i + 1;
                    return IconButton(
                      onPressed: () => setSheetState(() => rating = star),
                      icon: Icon(
                        star <= rating ? Icons.star : Icons.star_border,
                        color: gold,
                      ),
                    );
                  }),
                ],
              ),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'ملاحظة (إطراءات، ثبات في الحر...)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: isDark ? const Color(0xFF0B0A0E) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    widget.onAddEntry(
                      DiaryEntry(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        perfumeId: nameCtrl.text.trim(),
                        perfumeName: nameCtrl.text.trim(),
                        brand: brandCtrl.text.trim().isEmpty ? 'خزانتي' : brandCtrl.text.trim(),
                        wornAt: DateTime.now(),
                        venue: venue,
                        moodRating: rating,
                        note: noteCtrl.text.trim(),
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('حفظ في اليوميات', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _venueLabel(String key) {
    switch (key) {
      case 'work':
        return 'العمل والمكتب';
      case 'majlis':
        return 'مجلس وضيافة';
      case 'evening':
        return 'سهرة وعشاء';
      case 'occasion':
        return 'مناسبة وزفاف';
      default:
        return 'مشاوير يومية';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFEAD07A) : const Color(0xFFA87C22);
    final typedEntries = List<DiaryEntry>.from(widget.entries);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: gold,
        foregroundColor: isDark ? const Color(0xFF0B0A0E) : Colors.white,
        onPressed: () => _showAddDiarySheet(gold, isDark),
        icon: const Icon(Icons.add),
        label: const Text('وضعته اليوم', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
        children: [
          const Text('اليوميات', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (typedEntries.isEmpty) ...[
            const Text('يومياتك تبدأ اليوم', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              'اضغط «وضعته اليوم» ويُحفظ يومك هنا: أين ذهبت، وكيف شعرت، وماذا قال لك أحدهم.',
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('أول مرة تضعه', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('أين ذهبت • ★★★★ كيف شعرت', style: TextStyle(color: gold, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('«وملاحظة، إن أحببت.»', style: TextStyle(color: Colors.grey.shade400, fontSize: 12.5)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: isDark ? const Color(0xFF0B0A0E) : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: widget.onOpenToday,
              child: const Text('فتح «اليوم»', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ] else
            ...typedEntries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: gold.withValues(alpha: 0.24)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.perfumeName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            Text('${entry.wornAt.day}/${entry.wornAt.month}', style: TextStyle(color: gold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_venueLabel(entry.venue)} • ${'★' * entry.moodRating}',
                          style: TextStyle(color: gold, fontSize: 13),
                        ),
                        if (entry.note.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text('«${entry.note}»', style: TextStyle(color: Colors.grey.shade300)),
                        ],
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class YouProfileScreen extends StatelessWidget {
  final TasteProfile profile;
  final List entries;
  final double fontScale;
  final ValueChanged<double> onFontScaleChanged;
  final ValueChanged<TasteProfile> onUpdateProfile;
  final VoidCallback onEditWizard;
  final VoidCallback onOpenVaultBackup;
  final VoidCallback onResetAll;

  const YouProfileScreen({
    super.key,
    required this.profile,
    required this.entries,
    this.fontScale = 1.0,
    required this.onFontScaleChanged,
    required this.onUpdateProfile,
    required this.onEditWizard,
    required this.onOpenVaultBackup,
    required this.onResetAll,
  });

  String _fontScaleLabel(double scale) {
    if (scale <= 0.92) return 'صغير';
    if (scale >= 1.15) return 'كبير';
    return 'متوسط (افتراضي)';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? const Color(0xFFEAD07A) : const Color(0xFFA87C22);
    final engine = TasteEngineService();
    final topNotes = engine.topTasteNotes(profile, entries);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
      children: [
        Text('ذوقك حتى الآن', style: TextStyle(fontSize: 13, color: gold, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(
          topNotes.isEmpty
              ? 'ابدأ بتحديد عائلاتك المفضلة لبناء بصمتك'
              : 'تميل إلى الروائح المميزة بوضوح',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'مبني على اختبار ذوقك. كل استخدام تسجّله يزيده دقة.',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
        ),
        if (topNotes.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: List.generate(topNotes.length, (i) {
              final item = topNotes[i];
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(left: i == 0 && topNotes.length > 1 ? 10 : 0),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: gold.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.auto_awesome, color: gold),
                      const SizedBox(height: 8),
                      Text(item.key.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(
                        i == 0 ? 'الأكثر' : 'غالباً',
                        style: TextStyle(fontSize: 12, color: gold),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
        const Divider(height: 32),

        const Text('معلومات عنك', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(
          'تؤثر هذه في ترتيب كل قائمة في «اكتشف»، ولا تُخفي أي شيء أبداً.',
          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('تعديل اختبار الذوق والعائلات المفضلة'),
          trailing: Icon(Icons.chevron_right, color: gold),
          onTap: onEditWizard,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('النسخ الاحتياطي المشفر (ATRA-VAULT-V1)'),
          trailing: Icon(Icons.shield_outlined, color: gold),
          onTap: onOpenVaultBackup,
        ),
        const Divider(height: 28),

        const Text('التطبيق والمظهر', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('حجم الخط في التطبيق', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            Text(
              _fontScaleLabel(fontScale),
              style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
        Slider(
          value: fontScale.clamp(0.85, 1.25),
          min: 0.85,
          max: 1.25,
          divisions: 4,
          activeColor: gold,
          label: _fontScaleLabel(fontScale),
          onChanged: onFontScaleChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: gold,
          title: const Text('وحدة الحرارة المئوية (°C)'),
          subtitle: Text(profile.useCelsius ? 'مئوية (°C) — مفعّلة للخليج' : 'فهرنهايت (°F)'),
          value: profile.useCelsius,
          onChanged: (v) => onUpdateProfile(profile.copyWith(useCelsius: v)),
        ),
        const Divider(height: 28),

        const Text('إشعارات هادئة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: gold,
          title: const Text('تغيّر المواسم'),
          value: profile.notifySeasonChange,
          onChanged: (v) => onUpdateProfile(profile.copyWith(notifySeasonChange: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: gold,
          title: const Text('محطات زجاجاتك والتعتيق'),
          value: profile.notifyBottleMilestones,
          onChanged: (v) => onUpdateProfile(profile.copyWith(notifyBottleMilestones: v)),
        ),
        Text(
          'مرتان في الأسبوع على الأكثر، وبصمت دائماً، ولا تُرسل ليلاً أبداً. رفّك ويومياتك تبقى على هاتفك دون حاجة إلى حساب.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
        ),
        const Divider(height: 28),

        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('البدء من جديد', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          subtitle: const Text('يحذف تفضيلات الذوق ويومياتك المحلية'),
          trailing: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onTap: onResetAll,
        ),
      ],
    );
  }
}
