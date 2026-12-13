import '../entities/enums.dart';
import '../entities/layering_recipe.dart';
import '../entities/perfume.dart';
import '../../l10n/note_translations.dart';

/// Immutable output produced by [LayeringEngine.evaluatePair].
class LayeringResult {
  const LayeringResult({
    required this.score,
    required this.basePerfume,
    required this.topPerfume,
    required this.recommendedBaseSprays,
    required this.recommendedTopSprays,
    required this.mergedTopNotes,
    required this.mergedHeartNotes,
    required this.mergedBaseNotes,
    required this.bridgeNotes,
    required this.applicationProtocolEn,
    required this.applicationProtocolAr,
    required this.rationaleEn,
    required this.rationaleAr,
    required this.weatherTag,
    required this.estimatedLongevityHours,
  });

  final int score;
  final Perfume basePerfume;
  final Perfume topPerfume;
  final int recommendedBaseSprays;
  final int recommendedTopSprays;
  final List<String> mergedTopNotes;
  final List<String> mergedHeartNotes;
  final List<String> mergedBaseNotes;
  final List<String> bridgeNotes;
  final String applicationProtocolEn;
  final String applicationProtocolAr;
  final String rationaleEn;
  final String rationaleAr;
  final String weatherTag;
  final int estimatedLongevityHours;

  String localizedProtocol(bool isArabic) =>
      isArabic ? applicationProtocolAr : applicationProtocolEn;

  String localizedRationale(bool isArabic) =>
      isArabic ? rationaleAr : rationaleEn;
}

/// Ranked single perfume recommendation for the Daily Scent & Weather Advisor.
class DailySingleRecommendation {
  const DailySingleRecommendation({
    required this.perfume,
    required this.matchScore,
    required this.recommendedSprays,
    required this.reasonEn,
    required this.reasonAr,
  });

  final Perfume perfume;
  final int matchScore;
  final int recommendedSprays;
  final String reasonEn;
  final String reasonAr;

  String localizedReason(bool isArabic) => isArabic ? reasonAr : reasonEn;
}

/// Ranked layering recommendation (from saved recipes or wardrobe auto-match).
class DailyLayeringRecommendation {
  const DailyLayeringRecommendation({
    required this.result,
    required this.occasionAdjustedScore,
    required this.isFromSavedRecipe,
    required this.reasonEn,
    required this.reasonAr,
    this.savedRecipe,
  });

  final LayeringResult result;
  final int occasionAdjustedScore;
  final bool isFromSavedRecipe;
  final String reasonEn;
  final String reasonAr;
  final LayeringRecipe? savedRecipe;

  String localizedReason(bool isArabic) => isArabic ? reasonAr : reasonEn;
}

/// Pure Dart deterministic olfactory compatibility & daily recommendation engine.
class LayeringEngine {
  const LayeringEngine();

  /// Curated olfactory complementary bridge note pairs (normalized lowercase).
  static const List<(String, String, String)> _complementaryBridges = [
    ('oud', 'rose', 'Oud × Rose'),
    ('oud', 'turkish rose', 'Oud × Turkish Rose'),
    ('cambodian oud', 'rose', 'Cambodian Oud × Rose'),
    ('cambodian oud', 'turkish rose', 'Cambodian Oud × Turkish Rose'),
    ('cambodian oud', 'taif rose', 'Cambodian Oud × Taif Rose'),
    ('oud', 'saffron', 'Saffron × Oud'),
    ('cambodian oud', 'saffron', 'Saffron × Oud'),
    ('oud', 'amber', 'Oud × Amber'),
    ('oud', 'vanilla', 'Oud × Vanilla'),
    ('oud', 'incense', 'Oud × Incense'),
    ('oud', 'white musk', 'Oud × White Musk'),
    ('oud', 'musk', 'Oud × Musk'),
    ('amber', 'vanilla', 'Amber × Vanilla'),
    ('ambergris', 'jasmine', 'Ambergris × Jasmine'),
    ('ambergris', 'bergamot', 'Ambergris × Bergamot'),
    ('ambergris', 'white musk', 'Ambergris × White Musk'),
    ('leather', 'raspberry', 'Leather × Raspberry'),
    ('leather', 'saffron', 'Leather × Saffron'),
    ('leather', 'rose', 'Leather × Rose'),
    ('leather', 'turkish rose', 'Leather × Turkish Rose'),
    ('leather', 'vanilla', 'Leather × Vanilla'),
    ('sandalwood', 'cardamom', 'Sandalwood × Cardamom'),
    ('sandalwood', 'rose', 'Sandalwood × Rose'),
    ('sandalwood', 'vanilla', 'Sandalwood × Vanilla'),
    ('sandalwood', 'white musk', 'Sandalwood × White Musk'),
    ('cinnamon', 'vanilla', 'Cinnamon × Vanilla'),
    ('cinnamon', 'tonka bean', 'Cinnamon × Tonka Bean'),
    ('tonka bean', 'lavender', 'Tonka Bean × Lavender'),
    ('tonka bean', 'bergamot', 'Tonka Bean × Bergamot'),
    ('bergamot', 'white musk', 'Bergamot × White Musk'),
    ('neroli', 'white musk', 'Neroli × White Musk'),
    ('orange blossom', 'white musk', 'Orange Blossom × White Musk'),
    ('orange blossom', 'amber', 'Orange Blossom × Amber'),
    ('cedarwood', 'vetiver', 'Cedarwood × Vetiver'),
    ('patchouli', 'rose', 'Patchouli × Rose'),
    ('patchouli', 'turkish rose', 'Patchouli × Turkish Rose'),
    ('patchouli', 'vanilla', 'Patchouli × Vanilla'),
    ('incense', 'amber', 'Incense × Amber'),
    ('olibanum', 'saffron', 'Olibanum × Saffron'),
    ('benzoin', 'vanilla', 'Benzoin × Vanilla'),
    ('praline', 'oud', 'Praline × Oud'),
  ];

