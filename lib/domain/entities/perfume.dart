import 'dart:convert';

import 'enums.dart';

/// Core luxury fragrance model persisted in local SQLite storage.
class Perfume {
  const Perfume({
    this.id,
    required this.nameEn,
    required this.nameAr,
    required this.brandEn,
    required this.brandAr,
    required this.concentration,
    required this.family,
    required this.topNotes,
    required this.heartNotes,
    required this.baseNotes,
    required this.bottleSizeMl,
    required this.remainingMl,
    required this.liquidColorHex,
    required this.idealSeasons,
    this.isFavorite = false,
  });

  final int? id;
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;
  final PerfumeConcentration concentration;
  final OlfactoryFamily family;
  final List<String> topNotes;
  final List<String> heartNotes;
  final List<String> baseNotes;
  final int bottleSizeMl;
  final double remainingMl;
  final int liquidColorHex;
  final List<String> idealSeasons;
  final bool isFavorite;

  /// Ratio of remaining liquid in [0.0, 1.0].
  double get remainingRatio {
    if (bottleSizeMl <= 0) return 0.0;
    return (remainingMl / bottleSizeMl).clamp(0.0, 1.0);
  }

  /// Rounded percentage of liquid remaining (0..100).
  int get remainingPercent => (remainingRatio * 100).round();

  /// Low-stock alert triggers strictly below 15% remaining.
  bool get isLowStock => remainingRatio < 0.15;

  String localizedName(bool isArabic) =>
      isArabic && nameAr.trim().isNotEmpty ? nameAr : nameEn;

  String localizedBrand(bool isArabic) =>
      isArabic && brandAr.trim().isNotEmpty ? brandAr : brandEn;

  List<String> get allNotes => [...topNotes, ...heartNotes, ...baseNotes];

  Perfume copyWith({
    int? id,
    String? nameEn,
    String? nameAr,
    String? brandEn,
    String? brandAr,
    PerfumeConcentration? concentration,
    OlfactoryFamily? family,
    List<String>? topNotes,
    List<String>? heartNotes,
    List<String>? baseNotes,
    int? bottleSizeMl,
    double? remainingMl,
    int? liquidColorHex,
    List<String>? idealSeasons,
    bool? isFavorite,
  }) {
    return Perfume(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      brandEn: brandEn ?? this.brandEn,
      brandAr: brandAr ?? this.brandAr,
      concentration: concentration ?? this.concentration,
      family: family ?? this.family,
      topNotes: topNotes ?? this.topNotes,
      heartNotes: heartNotes ?? this.heartNotes,
      baseNotes: baseNotes ?? this.baseNotes,
      bottleSizeMl: bottleSizeMl ?? this.bottleSizeMl,
      remainingMl: remainingMl ?? this.remainingMl,
      liquidColorHex: liquidColorHex ?? this.liquidColorHex,
      idealSeasons: idealSeasons ?? this.idealSeasons,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name_en': nameEn,
      'name_ar': nameAr,
      'brand_en': brandEn,
      'brand_ar': brandAr,
      'concentration': concentration.code,
      'family': family.code,
      'top_notes': jsonEncode(topNotes),
      'heart_notes': jsonEncode(heartNotes),
      'base_notes': jsonEncode(baseNotes),
      'bottle_size_ml': bottleSizeMl,
      'remaining_ml': double.parse(remainingMl.toStringAsFixed(2)),
      'liquid_color_hex': liquidColorHex,
      'ideal_seasons': jsonEncode(idealSeasons),
      'is_favorite': isFavorite ? 1 : 0,
    };
  }

  factory Perfume.fromMap(Map<String, Object?> map) {
    return Perfume(
      id: map['id'] as int?,
      nameEn: map['name_en'] as String,
      nameAr: map['name_ar'] as String,
      brandEn: map['brand_en'] as String,
      brandAr: map['brand_ar'] as String,
      concentration: PerfumeConcentration.fromCode(
        map['concentration'] as String,
      ),
      family: OlfactoryFamily.fromCode(map['family'] as String),
      topNotes: _decodeStringList(map['top_notes'] as String?),
      heartNotes: _decodeStringList(map['heart_notes'] as String?),
      baseNotes: _decodeStringList(map['base_notes'] as String?),
      bottleSizeMl: (map['bottle_size_ml'] as num).toInt(),
      remainingMl: (map['remaining_ml'] as num).toDouble(),
      liquidColorHex: (map['liquid_color_hex'] as num).toInt(),
      idealSeasons: _decodeStringList(map['ideal_seasons'] as String?),
      isFavorite: ((map['is_favorite'] as num?)?.toInt() ?? 0) == 1,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'nameEn': nameEn,
      'nameAr': nameAr,
      'brandEn': brandEn,
      'brandAr': brandAr,
      'concentration': concentration.code,
      'family': family.code,
      'topNotes': topNotes,
      'heartNotes': heartNotes,
      'baseNotes': baseNotes,
      'bottleSizeMl': bottleSizeMl,
      'remainingMl': double.parse(remainingMl.toStringAsFixed(2)),
      'liquidColorHex':
          '0x${liquidColorHex.toRadixString(16).toUpperCase().padLeft(8, '0')}',
      'idealSeasons': idealSeasons,
      'isFavorite': isFavorite,
    };
  }

  static List<String> _decodeStringList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList(growable: false);
    }
    return const [];
  }
}
