import '../../data/services/gulf_niche_catalog_service.dart';
import '../entities/enums.dart';
import '../entities/perfume.dart';

/// Actionable financial & olfactory verdict before purchasing a fragrance.
enum PurchaseVerdict {
  skipDuplicate,
  sampleFirst,
  smartAddition,
}

/// Represents how closely an owned wardrobe bottle overlaps with a candidate fragrance.
class WardrobeOverlapMatch {
  const WardrobeOverlapMatch({
    required this.ownedPerfume,
    required this.similarityPercent,
    required this.sharedNotes,
    required this.sameFamily,
    required this.sameBrand,
    required this.isExactBottle,
  });

  final Perfume ownedPerfume;
  final int similarityPercent;
  final List<String> sharedNotes;
  final bool sameFamily;
  final bool sameBrand;
  final bool isExactBottle;
}

/// High-diversity catalog suggestion that expands the user's wardrobe without duplication.
class DiverseAlternative {
  const DiverseAlternative({
    required this.fragrance,
    required this.diversityScore,
    required this.reasonAr,
    required this.reasonEn,
  });

  final CatalogFragrance fragrance;
  final int diversityScore;
  final String reasonAr;
  final String reasonEn;
}

/// Complete Smart Wallet Protection evaluation report for a candidate bottle.
class WalletCheckReport {
  const WalletCheckReport({
    required this.candidate,
    required this.verdict,
    required this.maxSimilarityPercent,
    required this.closestOwned,
    required this.diverseAlternatives,
    required this.headlineAr,
    required this.headlineEn,
    required this.adviceAr,
    required this.adviceEn,
    required this.closestIsLowStockReplacement,
  });

  final CatalogFragrance candidate;
  final PurchaseVerdict verdict;
  final int maxSimilarityPercent;
  final List<WardrobeOverlapMatch> closestOwned;
  final List<DiverseAlternative> diverseAlternatives;
  final String headlineAr;
  final String headlineEn;
  final String adviceAr;
  final String adviceEn;
  final bool closestIsLowStockReplacement;
}

/// Deterministic offline engine powering ATRA's Value #1:
/// Smart Wallet Protection ("هل أشتريه؟" — Prevent redundant fragrance purchases).
class WalletGuardEngine {
  WalletGuardEngine._();

  /// Maps catalog family hints into ATRA's strict [OlfactoryFamily] enum.
  static OlfactoryFamily mapFamilyHint(String hint) {
    switch (hint.trim().toLowerCase()) {
      case 'woody_oud':
        return OlfactoryFamily.woodyOud;
      case 'amber_spicy':
        return OlfactoryFamily.amberOriental;
      case 'floral_musk':
        return OlfactoryFamily.floral;
      case 'fresh_citrus':
        return OlfactoryFamily.citrus;
      case 'spicy':
        return OlfactoryFamily.spicy;
      case 'aromatic':
        return OlfactoryFamily.aromatic;
      case 'leather':
        return OlfactoryFamily.leather;
      case 'gourmand':
        return OlfactoryFamily.gourmand;
      default:
        return OlfactoryFamily.fromCode(hint);
    }
  }

