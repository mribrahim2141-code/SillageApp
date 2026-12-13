/// Saved scent-layering combination persisted in SQLite.
class LayeringRecipe {
  const LayeringRecipe({
    this.id,
    required this.basePerfumeId,
    required this.topPerfumeId,
    required this.compatibilityScore,
    required this.baseSprays,
    required this.topSprays,
    required this.rationaleEn,
    required this.rationaleAr,
    required this.weatherTag,
    required this.userRating,
    required this.longevityHours,
    required this.createdAt,
  });

  final int? id;
  final int basePerfumeId;
  final int topPerfumeId;
  final int compatibilityScore;
  final int baseSprays;
  final int topSprays;
  final String rationaleEn;
  final String rationaleAr;
  final String weatherTag;
  final double userRating;
  final int longevityHours;
  final int createdAt;

  String localizedRationale(bool isArabic) =>
      isArabic ? rationaleAr : rationaleEn;

  LayeringRecipe copyWith({
    int? id,
    int? basePerfumeId,
    int? topPerfumeId,
    int? compatibilityScore,
    int? baseSprays,
    int? topSprays,
    String? rationaleEn,
    String? rationaleAr,
    String? weatherTag,
    double? userRating,
    int? longevityHours,
    int? createdAt,
  }) {
    return LayeringRecipe(
      id: id ?? this.id,
      basePerfumeId: basePerfumeId ?? this.basePerfumeId,
      topPerfumeId: topPerfumeId ?? this.topPerfumeId,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      baseSprays: baseSprays ?? this.baseSprays,
      topSprays: topSprays ?? this.topSprays,
      rationaleEn: rationaleEn ?? this.rationaleEn,
      rationaleAr: rationaleAr ?? this.rationaleAr,
      weatherTag: weatherTag ?? this.weatherTag,
      userRating: userRating ?? this.userRating,
      longevityHours: longevityHours ?? this.longevityHours,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'base_perfume_id': basePerfumeId,
      'top_perfume_id': topPerfumeId,
      'compatibility_score': compatibilityScore,
      'base_sprays': baseSprays,
      'top_sprays': topSprays,
      'rationale_en': rationaleEn,
      'rationale_ar': rationaleAr,
      'weather_tag': weatherTag,
      'user_rating': userRating,
      'longevity_hours': longevityHours,
      'created_at': createdAt,
    };
  }

  factory LayeringRecipe.fromMap(Map<String, Object?> map) {
    return LayeringRecipe(
      id: map['id'] as int?,
      basePerfumeId: (map['base_perfume_id'] as num).toInt(),
      topPerfumeId: (map['top_perfume_id'] as num).toInt(),
      compatibilityScore: (map['compatibility_score'] as num).toInt(),
      baseSprays: (map['base_sprays'] as num).toInt(),
      topSprays: (map['top_sprays'] as num).toInt(),
      rationaleEn: map['rationale_en'] as String,
      rationaleAr: map['rationale_ar'] as String,
      weatherTag: map['weather_tag'] as String,
      userRating: (map['user_rating'] as num).toDouble(),
      longevityHours: (map['longevity_hours'] as num).toInt(),
      createdAt: (map['created_at'] as num).toInt(),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'basePerfumeId': basePerfumeId,
      'topPerfumeId': topPerfumeId,
      'compatibilityScore': compatibilityScore,
      'baseSprays': baseSprays,
      'topSprays': topSprays,
      'rationaleEn': rationaleEn,
      'rationaleAr': rationaleAr,
      'weatherTag': weatherTag,
      'userRating': userRating,
      'longevityHours': longevityHours,
      'createdAt': createdAt,
    };
  }
}