  static const Set<String> _aquaticKeywords = {
    'sea salt',
    'aquatic notes',
    'marine',
    'ozone',
    'calone',
    'ocean',
  };

  static const Set<String> _smokyLeatherKeywords = {
    'leather',
    'suede',
    'smoke',
    'birch tar',
    'incense',
    'frankincense',
  };

  static const Set<String> _heavySweetKeywords = {
    'praline',
    'caramel',
    'dates',
    'honey',
    'cognac',
    'vanilla',
  };

  /// Evaluates any two [Perfume] bottles for deterministic layering harmony.
  LayeringResult evaluatePair(
    Perfume first,
    Perfume second, {
    required int tempC,
    required int humidityPct,
  }) {
    // STEP 1: Anchor vs. Lift Ordering
    final firstAnchorScore = _anchorScore(first);
    final secondAnchorScore = _anchorScore(second);

    final Perfume basePerfume;
    final Perfume topPerfume;
    if (firstAnchorScore >= secondAnchorScore) {
      basePerfume = first;
      topPerfume = second;
    } else {
      basePerfume = second;
      topPerfume = first;
    }

    // Start from a neutral craftsmanship baseline.
    double rawScore = 54.0;

    // Structural contrast bonus: a dense anchor paired with a brighter lift layer.
    final densityDelta =
        basePerfume.family.densityWeight - topPerfume.family.densityWeight;
    if (densityDelta >= 1.5 && densityDelta <= 4.0) {
      rawScore += 10.0;
    } else if (densityDelta >= 0.5) {
      rawScore += 6.0;
    }

    // Oil anchor bonus (classic Middle Eastern Attar + French spray layering).
    if (basePerfume.concentration == PerfumeConcentration.oil &&
        topPerfume.concentration != PerfumeConcentration.oil) {
      rawScore += 8.0;
    }

    // STEP 2: Bridge Notes Detection (up to +30 points)
    final bridgeEvaluation = _detectBridgeNotes(basePerfume, topPerfume);
    final bridgeNotes = bridgeEvaluation.$1;
    final bridgePoints = bridgeEvaluation.$2;
    rawScore += bridgePoints;

    // STEP 3: Weather Factor (tempC & humidityPct)
    final weatherAdjustment = _evaluateWeatherFactor(
      basePerfume: basePerfume,
      topPerfume: topPerfume,
      tempC: tempC,
      humidityPct: humidityPct,
    );
    rawScore += weatherAdjustment.$1;
    final weatherSummaryEn = weatherAdjustment.$2;
    final weatherSummaryAr = weatherAdjustment.$3;

    // STEP 4: Clash Detection
    final clashEvaluation = _detectClashes(basePerfume, topPerfume);
    rawScore -= clashEvaluation.$1;
    final clashNoteEn = clashEvaluation.$2;
    final clashNoteAr = clashEvaluation.$3;

    // Clamp final score to 0..100.
    final finalScore = rawScore.round().clamp(0, 100);

    // Spray ratio calculation tuned to concentration & climate.
    final sprays = _computeSprays(
      basePerfume: basePerfume,
      topPerfume: topPerfume,
      tempC: tempC,
    );
    final baseSprays = sprays.$1;
    final topSprays = sprays.$2;

    // Merge olfactory pyramid cleanly without duplicates.
    final mergedTop = _mergeUniqueNotes([
      ...topPerfume.topNotes,
      ...basePerfume.topNotes.take(2),
    ]);
    final mergedHeart = _mergeUniqueNotes([
      ...basePerfume.heartNotes,
      ...topPerfume.heartNotes,
    ]);
    final mergedBase = _mergeUniqueNotes([
      ...basePerfume.baseNotes,
      ...topPerfume.baseNotes,
    ]);

    final weatherTag = _buildWeatherTag(tempC, humidityPct);
    final longevity = _estimateLongevityHours(basePerfume, topPerfume, tempC);

    final protocolEn = _buildProtocolEn(
      basePerfume: basePerfume,
      topPerfume: topPerfume,
      baseSprays: baseSprays,
      topSprays: topSprays,
      tempC: tempC,
    );
    final protocolAr = _buildProtocolAr(
      basePerfume: basePerfume,
      topPerfume: topPerfume,
      baseSprays: baseSprays,
      topSprays: topSprays,
      tempC: tempC,
    );

    final rationaleEn = _buildRationaleEn(
      basePerfume: basePerfume,
      topPerfume: topPerfume,
      bridgeNotes: bridgeNotes,
      weatherSummaryEn: weatherSummaryEn,
      clashNoteEn: clashNoteEn,
    );
    final rationaleAr = _buildRationaleAr(
      basePerfume: basePerfume,
      topPerfume: topPerfume,
      bridgeNotes: bridgeNotes,
      weatherSummaryAr: weatherSummaryAr,
      clashNoteAr: clashNoteAr,
    );

    return LayeringResult(
      score: finalScore,
      basePerfume: basePerfume,
      topPerfume: topPerfume,
      recommendedBaseSprays: baseSprays,
      recommendedTopSprays: topSprays,
      mergedTopNotes: mergedTop,
      mergedHeartNotes: mergedHeart,
      mergedBaseNotes: mergedBase,
      bridgeNotes: bridgeNotes,
      applicationProtocolEn: protocolEn,
      applicationProtocolAr: protocolAr,
      rationaleEn: rationaleEn,
      rationaleAr: rationaleAr,
      weatherTag: weatherTag,
      estimatedLongevityHours: longevity,
    );
  }

