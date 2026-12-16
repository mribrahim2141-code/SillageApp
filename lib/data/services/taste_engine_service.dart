import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/taste_profile.dart';

class MatchPrediction {
  final int percentage;
  final String reasonAr;
  final String reasonEn;

  const MatchPrediction({
    required this.percentage,
    required this.reasonAr,
    required this.reasonEn,
  });
}

class TasteEngineService {
  static const String _profileKey = 'atra_taste_profile_v1';
  static const String _diaryKey = 'atra_diary_entries_v1';

  Future<TasteProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return const TasteProfile();
    return TasteProfile.fromJson(raw);
  }

  Future<void> saveProfile(TasteProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, profile.toJson());
  }

  Future<List<DiaryEntry>> loadDiaryEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_diaryKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      final entries = <DiaryEntry>[];
      for (final item in decoded) {
        entries.add(DiaryEntry.fromMap(Map<String, dynamic>.from(item as Map)));
      }
      entries.sort((a, b) => b.wornAt.compareTo(a.wornAt));
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<void> addDiaryEntry(DiaryEntry entry) async {
    final entries = await loadDiaryEntries();
    entries.insert(0, entry);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _diaryKey,
      jsonEncode(entries.map((e) => e.toMap()).toList()),
    );
  }

  Future<void> resetTasteAndDiary() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    await prefs.remove(_diaryKey);
  }

  MatchPrediction predictMatch({
    required TasteProfile profile,
    required String family,
    required List notes,
    required String sillageLevel,
    List history = const [],
  }) {
    int score = 54;
    String matchedLabelAr = 'تركيبة متوازنة تناسب ذائقتك';
    String matchedLabelEn = 'Balanced composition suited to your profile';

    final normFamily = family.toLowerCase();
    final normNotes = notes.map((n) => n.toString().toLowerCase()).toList();

    for (final pref in profile.preferredFamilies) {
      final p = pref.toLowerCase();
      if (normFamily.contains(p) || normNotes.any((n) => n.contains(p))) {
        score += 18;
        matchedLabelAr = 'فيه لمسة من ${_arabicFamilyName(p)}، عائلة تحبها';
        matchedLabelEn = 'Features ${_englishFamilyName(p)}, a family you love';
        break;
      }
    }

    if (profile.sillagePreference == sillageLevel) {
      score += 10;
    }

    if (history.isNotEmpty) {
      int highRated = 0;
      for (final h in history) {
        if (h is DiaryEntry && h.moodRating >= 4) {
          highRated++;
        }
      }
      final bonus = (highRated > 6 ? 6 : highRated) * 2;
      score += bonus;
    }

    final clamped = score < 45 ? 45 : (score > 98 ? 98 : score);
    return MatchPrediction(
      percentage: clamped,
      reasonAr: matchedLabelAr,
      reasonEn: matchedLabelEn,
    );
  }

  List findSimilarPerfumes({
    required String currentId,
    required String currentFamilyKey,
    required List currentNotes,
    required String currentSillage,
    required List catalogMaps,
  }) {
    final normCurrentNotes = currentNotes
        .map((n) => n.toString().toLowerCase().trim())
        .toSet();
    final scored = [];

    for (final raw in catalogMaps) {
      final item = Map.from(raw as Map);
      if (item['id'] == currentId) continue;

      int similarityScore = 0;
      String reason = 'توازن عطري قريب في الأجواء';

      final rawNotes = (item['notes'] ?? []) as List;
      final candidateNotes = rawNotes
          .map((n) => n.toString().toLowerCase().trim())
          .toList();

      final sharedNotes = candidateNotes
          .where((n) => normCurrentNotes.contains(n))
          .toList();

      if (sharedNotes.isNotEmpty) {
        similarityScore += sharedNotes.length * 25;
        final translated = sharedNotes
            .take(2)
            .map(_translateNoteToArabic)
            .join(' و');
        reason = 'يشتركان في نفحات $translated';
      }

      if ((item['familyKey']?.toString().toLowerCase() ?? '') ==
          currentFamilyKey.toLowerCase()) {
        similarityScore += 20;
        if (sharedNotes.isEmpty) {
          reason = 'ينتميان لنفس العائلة العطرية (${item['family'] ?? ''})';
        }
      }

      if ((item['sillageKey']?.toString() ?? '') == currentSillage) {
        similarityScore += 10;
      }

      if (similarityScore > 0) {
        scored.add({
          'score': similarityScore,
          'name': item['name']?.toString() ?? '',
          'brand': item['brand']?.toString() ?? '',
          'reason': reason,
        });
      }
    }

    scored.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));

    return scored
        .take(3)
        .map((e) => {
              'name': e['name'].toString(),
              'brand': e['brand'].toString(),
              'reason': e['reason'].toString(),
            })
        .toList();
  }

  String _translateNoteToArabic(String note) {
    const map = {
      'oud': 'العود',
      'amber': 'العنبر',
      'vanilla': 'الفانيليا',
      'bergamot': 'البرغموت',
      'saffron': 'الزعفران',
      'musk': 'المسك',
      'sandalwood': 'خشب الصندل',
      'honey': 'العسل',
      'lavender': 'اللافندر',
      'cardamom': 'الهيل',
      'tobacco': 'التبغ',
      'cedar': 'خشب الأرز',
      'marine': 'نسيم البحر',
    };
    return map[note.toLowerCase()] ?? note;
  }

  List<MapEntry<String, int>> topTasteNotes(
    TasteProfile profile,
    List entries,
  ) {
    final counts = <String, int>{};
    for (final f in profile.preferredFamilies) {
      counts[f] = (counts[f] ?? 0) + 3;
    }
    for (final entry in entries) {
      if (entry is DiaryEntry && entry.moodRating >= 4 && entry.note.isNotEmpty) {
        for (final key in _familyLabelsAr.keys) {
          if (entry.note.toLowerCase().contains(key)) {
            counts[key] = (counts[key] ?? 0) + entry.moodRating;
          }
        }
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(2).toList();
  }

  String inferSeason(String family, List notes) {
    final joined = '$family ${notes.join(' ')}'.toLowerCase();
    if (joined.contains('oud') ||
        joined.contains('amber') ||
        joined.contains('vanilla') ||
        joined.contains('tobacco') ||
        joined.contains('leather') ||
        joined.contains('عود') ||
        joined.contains('عنبر')) {
      return 'winter';
    }
    if (joined.contains('citrus') ||
        joined.contains('marine') ||
        joined.contains('bergamot') ||
        joined.contains('mint') ||
        joined.contains('حمض')) {
      return 'summer';
    }
    if (joined.contains('floral') ||
        joined.contains('rose') ||
        joined.contains('jasmine') ||
        joined.contains('ورد')) {
      return 'spring';
    }
    return 'autumn';
  }

  static const Map<String, String> _familyLabelsAr = {
    'citrus': 'الحمضيات',
    'marine': 'نسيم البحر',
    'floral': 'الزهور',
    'woody': 'الأخشاب',
    'vanilla': 'الفانيليا والعنبر',
    'spicy': 'التوابل الدافئة',
    'oud': 'العود والبخور',
  };

  static const Map<String, String> _familyLabelsEn = {
    'citrus': 'Citrus',
    'marine': 'Marine Breeze',
    'floral': 'Florals',
    'woody': 'Woods',
    'vanilla': 'Vanilla & Amber',
    'spicy': 'Warm Spices',
    'oud': 'Oud & Bakhoor',
  };

  String _arabicFamilyName(String key) => _familyLabelsAr[key] ?? key;
  String _englishFamilyName(String key) => _familyLabelsEn[key] ?? key;
}
