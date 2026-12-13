import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_app/data/seed/seed_perfumes.dart';
import 'package:sillage_app/domain/entities/enums.dart';
import 'package:sillage_app/domain/entities/perfume.dart';
import 'package:sillage_app/domain/services/layering_engine.dart';

void main() {
  const engine = LayeringEngine();

  final seed = List<Perfume>.generate(
    SeedPerfumes.initialCollection.length,
    (index) => SeedPerfumes.initialCollection[index].copyWith(id: index + 1),
  );

  Perfume byName(String nameEn) =>
      seed.firstWhere((p) => p.nameEn == nameEn);

  group('LayeringEngine — Deterministic Olfactory Rules', () {
    test('Step 1: Pure Oil anchors lighter EDP/EDT spray regardless of input order', () {
      final oil = byName('Dehnal Oudh Cambodi');
      final citrus = byName('Neroli Portofino');

      final res1 = engine.evaluatePair(citrus, oil, tempC: 24, humidityPct: 45);
      final res2 = engine.evaluatePair(oil, citrus, tempC: 24, humidityPct: 45);

      expect(res1.basePerfume.nameEn, 'Dehnal Oudh Cambodi');
      expect(res1.topPerfume.nameEn, 'Neroli Portofino');
      expect(res1.score, res2.score);
      expect(res1.basePerfume.nameEn, res2.basePerfume.nameEn);
    });

    test('Step 2: Bridge notes detected across shared & complementary accords', () {
      final oudOil = byName('Dehnal Oudh Cambodi');
      final roseEdp = byName('Portrait of a Lady');

      final result = engine.evaluatePair(
        oudOil,
        roseEdp,
        tempC: 18,
        humidityPct: 50,
      );

      expect(result.bridgeNotes, isNotEmpty);
      expect(result.score, greaterThanOrEqualTo(80));
      expect(result.applicationProtocolEn, contains('Dehnal Oudh Cambodi'));
      expect(result.applicationProtocolAr, contains('دهن العود الكمبودي'));
    });

    test('Step 3: High heat (>=32C) penalizes heavy Gourmand + Leather and double Woody Oud', () {
      final gourmand = byName('Khamrah');
      final leather = byName('Tuscan Leather');

      final coolResult = engine.evaluatePair(
        gourmand,
        leather,
        tempC: 12,
        humidityPct: 45,
      );
      final hotResult = engine.evaluatePair(
        gourmand,
        leather,
        tempC: 40,
        humidityPct: 60,
      );

      expect(hotResult.score, lessThan(coolResult.score));

      final oud1 = byName('Oud Wood');
      final oud2 = byName('Dehnal Oudh Cambodi');
      final coolDoubleOud = engine.evaluatePair(
        oud1,
        oud2,
        tempC: 14,
        humidityPct: 40,
      );
      final hotDoubleOud = engine.evaluatePair(
        oud1,
        oud2,
        tempC: 38,
        humidityPct: 30,
      );

      expect(hotDoubleOud.score, lessThan(coolDoubleOud.score));
    });

    test('Step 4: Clash detection penalizes aquatic/marine + smoky leather & double gourmand', () {
      final aquatic = byName('Neroli Portofino'); // Contains Sea Salt
      final smokyLeather = byName('Ombré Nomade'); // Leather + Birch Tar + Incense
      final clashResult = engine.evaluatePair(
        aquatic,
        smokyLeather,
        tempC: 24,
        humidityPct: 50,
      );

      final harmonious = engine.evaluatePair(
        byName('Dehnal Oudh Cambodi'),
        byName('Portrait of a Lady'),
        tempC: 24,
        humidityPct: 50,
      );

      expect(clashResult.score, lessThan(harmonious.score));

      final doubleGourmand = engine.evaluatePair(
        byName('Khamrah'),
        byName("Angels' Share"),
        tempC: 24,
        humidityPct: 50,
      );
      expect(doubleGourmand.score, lessThan(harmonious.score));
    });

    test('Smart Auto-Match returns a high-scoring valid pair from the 16 seed bottles', () {
      final best = engine.findBestAutoMatch(
        seed,
        tempC: 36,
        humidityPct: 65,
      );

      expect(best, isNotNull);
      expect(best!.score, inInclusiveRange(70, 100));
      expect(best.basePerfume.id, isNot(equals(best.topPerfume.id)));
    });

    test('Daily Advisor ranks top 3 single perfumes and top 2 layering pairs', () {
      final singles = engine.recommendDailySingles(
        seed,
        tempC: 40,
        humidityPct: 20,
        occasion: ScentOccasion.summerDay,
      );
      expect(singles.length, 3);
      expect(singles.first.matchScore, greaterThanOrEqualTo(singles.last.matchScore));

      final combos = engine.recommendDailyLayerings(
        seed,
        const [],
        tempC: 14,
        humidityPct: 55,
        occasion: ScentOccasion.evening,
      );
      expect(combos.length, 2);
      expect(
        combos.first.occasionAdjustedScore,
        greaterThanOrEqualTo(combos.last.occasionAdjustedScore),
      );
    });
  });
}