  /// Scans all unique pairs in [wardrobe] and returns the highest-scoring pair.
  LayeringResult? findBestAutoMatch(
    List<Perfume> wardrobe, {
    required int tempC,
    required int humidityPct,
  }) {
    if (wardrobe.length < 2) return null;

    LayeringResult? best;
    for (int i = 0; i < wardrobe.length; i++) {
      for (int j = i + 1; j < wardrobe.length; j++) {
        final candidate = evaluatePair(
          wardrobe[i],
          wardrobe[j],
          tempC: tempC,
          humidityPct: humidityPct,
        );
        if (best == null || candidate.score > best.score) {
          best = candidate;
        }
      }
    }
    return best;
  }

  /// Ranks the top [limit] single perfumes for a given climate and occasion.
  List<DailySingleRecommendation> recommendDailySingles(
    List<Perfume> wardrobe, {
    required int tempC,
    required int humidityPct,
    required ScentOccasion occasion,
    int limit = 3,
  }) {
    final scored = <DailySingleRecommendation>[];
    final currentSeason = _seasonForTemperature(tempC);

    for (final perfume in wardrobe) {
      if (perfume.remainingMl <= 0.05) continue;

      double score = 58.0;

      // Season alignment
      if (perfume.idealSeasons
          .map((s) => s.toLowerCase())
          .contains(currentSeason.toLowerCase())) {
        score += 14.0;
      }

      // Climate compatibility
      if (tempC >= 32) {
        if (perfume.family.isFresh) {
          score += 18.0;
        } else if (perfume.family == OlfactoryFamily.woodyOud ||
            perfume.family == OlfactoryFamily.leather ||
            perfume.family == OlfactoryFamily.gourmand) {
          score -= 18.0;
        } else {
          score -= 6.0;
        }
        if (humidityPct >= 65 && perfume.concentration == PerfumeConcentration.extrait) {
          score -= 6.0;
        }
      } else if (tempC >= 24) {
        if (perfume.family.isFresh) {
          score += 11.0;
        } else if (perfume.family == OlfactoryFamily.spicy ||
            perfume.family == OlfactoryFamily.amberOriental) {
          score += 4.0;
        } else if (perfume.family == OlfactoryFamily.leather) {
          score -= 8.0;
        }
      } else if (tempC <= 16) {
        if (perfume.family.isHeavy) {
          score += 17.0;
        } else if (perfume.family == OlfactoryFamily.citrus) {
          score -= 10.0;
        }
      } else {
        score += 7.0;
      }

      // Occasion fit
      score += _occasionBonusForSingle(perfume, occasion);

      // Small favorite preference tie-breaker
      if (perfume.isFavorite) {
        score += 3.0;
      }

      final clamped = score.round().clamp(25, 99);
      final sprays = _singleSprayRecommendation(perfume, tempC, occasion);

      scored.add(
        DailySingleRecommendation(
          perfume: perfume,
          matchScore: clamped,
          recommendedSprays: sprays,
          reasonEn: _singleReasonEn(perfume, tempC, humidityPct, occasion),
          reasonAr: _singleReasonAr(perfume, tempC, humidityPct, occasion),
        ),
      );
    }

    scored.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    return scored.take(limit).toList(growable: false);
  }

