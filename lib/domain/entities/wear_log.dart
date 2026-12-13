/// Logged fragrance wear event tracking bottle consumption over time.
class WearLog {
  const WearLog({
    this.id,
    required this.perfumeId,
    this.recipeId,
    required this.spraysUsed,
    required this.tempCelsius,
    required this.occasion,
    required this.timestamp,
  });

  final int? id;
  final int perfumeId;
  final int? recipeId;
  final int spraysUsed;
  final int tempCelsius;
  final String occasion;
  final int timestamp;

  /// Each spray deducts 0.1 ml from the bottle.
  double get mlDeducted => double.parse((spraysUsed * 0.1).toStringAsFixed(2));

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'perfume_id': perfumeId,
      'recipe_id': recipeId,
      'sprays_used': spraysUsed,
      'temp_celsius': tempCelsius,
      'occasion': occasion,
      'timestamp': timestamp,
    };
  }

  factory WearLog.fromMap(Map<String, Object?> map) {
    return WearLog(
      id: map['id'] as int?,
      perfumeId: (map['perfume_id'] as num).toInt(),
      recipeId: (map['recipe_id'] as num?)?.toInt(),
      spraysUsed: (map['sprays_used'] as num).toInt(),
      tempCelsius: (map['temp_celsius'] as num).toInt(),
      occasion: map['occasion'] as String,
      timestamp: (map['timestamp'] as num).toInt(),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'perfumeId': perfumeId,
      'recipeId': recipeId,
      'spraysUsed': spraysUsed,
      'tempCelsius': tempCelsius,
      'occasion': occasion,
      'timestamp': timestamp,
    };
  }
}
