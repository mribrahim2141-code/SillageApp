import 'dart:convert';

import '../../data/services/gulf_niche_catalog_service.dart';
import '../../data/services/maceration_wishlist_service.dart';
import '../entities/enums.dart';
import '../entities/perfume.dart';
import 'wallet_guard_engine.dart';

/// Common Gulf gifting occasions to personalize the shared gift guide.
enum GiftOccasion {
  eid(labelAr: 'هدية العيد', labelEn: 'Eid Gift'),
  wedding(labelAr: 'هدية زواج ومناسبة', labelEn: 'Wedding / Celebration'),
  birthday(labelAr: 'هدية يوم ميلاد', labelEn: 'Birthday Gift'),
  graduation(labelAr: 'هدية تخرج وترقية', labelEn: 'Graduation / Milestone'),
  general(labelAr: 'قائمة هداياي المفضلة', labelEn: 'My Fragrance Gift Guide');

  const GiftOccasion({
    required this.labelAr,
    required this.labelEn,
  });

  final String labelAr;
  final String labelEn;

  String localizedLabel(bool isArabic) => isArabic ? labelAr : labelEn;
}

/// Computed Zero-Guesswork Gifting blueprint derived from the user's offline
/// wardrobe and wishlist.
class GiftTasteProfile {
  const GiftTasteProfile({
    required this.topFamilies,
    required this.signatureNotes,
    required this.preferredConcentration,
    required this.safeWishlistPicks,
    required this.restockFriendlyOwned,
    required this.doNotRepeatOwned,
  });

  final List<OlfactoryFamily> topFamilies;
  final List<String> signatureNotes;
  final PerfumeConcentration preferredConcentration;

  /// Wishlist items filtered to exclude already-owned full bottles.
  final List<WishlistItem> safeWishlistPicks;

  /// Owned bottles below 15% remaining — welcome as restock gifts.
  final List<Perfume> restockFriendlyOwned;

  /// Owned bottles with sufficient liquid — gifters must avoid repeating these.
  final List<Perfume> doNotRepeatOwned;
}

/// Offline service powering ATRA's Value #3: Zero-Guesswork Gifting.
class GiftProfileService {
  GiftProfileService._();

  static GiftTasteProfile analyze({
    required List<Perfume> wardrobe,
    required List<WishlistItem> wishlist,
  }) {
    final familyScores = <OlfactoryFamily, int>{};
    final noteScores = <String, int>{};
    final concScores = <PerfumeConcentration, int>{};

    final ownedNormalizedNames = <String>{};
    final restockFriendly = <Perfume>[];
    final doNotRepeat = <Perfume>[];

    for (final perfume in wardrobe) {
      final weight = perfume.isFavorite ? 3 : 1;

      familyScores[perfume.family] =
          (familyScores[perfume.family] ?? 0) + weight;
      concScores[perfume.concentration] =
          (concScores[perfume.concentration] ?? 0) + weight;

      for (final rawNote in perfume.allNotes) {
        final canonical = WalletGuardEngine.canonicalNote(rawNote);
        if (canonical.isEmpty) continue;
        noteScores[canonical] = (noteScores[canonical] ?? 0) + weight;
      }

      if (perfume.isLowStock) {
        restockFriendly.add(perfume);
      } else {
        doNotRepeat.add(perfume);
        final normEn = GulfNicheCatalogService.normalize(perfume.nameEn);
        final normAr = GulfNicheCatalogService.normalize(perfume.nameAr);
        if (normEn.length >= 2) ownedNormalizedNames.add(normEn);
        if (normAr.length >= 2) ownedNormalizedNames.add(normAr);
      }
    }

    final sortedFamilies = familyScores.entries.toList(growable: false)
      ..sort((a, b) => b.value.compareTo(a.value));
    final topFamilies = sortedFamilies
        .take(3)
        .map((e) => e.key)
        .toList(growable: false);

    final sortedNotes = noteScores.entries.toList(growable: false)
      ..sort((a, b) => b.value.compareTo(a.value));
    final signatureNotes = sortedNotes
        .take(5)
        .map((e) => e.key)
        .toList(growable: false);

    final sortedConc = concScores.entries.toList(growable: false)
      ..sort((a, b) => b.value.compareTo(a.value));
    final preferredConc = sortedConc.isNotEmpty
        ? sortedConc.first.key
        : PerfumeConcentration.edp;

    // Exclude wishlist items that already match a non-low-stock owned bottle
    final safeWishlist = wishlist.where((item) {
      final normEn = GulfNicheCatalogService.normalize(item.nameEn);
      final normAr = GulfNicheCatalogService.normalize(item.nameAr);
      final alreadyFull = ownedNormalizedNames.contains(normEn) ||
          ownedNormalizedNames.contains(normAr);
      return !alreadyFull;
    }).toList(growable: false);

    return GiftTasteProfile(
      topFamilies: topFamilies,
      signatureNotes: signatureNotes,
      preferredConcentration: preferredConc,
      safeWishlistPicks: safeWishlist,
      restockFriendlyOwned: restockFriendly,
      doNotRepeatOwned: doNotRepeat,
    );
  }