  /// Ranks the top [limit] layering combos from saved recipes + wardrobe auto-matches.
  List<DailyLayeringRecommendation> recommendDailyLayerings(
    List<Perfume> wardrobe,
    List<LayeringRecipe> savedRecipes, {
    required int tempC,
    required int humidityPct,
    required ScentOccasion occasion,
    int limit = 2,
  }) {
    if (wardrobe.length < 2) return const [];

    final byId = <int, Perfume>{
      for (final p in wardrobe)
        if (p.id != null) p.id!: p,
    };

    final candidates = <DailyLayeringRecommendation>[];
    final seenPairs = <String>{};

    // 1. Evaluate saved user recipes first
    for (final recipe in savedRecipes) {
      final base = byId[recipe.basePerfumeId];
      final top = byId[recipe.topPerfumeId];
      if (base == null || top == null) continue;

      final pairKey = _canonicalPairKey(base, top);
      if (!seenPairs.add(pairKey)) continue;

      final live = evaluatePair(
        base,
        top,
        tempC: tempC,
        humidityPct: humidityPct,
      );
      final occasionDelta = _occasionBonusForPair(
        live.basePerfume,
        live.topPerfume,
        occasion,
      );
      final adjusted = (live.score + occasionDelta + (recipe.userRating >= 4 ? 3 : 0))
          .round()
          .clamp(0, 100);

      candidates.add(
        DailyLayeringRecommendation(
          result: live,
          occasionAdjustedScore: adjusted,
          isFromSavedRecipe: true,
          savedRecipe: recipe,
          reasonEn:
              'Saved recipe refined for ${occasion.labelEn.toLowerCase()} at $tempC°C (${live.bridgeNotes.isNotEmpty ? 'bridged by ${live.bridgeNotes.first}' : 'balanced anchor-lift structure'}).',
          reasonAr:
              'توليفة محفوظة ملائمة لمناسبة ${occasion.labelAr} عند $tempC°م (${live.bridgeNotes.isNotEmpty ? 'تربطها نوتة ${NoteTranslations.localize(live.bridgeNotes.first, true)}' : 'بتوازن دقيق بين الأساس والطبقة العليا'}).',
        ),
      );
    }

    // 2. Evaluate all wardrobe pairs to ensure the best climate matches appear
    for (int i = 0; i < wardrobe.length; i++) {
      for (int j = i + 1; j < wardrobe.length; j++) {
        final a = wardrobe[i];
        final b = wardrobe[j];
        if (a.remainingMl <= 0.05 || b.remainingMl <= 0.05) continue;

        final pairKey = _canonicalPairKey(a, b);
        if (!seenPairs.add(pairKey)) continue;

        final live = evaluatePair(
          a,
          b,
          tempC: tempC,
          humidityPct: humidityPct,
        );
        final occasionDelta = _occasionBonusForPair(
          live.basePerfume,
          live.topPerfume,
          occasion,
        );
        final adjusted = (live.score + occasionDelta).round().clamp(0, 100);

        candidates.add(
          DailyLayeringRecommendation(
            result: live,
            occasionAdjustedScore: adjusted,
            isFromSavedRecipe: false,
            reasonEn:
                'Tailored for ${occasion.labelEn.toLowerCase()} at $tempC°C: ${live.basePerfume.nameEn} anchors while ${live.topPerfume.nameEn} projects cleanly.',
            reasonAr:
                'مقترح مثالي لمناسبة ${occasion.labelAr} عند $tempC°م: ${live.basePerfume.nameAr} يثبّت القاعدة بينما يضفي ${live.topPerfume.nameAr} إشراقاً متوازناً.',
          ),
        );
      }
    }

    candidates.sort(
      (a, b) => b.occasionAdjustedScore.compareTo(a.occasionAdjustedScore),
    );
    return candidates.take(limit).toList(growable: false);
  }

  /// Step 1 helper: Weighted Anchor Score combining concentration (60%) & family density (40%).
  double _anchorScore(Perfume perfume) {
    return (perfume.concentration.anchorWeight * 1.6) +
        (perfume.family.densityWeight * 1.1);
  }