  /// Canonicalizes fragrance notes so variants like "Turkish Rose" and "Damask Rose"
  /// or "Indian Oud" and "Aged Oud" match accurately.
  static String canonicalNote(String raw) {
    final n = raw.trim().toLowerCase();
    if (n.contains('oud') || n.contains('agarwood') || n.contains('عود')) {
      return 'Oud';
    }
    if (n.contains('rose') || n.contains('ورد')) return 'Rose';
    if (n.contains('musk') || n.contains('مسك')) return 'Musk';
    if (n.contains('ambergris') || n.contains('amber') || n.contains('عنبر')) {
      return 'Amber';
    }
    if (n.contains('vanilla') || n.contains('فانيليا')) return 'Vanilla';
    if (n.contains('bergamot') || n.contains('برغموت')) return 'Bergamot';
    if (n.contains('saffron') || n.contains('زعفران')) return 'Saffron';
    if (n.contains('tobacco') || n.contains('تبغ') || n.contains('توباكو')) {
      return 'Tobacco';
    }
    if (n.contains('leather') || n.contains('suede') || n.contains('جلد')) {
      return 'Leather';
    }
    if (n.contains('incense') ||
        n.contains('olibanum') ||
        n.contains('frankincense') ||
        n.contains('لبان') ||
        n.contains('بخور')) {
      return 'Incense';
    }
    if (n.contains('cardamom') || n.contains('هيل')) return 'Cardamom';
    if (n.contains('sandalwood') || n.contains('صندل')) return 'Sandalwood';
    if (n.contains('cedar') || n.contains('أرز')) return 'Cedarwood';
    if (n.contains('patchouli') || n.contains('باتشولي')) return 'Patchouli';
    if (n.contains('vetiver') || n.contains('فيتيفر')) return 'Vetiver';
    if (n.contains('jasmine') || n.contains('ياسمين')) return 'Jasmine';
    if (n.contains('iris') || n.contains('orris') || n.contains('سوسن')) {
      return 'Iris';
    }
    if (n.contains('tonka') || n.contains('تونكا')) return 'Tonka Bean';
    if (n.contains('cinnamon') || n.contains('قرفة')) return 'Cinnamon';
    if (n.contains('pepper') || n.contains('فلفل')) return 'Pepper';
    if (n.contains('lavender') || n.contains('خزامى') || n.contains('لافندر')) {
      return 'Lavender';
    }
    if (n.contains('lemon') || n.contains('orange') || n.contains('mandarin') || n.contains('grapefruit') || n.contains('tangerine')) {
      return 'Citrus';
    }
    if (n.contains('pineapple') || n.contains('apple') || n.contains('pear') || n.contains('peach') || n.contains('lychee') || n.contains('berry') || n.contains('berries') || n.contains('raspberry')) {
      return 'Fruity';
    }
    if (n.contains('praline') || n.contains('caramel') || n.contains('honey') || n.contains('chocolate') || n.contains('dates')) {
      return 'Gourmand Sweet';
    }
    if (n.contains('coffee') || n.contains('قهوة')) return 'Coffee';
    if (n.contains('cashmer')) return 'Cashmeran';
    if (n.contains('moss')) return 'Oakmoss';
    return raw.trim();
  }