  /// Generates a self-contained, privacy-first web link for atra.sa/gift
  /// without storing any personal user data on remote servers.
  static String buildGiftLink({
    required GiftTasteProfile profile,
    required GiftOccasion occasion,
    required bool isArabic,
    required bool includeOwnedExclusions,
    String recipientName = '',
  }) {
    final payload = <String, Object?>{
      'v': 1,
      'l': isArabic ? 'ar' : 'en',
      'o': occasion.name,
      if (recipientName.trim().isNotEmpty) 'n': recipientName.trim(),
      'w': profile.safeWishlistPicks
          .take(8)
          .map(
            (e) => {
              't': e.localizedName(isArabic),
              'b': e.localizedBrand(isArabic),
              's': e.bottleSizeMl,
            },
          )
          .toList(growable: false),
      'f': profile.topFamilies.map((f) => f.code).toList(growable: false),
      'k': profile.signatureNotes.take(5).toList(growable: false),
      if (includeOwnedExclusions)
        'x': profile.doNotRepeatOwned
            .take(15)
            .map((p) => p.localizedName(isArabic))
            .toList(growable: false),
    };

    final encoded = base64Url
        .encode(utf8.encode(jsonEncode(payload)))
        .replaceAll('=', '');
    return 'https://atra.sa/gift?p=$encoded';
  }