  /// Step 2 helper: Finds shared & complementary bridge notes across Heart/Base layers (max +30).
  (List<String>, double) _detectBridgeNotes(Perfume base, Perfume top) {
    final baseCore = <String>[...base.heartNotes, ...base.baseNotes];
    final topCore = <String>[...top.heartNotes, ...top.baseNotes];

    final baseAllLower = baseCore.map((n) => n.trim().toLowerCase()).toSet();
    final topAllLower = topCore.map((n) => n.trim().toLowerCase()).toSet();

    final foundBridges = <String>[];
    final seenLower = <String>{};
    double points = 0.0;

    // 1. Exact shared notes across Heart/Base (+11 each)
    for (final note in baseCore) {
      final lower = note.trim().toLowerCase();
      if (topAllLower.contains(lower) && seenLower.add(lower)) {
        foundBridges.add(note.trim());
        points += 11.0;
      }
    }

    // 2. Complementary olfactory bridges across Heart/Base (+8 each)
    // Also check top notes lightly when no core match exists
    final baseExtended = base.allNotes.map((n) => n.trim().toLowerCase()).toSet();
    final topExtended = top.allNotes.map((n) => n.trim().toLowerCase()).toSet();

    for (final pair in _complementaryBridges) {
      final a = pair.$1;
      final b = pair.$2;
      final inCore = (baseAllLower.contains(a) && topAllLower.contains(b)) ||
          (baseAllLower.contains(b) && topAllLower.contains(a));
      final inExtended =
          (baseExtended.contains(a) && topExtended.contains(b)) ||
              (baseExtended.contains(b) && topExtended.contains(a));

      if (inCore || inExtended) {
        final primaryBridge = _displayNameForNote(base, top, a) ??
            _displayNameForNote(base, top, b);
        if (primaryBridge != null &&
            seenLower.add(primaryBridge.toLowerCase())) {
          foundBridges.add(primaryBridge);
          points += inCore ? 8.0 : 5.0;
        }
      }
      if (points >= 30.0) break;
    }

    return (foundBridges.take(5).toList(growable: false), points.clamp(0.0, 30.0));
  }

  String? _displayNameForNote(Perfume a, Perfume b, String lowerKey) {
    for (final note in [...a.allNotes, ...b.allNotes]) {
      if (note.trim().toLowerCase() == lowerKey) {
        return note.trim();
      }
    }
    return null;
  }

  /// Step 3 helper: Evaluates heat & humidity compatibility.
  (double, String, String) _evaluateWeatherFactor({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required int tempC,
    required int humidityPct,
  }) {
    double delta = 0.0;
    final families = {basePerfume.family, topPerfume.family};
    final doubleOud = basePerfume.family == OlfactoryFamily.woodyOud &&
        topPerfume.family == OlfactoryFamily.woodyOud;
    final gourmandLeather = families.contains(OlfactoryFamily.gourmand) &&
        families.contains(OlfactoryFamily.leather);
    final hasFreshLift = topPerfume.family == OlfactoryFamily.citrus ||
        topPerfume.family == OlfactoryFamily.aromatic ||
        topPerfume.family == OlfactoryFamily.floral;

    if (tempC >= 32) {
      if (doubleOud) {
        delta -= 22.0;
        return (
          delta,
          'Double woody oud is overly dense at $tempC°C and may overwhelm in high heat.',
          'دمج عطرين من العود الثقيل عند $tempC°م يثقل الأثر العطري في الحر الشديد.',
        );
      }
      if (gourmandLeather) {
        delta -= 24.0;
        return (
          delta,
          'Heavy gourmand and leather layering turns cloying above 32°C.',
          'دمج الجورماند الثقيل مع الجلد يصبح خانقاً عند درجات حرارة 32°م فأكثر.',
        );
      }
      if (basePerfume.family.isHeavy && topPerfume.family.isHeavy) {
        delta -= 14.0;
      }
      if (hasFreshLift) {
        delta += 14.0;
        if (humidityPct >= 65) {
          delta += 3.0;
        }
        return (
          delta,
          'Bright ${topPerfume.family.labelEn.toLowerCase()} lift keeps the blend airy at $tempC°C ($humidityPct% humidity).',
          'طبقة ${topPerfume.family.labelAr} المنعشة تمنح التوليفة خفةً وتوازناً عند $tempC°م (رطوبة $humidityPct%).',
        );
      }
      return (
        delta,
        'Warm weather ($tempC°C) calls for restrained sprays to prevent density buildup.',
        'الأجواء الحارة ($tempC°م) تتطلب تقليل عدد الرشات للحفاظ على نقاء الرائحة.',
      );
    }

    if (tempC >= 25) {
      if (hasFreshLift) {
        delta += 10.0;
        return (
          delta,
          'Balanced warm-day lift from ${topPerfume.nameEn} keeps sillage crisp.',
          'إشراقة ${topPerfume.nameAr} تضبط الفوحان بشكل متزن للأجواء الدافئة.',
        );
      }
      if (doubleOud || gourmandLeather) {
        delta -= 8.0;
      }
      return (
        delta,
        'Moderate warmth ($tempC°C) supports controlled layering on pulse points.',
        'الدفء المعتدل ($tempC°م) يناسب الدمج المتوازن على نقاط النبض.',
      );
    }

    if (tempC <= 18) {
      if (basePerfume.family.isHeavy) {
        delta += 12.0;
        if (topPerfume.family == OlfactoryFamily.spicy ||
            topPerfume.family == OlfactoryFamily.amberOriental ||
            topPerfume.family == OlfactoryFamily.gourmand ||
            topPerfume.family == OlfactoryFamily.floral) {
          delta += 5.0;
        }
        return (
          delta,
          'Cool air ($tempC°C) unlocks the plush warmth and sillage of ${basePerfume.nameEn}.',
          'الطقس البارد ($tempC°م) يبرز فخامة وعمق ${basePerfume.nameAr} ويزيد من ثبات التوليفة.',
        );
      }
      if (basePerfume.family == OlfactoryFamily.citrus &&
          topPerfume.family == OlfactoryFamily.citrus) {
        delta -= 8.0;
      }
    }

    // Mild ideal weather (19..24°C)
    delta += 7.0;
    return (
      delta,
      'Mild climate ($tempC°C, $humidityPct% humidity) lets both layers unfold seamlessly.',
      'المناخ المعتدل ($tempC°م، رطوبة $humidityPct%) يسمح بتدرّج الطبقتين بسلاسة مثالية.',
    );
  }

