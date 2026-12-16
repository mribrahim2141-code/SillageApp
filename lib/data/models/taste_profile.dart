import 'dart:convert';

class TasteProfile {
  final String genderPreference; // 'men', 'women', 'both', 'any'
  final String ageRange; // '18-24', '25-34', '35-44', '45-54', '55+', 'undisclosed'
  final List<String> preferredFamilies; // up to 3 family keys
  final String sillagePreference; // 'light', 'moderate', 'strong'
  final List<String> occasions; // 'day', 'evening', 'special'
  final double fontScale; // 0.9, 1.0, 1.15
  final bool useCelsius; // true = °C, false = °F
  final bool calmNotificationsEnabled;
  final bool notifySeasonChange;
  final bool notifyBottleMilestones;
  final bool onboardingCompleted;

  const TasteProfile({
    this.genderPreference = 'any',
    this.ageRange = 'undisclosed',
    this.preferredFamilies = const [],
    this.sillagePreference = 'moderate',
    this.occasions = const ['day', 'evening'],
    this.fontScale = 1.0,
    this.useCelsius = true,
    this.calmNotificationsEnabled = true,
    this.notifySeasonChange = true,
    this.notifyBottleMilestones = true,
    this.onboardingCompleted = false,
  });

  TasteProfile copyWith({
    String? genderPreference,
    String? ageRange,
    List<String>? preferredFamilies,
    String? sillagePreference,
    List<String>? occasions,
    double? fontScale,
    bool? useCelsius,
    bool? calmNotificationsEnabled,
    bool? notifySeasonChange,
    bool? notifyBottleMilestones,
    bool? onboardingCompleted,
  }) {
    return TasteProfile(
      genderPreference: genderPreference ?? this.genderPreference,
      ageRange: ageRange ?? this.ageRange,
      preferredFamilies: preferredFamilies ?? this.preferredFamilies,
      sillagePreference: sillagePreference ?? this.sillagePreference,
      occasions: occasions ?? this.occasions,
      fontScale: fontScale ?? this.fontScale,
      useCelsius: useCelsius ?? this.useCelsius,
      calmNotificationsEnabled: calmNotificationsEnabled ?? this.calmNotificationsEnabled,
      notifySeasonChange: notifySeasonChange ?? this.notifySeasonChange,
      notifyBottleMilestones: notifyBottleMilestones ?? this.notifyBottleMilestones,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toMap() => {
        'genderPreference': genderPreference,
        'ageRange': ageRange,
        'preferredFamilies': preferredFamilies,
        'sillagePreference': sillagePreference,
        'occasions': occasions,
        'fontScale': fontScale,
        'useCelsius': useCelsius,
        'calmNotificationsEnabled': calmNotificationsEnabled,
        'notifySeasonChange': notifySeasonChange,
        'notifyBottleMilestones': notifyBottleMilestones,
        'onboardingCompleted': onboardingCompleted,
      };

  factory TasteProfile.fromMap(Map<String, dynamic> map) {
    return TasteProfile(
      genderPreference: map['genderPreference'] as String? ?? 'any',
      ageRange: map['ageRange'] as String? ?? 'undisclosed',
      preferredFamilies: List<String>.from(map['preferredFamilies'] ?? const []),
      sillagePreference: map['sillagePreference'] as String? ?? 'moderate',
      occasions: List<String>.from(map['occasions'] ?? const ['day', 'evening']),
      fontScale: (map['fontScale'] as num?)?.toDouble() ?? 1.0,
      useCelsius: map['useCelsius'] as bool? ?? true,
      calmNotificationsEnabled: map['calmNotificationsEnabled'] as bool? ?? true,
      notifySeasonChange: map['notifySeasonChange'] as bool? ?? true,
      notifyBottleMilestones: map['notifyBottleMilestones'] as bool? ?? true,
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory TasteProfile.fromJson(String source) {
    try {
      return TasteProfile.fromMap(jsonDecode(source) as Map<String, dynamic>);
    } catch (_) {
      return const TasteProfile();
    }
  }
}

class DiaryEntry {
  final String id;
  final String perfumeId;
  final String perfumeName;
  final String brand;
  final DateTime wornAt;
  final String venue; // 'work', 'majlis', 'evening', 'occasion', 'daily'
  final int moodRating; // 1 to 5
  final String note;
  final int spraysCount;

  const DiaryEntry({
    required this.id,
    required this.perfumeId,
    required this.perfumeName,
    required this.brand,
    required this.wornAt,
    this.venue = 'daily',
    this.moodRating = 5,
    this.note = '',
    this.spraysCount = 4,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'perfumeId': perfumeId,
        'perfumeName': perfumeName,
        'brand': brand,
        'wornAt': wornAt.toIso8601String(),
        'venue': venue,
        'moodRating': moodRating,
        'note': note,
        'spraysCount': spraysCount,
      };

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'] as String? ?? '',
      perfumeId: map['perfumeId'] as String? ?? '',
      perfumeName: map['perfumeName'] as String? ?? '',
      brand: map['brand'] as String? ?? '',
      wornAt: DateTime.tryParse(map['wornAt'] as String? ?? '') ?? DateTime.now(),
      venue: map['venue'] as String? ?? 'daily',
      moodRating: (map['moodRating'] as num?)?.toInt() ?? 5,
      note: map['note'] as String? ?? '',
      spraysCount: (map['spraysCount'] as num?)?.toInt() ?? 4,
    );
  }
}