  /// Formats a complete, ready-to-send WhatsApp/SMS gift guide message.
  static String buildGiftMessage({
    required GiftTasteProfile profile,
    required GiftOccasion occasion,
    required bool isArabic,
    required bool includeTasteBlueprint,
    required bool includeOwnedExclusions,
    required List<String> localizedNotes,
    String recipientName = '',
  }) {
    final cleanName = recipientName.trim();
    final link = buildGiftLink(
      profile: profile,
      occasion: occasion,
      isArabic: isArabic,
      includeOwnedExclusions: includeOwnedExclusions,
      recipientName: cleanName,
    );

    final buffer = StringBuffer();

    if (isArabic) {
      buffer.writeln(
        cleanName.isNotEmpty
            ? '🎁 دليل هدايا $cleanName العطرية — ${occasion.labelAr}'
            : '🎁 دليلي العطري للهدايا — ${occasion.labelAr}',
      );
      buffer.writeln('عبر تطبيق عَطْرَا | ATRA (هدية مضمونة الذوق بلا تكرار)');
      buffer.writeln('━━━━━━━━━━━━━━━━━━');

      if (profile.safeWishlistPicks.isNotEmpty) {
        buffer.writeln('✨ عطور أتمنى اقتناءها (غير موجودة لدي):');
        for (var i = 0; i < profile.safeWishlistPicks.length; i++) {
          final item = profile.safeWishlistPicks[i];
          final conc = PerfumeConcentration.fromCode(item.concentrationCode);
          buffer.writeln(
            '${i + 1}. ${item.localizedName(true)} — ${item.localizedBrand(true)} (${conc.localizedShort(true)} • ${item.bottleSizeMl} مل)',
          );
        }
        buffer.writeln('');
      }

      if (profile.restockFriendlyOwned.isNotEmpty) {
        buffer.writeln('🔄 عطور قاربت على النفاد (تجديد مرحّب به):');
        for (final p in profile.restockFriendlyOwned.take(4)) {
          buffer.writeln(
            '• ${p.localizedName(true)} (${p.localizedBrand(true)}) — متبقي ${p.remainingPercent}%',
          );
        }
        buffer.writeln('');
      }

      if (includeTasteBlueprint &&
          (profile.topFamilies.isNotEmpty || localizedNotes.isNotEmpty)) {
        buffer.writeln('🧭 بصمة ذائقتي العطرية (إن أحببت اختيار مفاجأة):');
        if (profile.topFamilies.isNotEmpty) {
          final families = profile.topFamilies
              .map((f) => f.localizedLabel(true))
              .join(' • ');
          buffer.writeln('• العائلات المفضلة: $families');
        }
        if (localizedNotes.isNotEmpty) {
          buffer.writeln('• النوتات المحببة: ${localizedNotes.join('، ')}');
        }
        buffer.writeln(
          '• التركيز المفضل: ${profile.preferredConcentration.localizedLabel(true)}',
        );
        buffer.writeln('');
      }

      if (includeOwnedExclusions && profile.doNotRepeatOwned.isNotEmpty) {
        final ownedList = profile.doNotRepeatOwned
            .take(15)
            .map((p) => p.localizedName(true))
            .join('، ');
        buffer.writeln('🚫 تجنّب التكرار (عطور أملكها حالياً في خزانتي):');
        buffer.writeln(ownedList);
        if (profile.doNotRepeatOwned.length > 15) {
          buffer.writeln(
            '(+ ${profile.doNotRepeatOwned.length - 15} عطور أخرى)',
          );
        }
        buffer.writeln('');
      }

      buffer.writeln('🔗 رابط بطاقة الهدايا المباشر:');
      buffer.writeln(link);
    } else {
      buffer.writeln(
        cleanName.isNotEmpty
            ? '🎁 $cleanName\'s Fragrance Gift Guide — ${occasion.labelEn}'
            : '🎁 My Fragrance Gift Guide — ${occasion.labelEn}',
      );
      buffer.writeln('Powered by ATRA | عَطْرَا (Zero-Guesswork Gifting)');
      buffer.writeln('━━━━━━━━━━━━━━━━━━');

      if (profile.safeWishlistPicks.isNotEmpty) {
        buffer.writeln('✨ Top Wishlist Picks (Not Owned Yet):');
        for (var i = 0; i < profile.safeWishlistPicks.length; i++) {
          final item = profile.safeWishlistPicks[i];
          final conc = PerfumeConcentration.fromCode(item.concentrationCode);
          buffer.writeln(
            '${i + 1}. ${item.localizedName(false)} — ${item.localizedBrand(false)} (${conc.localizedShort(false)} • ${item.bottleSizeMl} ml)',
          );
        }
        buffer.writeln('');
      }

      if (profile.restockFriendlyOwned.isNotEmpty) {
        buffer.writeln('🔄 Running Low (Great Restock Gifts):');
        for (final p in profile.restockFriendlyOwned.take(4)) {
          buffer.writeln(
            '• ${p.localizedName(false)} (${p.localizedBrand(false)}) — ${p.remainingPercent}% left',
          );
        }
        buffer.writeln('');
      }

      if (includeTasteBlueprint &&
          (profile.topFamilies.isNotEmpty || localizedNotes.isNotEmpty)) {
        buffer.writeln('🧭 My Scent DNA (If Picking a Surprise):');
        if (profile.topFamilies.isNotEmpty) {
          final families = profile.topFamilies
              .map((f) => f.localizedLabel(false))
              .join(' • ');
          buffer.writeln('• Favorite Families: $families');
        }
        if (localizedNotes.isNotEmpty) {
          buffer.writeln('• Beloved Notes: ${localizedNotes.join(', ')}');
        }
        buffer.writeln(
          '• Preferred Concentration: ${profile.preferredConcentration.localizedLabel(false)}',
        );
        buffer.writeln('');
      }

      if (includeOwnedExclusions && profile.doNotRepeatOwned.isNotEmpty) {
        final ownedList = profile.doNotRepeatOwned
            .take(15)
            .map((p) => p.localizedName(false))
            .join(', ');
        buffer.writeln('🚫 Do Not Repeat (Already in My Wardrobe):');
        buffer.writeln(ownedList);
        if (profile.doNotRepeatOwned.length > 15) {
          buffer.writeln(
            '(+ ${profile.doNotRepeatOwned.length - 15} more bottles)',
          );
        }
        buffer.writeln('');
      }

      buffer.writeln('🔗 Direct Gift Card Link:');
      buffer.writeln(link);
    }

    return buffer.toString().trim();
  }
}