  /// Step 4 helper: Detects clashing accords and computes penalty points.
  (double, String?, String?) _detectClashes(Perfume base, Perfume top) {
    // Identical perfume check
    if (base.id != null && top.id != null && base.id == top.id) {
      return (
        30.0,
        'Selecting the same bottle twice adds volume rather than olfactory contrast.',
        'اختيار نفس العطر مرتين يزيد الكثافة فقط دون خلق تباين عطري جديد.',
      );
    }

    double penalty = 0.0;
    final baseNotes = base.allNotes.map((n) => n.toLowerCase()).toSet();
    final topNotes = top.allNotes.map((n) => n.toLowerCase()).toSet();

    final baseHasAquatic = baseNotes.any(_aquaticKeywords.contains);
    final topHasAquatic = topNotes.any(_aquaticKeywords.contains);
    final baseHasSmokyLeather = baseNotes.any(_smokyLeatherKeywords.contains) ||
        base.family == OlfactoryFamily.leather;
    final topHasSmokyLeather = topNotes.any(_smokyLeatherKeywords.contains) ||
        top.family == OlfactoryFamily.leather;

    // Sharp aquatic/marine + heavy smoky leather clash
    if ((baseHasAquatic && topHasSmokyLeather) ||
        (topHasAquatic && baseHasSmokyLeather)) {
      penalty += 24.0;
      return (
        penalty,
        'Clash warning: crisp marine/aquatic facets conflict with heavy smoky leather.',
        'تحذير تعارض: النفحات البحرية المنعشة تتصادم مع الجلد المدخن الثقيل.',
      );
    }

    // Double overly sweet gourmand clash
    final baseSweetCount = baseNotes.where(_heavySweetKeywords.contains).length;
    final topSweetCount = topNotes.where(_heavySweetKeywords.contains).length;
    if (base.family == OlfactoryFamily.gourmand &&
        top.family == OlfactoryFamily.gourmand) {
      penalty += 20.0;
      return (
        penalty,
        'Clash warning: stacking two rich gourmands creates an overly syrupy sweetness.',
        'تحذير تعارض: دمج عطرين من عائلة الجورماند يخلق حلاوة مفرطة تطغى على التفاصيل.',
      );
    }
    if (baseSweetCount >= 2 && topSweetCount >= 2) {
      penalty += 12.0;
    }

    // Double smoky leather clash
    if (base.family == OlfactoryFamily.leather &&
        top.family == OlfactoryFamily.leather) {
      penalty += 14.0;
      return (
        penalty,
        'Caution: dual leather profiles compete for dominance rather than adding lift.',
        'تنبيه: عطران جلديان يتنافسان على نفس المساحة العطرية دون طبقة علوية مشرقة.',
      );
    }

    return (penalty, null, null);
  }

  (int, int) _computeSprays({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required int tempC,
  }) {
    int baseSprays = switch (basePerfume.concentration) {
      PerfumeConcentration.oil => 1,
      PerfumeConcentration.extrait => 1,
      PerfumeConcentration.parfum => 2,
      PerfumeConcentration.edp => 2,
      PerfumeConcentration.edt => 3,
    };

    int topSprays = switch (topPerfume.concentration) {
      PerfumeConcentration.oil => 1,
      PerfumeConcentration.extrait => 2,
      PerfumeConcentration.parfum => 2,
      PerfumeConcentration.edp => 3,
      PerfumeConcentration.edt => 4,
    };

    if (tempC >= 34) {
      baseSprays = (baseSprays - 1).clamp(1, 2);
      topSprays = (topSprays - 1).clamp(1, 3);
    } else if (tempC <= 14) {
      topSprays = (topSprays + 1).clamp(1, 4);
    }

    return (baseSprays, topSprays);
  }