  /// Evaluates a candidate fragrance against the user's complete offline wardrobe.
  static WalletCheckReport evaluate({
    required CatalogFragrance candidate,
    required List<Perfume> wardrobe,
  }) {
    if (wardrobe.isEmpty) {
      return WalletCheckReport(
        candidate: candidate,
        verdict: PurchaseVerdict.smartAddition,
        maxSimilarityPercent: 0,
        closestOwned: const [],
        diverseAlternatives: const [],
        headlineAr: 'إضافة تأسيسية ممتازة لخزانتك',
        headlineEn: 'Great Founding Addition',
        adviceAr:
            'خزانتك فارغة حالياً؛ هذا العطر سيكون نقطة بداية قوية دون أي تكرار.',
        adviceEn:
            'Your wardrobe is empty; this bottle is a clean starting point with zero overlap.',
        closestIsLowStockReplacement: false,
      );
    }

    final overlaps = wardrobe
        .map((owned) => _computeOverlap(candidate, owned))
        .toList(growable: false)
      ..sort((a, b) => b.similarityPercent.compareTo(a.similarityPercent));

    final topMatches = overlaps.take(3).toList(growable: false);
    final top = topMatches.first;
    final maxSim = top.similarityPercent;
    final lowStockReplacement =
        top.ownedPerfume.isLowStock && maxSim >= 65;

    final PurchaseVerdict verdict;
    final String headlineAr;
    final String headlineEn;
    final String adviceAr;
    final String adviceEn;

    if (top.isExactBottle) {
      verdict = lowStockReplacement
          ? PurchaseVerdict.sampleFirst
          : PurchaseVerdict.skipDuplicate;
      headlineAr = lowStockReplacement
          ? 'تملكه فعلاً لكنه شارف على النفاد (${top.ownedPerfume.remainingPercent}%)'
          : 'توقف! هذا العطر موجود بالفعل في خزانتك';
      headlineEn = lowStockReplacement
          ? 'Already Owned — Low Stock Replacement (${top.ownedPerfume.remainingPercent}%)'
          : 'Hold On! You Already Own This Bottle';
      adviceAr = lowStockReplacement
          ? 'تملك «${top.ownedPerfume.nameAr}» ولم يتبقَّ منه سوى ${top.ownedPerfume.remainingMl.toStringAsFixed(0)} مل؛ شراؤه الآن يُعد تجديداً منطقياً لخزانتك.'
          : 'تملك بالفعل «${top.ownedPerfume.nameAr}» بنسبة متبقية ${top.ownedPerfume.remainingPercent}% (${top.ownedPerfume.remainingMl.toStringAsFixed(0)} مل). وفّر مالك أو اختر خطاً عطرياً مختلفاً من البدائل الذكية أدناه.';
      adviceEn = lowStockReplacement
          ? 'You already own "${top.ownedPerfume.nameEn}", with only ${top.ownedPerfume.remainingMl.toStringAsFixed(0)} ml left — buying now is a justified restock.'
          : 'You already have "${top.ownedPerfume.nameEn}" at ${top.ownedPerfume.remainingPercent}% full (${top.ownedPerfume.remainingMl.toStringAsFixed(0)} ml). Save your money or inspect diverse alternatives below.';
    } else if (maxSim >= 70) {
      verdict = lowStockReplacement
          ? PurchaseVerdict.sampleFirst
          : PurchaseVerdict.skipDuplicate;
      headlineAr = lowStockReplacement
          ? 'تشابه عالٍ ($maxSim%) — بديل مناسب لقرب نفاد عطر خزانتك'
          : 'لا تدفع ريالاً في عطر تملك شبيهه ($maxSim% تشابه)';
      headlineEn = lowStockReplacement
          ? 'High Overlap ($maxSim%) — Viable Replacement for Low Bottle'
          : 'Skip It — Strong Overlap ($maxSim% Similarity)';
      adviceAr = lowStockReplacement
          ? 'يتشابه بقوة مع «${top.ownedPerfume.nameAr}» الذي انخفض مخزونه إلى ${top.ownedPerfume.remainingPercent}%؛ يمكنك اعتماده كبديل مجدد أو تجربة عينة أولاً.'
          : 'يشترك في نفس البصمة العطرية مع «${top.ownedPerfume.nameAr}» المتوفر لديك بنسبة ${top.ownedPerfume.remainingPercent}%. الشراء الآن يكرر خزانتك ولا يضيف تنوعاً حقيقياً.';
      adviceEn = lowStockReplacement
          ? 'Shares heavy DNA with "${top.ownedPerfume.nameEn}", which is down to ${top.ownedPerfume.remainingPercent}%. Consider it as a replacement or sample first.'
          : 'Closely mirrors "${top.ownedPerfume.nameEn}" (${top.ownedPerfume.remainingPercent}% remaining in your wardrobe). Buying it creates redundancy instead of variety.';
    } else if (maxSim >= 45) {
      verdict = PurchaseVerdict.sampleFirst;
      headlineAr = 'تقاطع ملحوظ ($maxSim%) — جرّب عينة قبل الشراء';
      headlineEn = 'Moderate Overlap ($maxSim%) — Sample First';
      adviceAr =
          'يتقاطع مع «${top.ownedPerfume.nameAr}» في عدة نوتات رئيسية. يُفضّل طلب تقسيمة (2 مل أو 5 مل) وتجربته في أجوائك قبل دفع سعر الزجاجة الكاملة.';
      adviceEn =
          'Overlaps noticeably with "${top.ownedPerfume.nameEn}". Request a 2ml or 5ml decant and test its performance before committing to a full bottle.';
    } else {
      verdict = PurchaseVerdict.smartAddition;
      headlineAr = 'شراء ذكي — إضافة جديدة غير مكررة ($maxSim% تشابه)';
      headlineEn = 'Smart Buy — Genuine Wardrobe Diversity ($maxSim% Overlap)';
      adviceAr =
          'يضيف بُعداً جديداً ومستقلاً عن زجاجات خزانتك الحالية (أقرب عطر لديك لا يتجاوز $maxSim% تشابه)، ويوسّع خياراتك في الدمج والمناسبات.';
      adviceEn =
          'Adds a genuinely distinct scent profile to your wardrobe (closest owned bottle is only $maxSim% similar), expanding both daily wear and layering options.';
    }

    final alternatives = _findDiverseAlternatives(
      candidate: candidate,
      wardrobe: wardrobe,
    );

    return WalletCheckReport(
      candidate: candidate,
      verdict: verdict,
      maxSimilarityPercent: maxSim,
      closestOwned: topMatches,
      diverseAlternatives: alternatives,
      headlineAr: headlineAr,
      headlineEn: headlineEn,
      adviceAr: adviceAr,
      adviceEn: adviceEn,
      closestIsLowStockReplacement: lowStockReplacement,
    );
  }