  List<String> _mergeUniqueNotes(List<String> notes) {
    final result = <String>[];
    final seen = <String>{};
    for (final note in notes) {
      final clean = note.trim();
      if (clean.isEmpty) continue;
      if (seen.add(clean.toLowerCase())) {
        result.add(clean);
      }
    }
    return result;
  }

  String _buildWeatherTag(int tempC, int humidityPct) {
    if (tempC >= 32 && humidityPct >= 60) return 'Hot & Humid ($tempC°C)';
    if (tempC >= 32) return 'Dry Heat ($tempC°C)';
    if (tempC >= 24) return 'Warm ($tempC°C)';
    if (tempC <= 15) return 'Cool ($tempC°C)';
    return 'Mild ($tempC°C)';
  }

  int _estimateLongevityHours(Perfume base, Perfume top, int tempC) {
    double hours = 5.0 +
        (base.concentration.anchorWeight * 1.4) +
        (top.concentration.anchorWeight * 0.5);
    if (base.family.isHeavy) hours += 1.5;
    if (tempC >= 35) hours -= 1.5;
    if (tempC <= 16) hours += 1.0;
    return hours.round().clamp(4, 16);
  }

  String _buildProtocolEn({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required int baseSprays,
    required int topSprays,
    required int tempC,
  }) {
    final baseUnit = basePerfume.concentration.isOil
        ? (baseSprays == 1 ? 'dab' : 'dabs')
        : (baseSprays == 1 ? 'spray' : 'sprays');
    final topUnit = topPerfume.concentration.isOil
        ? (topSprays == 1 ? 'dab' : 'dabs')
        : (topSprays == 1 ? 'spray' : 'sprays');
    final placement = tempC >= 32
        ? 'chest and back of neck (avoiding direct sun on exposed skin)'
        : 'inner wrists, neck, and collarbones';
    return '1. Apply $baseSprays $baseUnit of ${basePerfume.nameEn} (${basePerfume.concentration.shortEn}) first as your anchor on moisturized $placement.\n'
        '2. Wait 60 seconds without rubbing so the base molecules settle.\n'
        '3. Mist $topSprays $topUnit of ${topPerfume.nameEn} (${topPerfume.concentration.shortEn}) slightly above or adjacent to create an airy sillage veil.';
  }

  String _buildProtocolAr({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required int baseSprays,
    required int topSprays,
    required int tempC,
  }) {
    final baseAction = basePerfume.concentration.isOil
        ? 'ضع $baseSprays مسحة من دهن'
        : 'رشّ $baseSprays رشات من';
    final topAction = topPerfume.concentration.isOil
        ? 'ضع $topSprays مسحة خفيفة من'
        : 'رشّ $topSprays رشات من';
    final placement = tempC >= 32
        ? 'الصدر وخلف الرقبة بعيداً عن الشمس المباشرة'
        : 'نقاط النبض (المعصمين والرقبة والترقوة)';
    return '١. ابدأ أولاً بالأساس: $baseAction ${basePerfume.nameAr} (${basePerfume.concentration.shortAr}) على بشرة مرطبة في $placement.\n'
        '٢. انتظر 60 ثانية دون فرك حتى تستقر جزيئات القاعدة تماماً.\n'
        '٣. أضف الطبقة الثانية: $topAction ${topPerfume.nameAr} (${topPerfume.concentration.shortAr}) فوقها أو بجوارها لصنع هالة فوحان متناغمة.';
  }

  String _buildRationaleEn({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required List<String> bridgeNotes,
    required String weatherSummaryEn,
    String? clashNoteEn,
  }) {
    final bridgeSentence = bridgeNotes.isNotEmpty
        ? 'Shared & complementary bridges (${bridgeNotes.join(', ')}) seamlessly knit ${basePerfume.nameEn} and ${topPerfume.nameEn}. '
        : '${basePerfume.nameEn} anchors the structure while ${topPerfume.nameEn} introduces fresh top-end contrast. ';
    final clashPart = clashNoteEn != null ? ' $clashNoteEn' : '';
    return '$bridgeSentence$weatherSummaryEn$clashPart';
  }

  String _buildRationaleAr({
    required Perfume basePerfume,
    required Perfume topPerfume,
    required List<String> bridgeNotes,
    required String weatherSummaryAr,
    String? clashNoteAr,
  }) {
    final localizedBridges =
        bridgeNotes.map((n) => NoteTranslations.localize(n, true)).join('، ');
    final bridgeSentence = bridgeNotes.isNotEmpty
        ? 'نوتات الجسر ($localizedBridges) تصنع رابطاً متناغماً بين ${basePerfume.nameAr} و${topPerfume.nameAr}. '
        : 'يركّز ${basePerfume.nameAr} القاعدة بينما يمنح ${topPerfume.nameAr} تبايناً وإشراقاً في الافتتاحية. ';
    final clashPart = clashNoteAr != null ? ' $clashNoteAr' : '';
    return '$bridgeSentence$weatherSummaryAr$clashPart';
  }

  double _occasionBonusForSingle(Perfume perfume, ScentOccasion occasion) {
    return switch (occasion) {
      ScentOccasion.work => switch (perfume.family) {
          OlfactoryFamily.citrus || OlfactoryFamily.aromatic => 14.0,
          OlfactoryFamily.floral => 9.0,
          OlfactoryFamily.woodyOud =>
            perfume.concentration == PerfumeConcentration.oil ? -8.0 : 4.0,
          OlfactoryFamily.gourmand || OlfactoryFamily.leather => -9.0,
          _ => 2.0,
        },
      ScentOccasion.evening => switch (perfume.family) {
          OlfactoryFamily.amberOriental ||
          OlfactoryFamily.gourmand ||
          OlfactoryFamily.leather ||
          OlfactoryFamily.woodyOud =>
            14.0,
          OlfactoryFamily.spicy => 10.0,
          OlfactoryFamily.citrus => -8.0,
          _ => 4.0,
        },
      ScentOccasion.formal => switch (perfume.family) {
          OlfactoryFamily.woodyOud ||
          OlfactoryFamily.leather ||
          OlfactoryFamily.floral ||
          OlfactoryFamily.amberOriental =>
            13.0,
          OlfactoryFamily.spicy => 9.0,
          OlfactoryFamily.citrus => 3.0,
          _ => 5.0,
        },
      ScentOccasion.summerDay => switch (perfume.family) {
          OlfactoryFamily.citrus => 18.0,
          OlfactoryFamily.aromatic || OlfactoryFamily.floral => 12.0,
          OlfactoryFamily.gourmand || OlfactoryFamily.leather => -16.0,
          OlfactoryFamily.woodyOud => -10.0,
          _ => -5.0,
        },
    };
  }

  double _occasionBonusForPair(
    Perfume base,
    Perfume top,
    ScentOccasion occasion,
  ) {
    final baseBonus = _occasionBonusForSingle(base, occasion);
    final topBonus = _occasionBonusForSingle(top, occasion);
    return ((baseBonus + topBonus) * 0.4).clamp(-14.0, 12.0);
  }

  String _seasonForTemperature(int tempC) {
    if (tempC >= 30) return 'Summer';
    if (tempC >= 20) return 'Spring';
    if (tempC >= 13) return 'Autumn';
    return 'Winter';
  }

  int _singleSprayRecommendation(
    Perfume perfume,
    int tempC,
    ScentOccasion occasion,
  ) {
    int sprays = switch (perfume.concentration) {
      PerfumeConcentration.oil => 2,
      PerfumeConcentration.extrait => 2,
      PerfumeConcentration.parfum => 3,
      PerfumeConcentration.edp => 4,
      PerfumeConcentration.edt => 5,
    };
    if (occasion == ScentOccasion.work) sprays = (sprays - 1).clamp(1, 4);
    if (tempC >= 34 && perfume.family.isHeavy) {
      sprays = (sprays - 1).clamp(1, 3);
    }
    return sprays;
  }

  String _singleReasonEn(
    Perfume perfume,
    int tempC,
    int humidityPct,
    ScentOccasion occasion,
  ) {
    final topHighlight = perfume.topNotes.isNotEmpty ? perfume.topNotes.first : '';
    final baseHighlight =
        perfume.baseNotes.isNotEmpty ? perfume.baseNotes.first : '';
    return '${perfume.family.labelEn} signature ideal for ${occasion.labelEn.toLowerCase()} at $tempC°C ($humidityPct% RH) — $topHighlight lifts gracefully over $baseHighlight.';
  }

  String _singleReasonAr(
    Perfume perfume,
    int tempC,
    int humidityPct,
    ScentOccasion occasion,
  ) {
    final topHighlight = perfume.topNotes.isNotEmpty
        ? NoteTranslations.localize(perfume.topNotes.first, true)
        : '';
    final baseHighlight = perfume.baseNotes.isNotEmpty
        ? NoteTranslations.localize(perfume.baseNotes.first, true)
        : '';
    return 'طابع ${perfume.family.labelAr} متناغم لمناسبة ${occasion.labelAr} عند $tempC°م (رطوبة $humidityPct%) — افتتاحية $topHighlight تنسجم برقي فوق قاعدة $baseHighlight.';
  }

  String _canonicalPairKey(Perfume a, Perfume b) {
    final firstKey = a.id?.toString() ?? a.nameEn;
    final secondKey = b.id?.toString() ?? b.nameEn;
    return firstKey.compareTo(secondKey) <= 0
        ? '$firstKey|$secondKey'
        : '$secondKey|$firstKey';
  }
}