  static WardrobeOverlapMatch _computeOverlap(
    CatalogFragrance candidate,
    Perfume owned,
  ) {
    final candNameEn = GulfNicheCatalogService.normalize(candidate.nameEn);
    final candNameAr = GulfNicheCatalogService.normalize(candidate.nameAr);
    final ownedNameEn = GulfNicheCatalogService.normalize(owned.nameEn);
    final ownedNameAr = GulfNicheCatalogService.normalize(owned.nameAr);

    final candBrandEn = GulfNicheCatalogService.normalize(candidate.brandEn);
    final ownedBrandEn = GulfNicheCatalogService.normalize(owned.brandEn);
    final candBrandAr = GulfNicheCatalogService.normalize(candidate.brandAr);
    final ownedBrandAr = GulfNicheCatalogService.normalize(owned.brandAr);

    final sameBrand = (candBrandEn.length >= 3 &&
            (candBrandEn == ownedBrandEn ||
                candBrandEn.contains(ownedBrandEn) ||
                ownedBrandEn.contains(candBrandEn))) ||
        (candBrandAr.length >= 3 &&
            (candBrandAr == ownedBrandAr ||
                candBrandAr.contains(ownedBrandAr) ||
                ownedBrandAr.contains(candBrandAr)));

    final exactEn = candNameEn.length >= 3 &&
        (candNameEn == ownedNameEn ||
            (sameBrand &&
                (candNameEn.contains(ownedNameEn) ||
                    ownedNameEn.contains(candNameEn))));
    final exactAr = candNameAr.length >= 3 &&
        (candNameAr == ownedNameAr ||
            (sameBrand &&
                (candNameAr.contains(ownedNameAr) ||
                    ownedNameAr.contains(candNameAr))));

    final isExactBottle = exactEn || exactAr;

    final candFamily = mapFamilyHint(candidate.familyHint);
    final sameFamily = candFamily == owned.family;

    final candTop = candidate.topNotes.map(canonicalNote).toSet();
    final candHeart = candidate.heartNotes.map(canonicalNote).toSet();
    final candBase = candidate.baseNotes.map(canonicalNote).toSet();
    final candAll = <String>{...candTop, ...candHeart, ...candBase};

    final ownedTop = owned.topNotes.map(canonicalNote).toSet();
    final ownedHeart = owned.heartNotes.map(canonicalNote).toSet();
    final ownedBase = owned.baseNotes.map(canonicalNote).toSet();
    final ownedAll = <String>{...ownedTop, ...ownedHeart, ...ownedBase};

    final sharedAll = candAll.intersection(ownedAll);
    final unionAll = candAll.union(ownedAll);

    if (isExactBottle) {
      return WardrobeOverlapMatch(
        ownedPerfume: owned,
        similarityPercent: 98,
        sharedNotes: sharedAll.isNotEmpty
            ? sharedAll.toList(growable: false)
            : candidate.baseNotes.take(3).toList(growable: false),
        sameFamily: true,
        sameBrand: sameBrand,
        isExactBottle: true,
      );
    }

    // Weighted olfactory DNA score (Base drydown counts highest)
    double score = 0.0;

    if (unionAll.isNotEmpty) {
      final jaccard = sharedAll.length / unionAll.length;
      score += jaccard * 52.0;
    }

    // Extra weight for shared Base (drydown) & Heart notes
    final sharedBase = candBase.intersection(ownedBase);
    final sharedHeart = candHeart.intersection(ownedHeart);
    score += (sharedBase.length * 11.0).clamp(0.0, 24.0);
    score += (sharedHeart.length * 6.0).clamp(0.0, 14.0);

    // Family & thermal-density alignment
    if (sameFamily) {
      score += 18.0;
    } else if (candFamily.isHeavy == owned.family.isHeavy) {
      score += 7.0;
    }

    // Seasonal alignment
    final candSeasons =
        candidate.idealSeasons.map((e) => e.toLowerCase()).toSet();
    final ownedSeasons = owned.idealSeasons.map((e) => e.toLowerCase()).toSet();
    final seasonUnion = candSeasons.union(ownedSeasons);
    if (seasonUnion.isNotEmpty) {
      final seasonRatio =
          candSeasons.intersection(ownedSeasons).length / seasonUnion.length;
      score += seasonRatio * 8.0;
    }

    // Concentration tier bonus
    final candConc = PerfumeConcentration.fromCode(candidate.concentrationCode);
    if (candConc == owned.concentration) {
      score += 4.0;
    }

    return WardrobeOverlapMatch(
      ownedPerfume: owned,
      similarityPercent: score.round().clamp(5, 94),
      sharedNotes: sharedAll.toList(growable: false),
      sameFamily: sameFamily,
      sameBrand: sameBrand,
      isExactBottle: false,
    );
  }

  static List<DiverseAlternative> _findDiverseAlternatives({
    required CatalogFragrance candidate,
    required List<Perfume> wardrobe,
  }) {
    final ownedFamilyCounts = <OlfactoryFamily, int>{};
    for (final p in wardrobe) {
      ownedFamilyCounts[p.family] = (ownedFamilyCounts[p.family] ?? 0) + 1;
    }

    final picks = <DiverseAlternative>[];

    for (final entry in GulfNicheCatalogService.entries) {
      if (entry.id == candidate.id) continue;

      int worstOverlap = 0;
      bool alreadyOwned = false;
      for (final owned in wardrobe) {
        final match = _computeOverlap(entry, owned);
        if (match.isExactBottle) {
          alreadyOwned = true;
          break;
        }
        if (match.similarityPercent > worstOverlap) {
          worstOverlap = match.similarityPercent;
        }
      }
      if (alreadyOwned || worstOverlap >= 48) continue;

      final entryFamily = mapFamilyHint(entry.familyHint);
      final familyCount = ownedFamilyCounts[entryFamily] ?? 0;
      final fillsMissingFamily = familyCount == 0;

      final diversity = (100 - worstOverlap + (fillsMissingFamily ? 8 : 0))
          .clamp(55, 98);

      final familyAr = entryFamily.localizedLabel(true);
      final familyEn = entryFamily.localizedLabel(false);

      picks.add(
        DiverseAlternative(
          fragrance: entry,
          diversityScore: diversity,
          reasonAr: fillsMissingFamily
              ? 'يضيف عائلة ($familyAr) غير موجودة حالياً في خزانتك'
              : 'تنوع عطري عالٍ ($diversity%) بعيد عن زجاجاتك المكررة',
          reasonEn: fillsMissingFamily
              ? 'Unlocks a missing ($familyEn) family in your wardrobe'
              : 'High diversity ($diversity%) away from your owned DNA',
        ),
      );
    }

    picks.sort((a, b) => b.diversityScore.compareTo(a.diversityScore));
    return picks.take(3).toList(growable: false);
  }
}
