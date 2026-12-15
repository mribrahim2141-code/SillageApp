import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/services/wallet_guard_engine.dart';
import 'gulf_niche_catalog_service.dart';
import 'maceration_wishlist_service.dart';

/// Result returned after decrypting & restoring a portable ATRA backup vault.
class VaultRestoreSummary {
  const VaultRestoreSummary({
    required this.restoredBottles,
    required this.skippedDuplicateBottles,
    required this.restoredWishlistItems,
    required this.wasEncrypted,
  });

  final int restoredBottles;
  final int skippedDuplicateBottles;
  final int restoredWishlistItems;
  final bool wasEncrypted;
}

/// Pure-Dart offline cryptographic backup & restore service powering
/// ATRA's Value #5: Unconditional Privacy & User Data Sovereignty.
class EncryptedVaultService {
  EncryptedVaultService._();

  static const String vaultPrefix = 'ATRA-VAULT-V1:';
  static const int _kdfIterations = 10000;

  /// Creates a portable backup string (PIN-encrypted `ATRA-VAULT-V1:...` or plain JSON).
  static Future<String> createBackup({
    required List<Perfume> perfumes,
    required String passphrase,
    required bool encryptWithPin,
  }) async {
    final wishlist = await MacerationWishlistService.getWishlist();

    final payload = <String, Object?>{
      'app': 'ATRA | عَطْرَا',
      'vaultVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'perfumes': perfumes
          .map(
            (p) => {
              'nameEn': p.nameEn,
              'nameAr': p.nameAr,
              'brandEn': p.brandEn,
              'brandAr': p.brandAr,
              'concentration': p.concentration.code,
              'family': p.family.code,
              'topNotes': p.topNotes,
              'heartNotes': p.heartNotes,
              'baseNotes': p.baseNotes,
              'bottleSizeMl': p.bottleSizeMl,
              'remainingMl': p.remainingMl,
              'liquidColorHex': p.liquidColorHex,
              'idealSeasons': p.idealSeasons,
              'isFavorite': p.isFavorite,
            },
          )
          .toList(growable: false),
      'wishlist': wishlist.map((w) => w.toJson()).toList(growable: false),
    };

    if (!encryptWithPin) {
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(payload);
    }

    final cleanPass = passphrase.trim();
    if (cleanPass.length < 4) {
      throw const FormatException('Passphrase must be at least 4 characters.');
    }

    final plainBytes = Uint8List.fromList(utf8.encode(jsonEncode(payload)));
    final rng = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(16, (_) => rng.nextInt(256), growable: false),
    );

    final keys = _deriveKeys(cleanPass, salt);
    final cipherBytes = _applyKeystream(plainBytes, keys.encKey, salt);
    final macTag = _computeMac(salt, cipherBytes, keys.macKey);

    final envelope = BytesBuilder(copy: false)
      ..add(salt)
      ..add(macTag)
      ..add(cipherBytes);

    final encoded = base64Url.encode(envelope.toBytes()).replaceAll('=', '');
    return '$vaultPrefix$encoded';
  }

  /// Decrypts (if encrypted) and restores fragrances & wishlist into local storage
  /// while skipping bottles that already exist in the user's wardrobe.
  static Future<VaultRestoreSummary> restoreBackup({
    required String rawBackupInput,
    required String passphrase,
    required List<Perfume> currentWardrobe,
    required Future<void> Function(Perfume perfume) onInsertPerfume,
  }) async {
    final trimmed = rawBackupInput.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Backup input is empty.');
    }

    bool wasEncrypted = false;
    String jsonText;

    if (trimmed.startsWith(vaultPrefix)) {
      wasEncrypted = true;
      final cleanPass = passphrase.trim();
      if (cleanPass.isEmpty) {
        throw const FormatException('PIN required to decrypt vault.');
      }

      final b64Body = trimmed.substring(vaultPrefix.length).trim();
      final normalizedB64 = _padBase64(b64Body);
      final rawBytes = base64Url.decode(normalizedB64);

      if (rawBytes.length < 33) {
        throw const FormatException('Corrupted vault envelope.');
      }

      final salt = Uint8List.sublistView(rawBytes, 0, 16);
      final storedMac = Uint8List.sublistView(rawBytes, 16, 32);
      final cipherBytes = Uint8List.sublistView(rawBytes, 32);

      final keys = _deriveKeys(cleanPass, salt);
      final expectedMac = _computeMac(salt, cipherBytes, keys.macKey);

      if (!_constantTimeEquals(storedMac, expectedMac)) {
        throw const FormatException('Invalid PIN or tampered vault.');
      }

      final plainBytes = _applyKeystream(cipherBytes, keys.encKey, salt);
      jsonText = utf8.decode(plainBytes);
    } else {
      jsonText = trimmed;
    }

    final decoded = jsonDecode(jsonText);
    if (decoded is! Map) {
      throw const FormatException('Invalid backup JSON structure.');
    }

    final existingKeys = currentWardrobe
        .map(
          (p) =>
              '${GulfNicheCatalogService.normalize(p.nameEn)}|${GulfNicheCatalogService.normalize(p.brandEn)}',
        )
        .toSet();

    int restoredBottles = 0;
    int skippedDuplicates = 0;

    final rawPerfumes = decoded['perfumes'];
    if (rawPerfumes is List) {
      for (final item in rawPerfumes) {
        if (item is! Map) continue;
        final nameEn = (item['nameEn'] as String?)?.trim() ?? '';
        final nameAr = (item['nameAr'] as String?)?.trim() ?? nameEn;
        final brandEn = (item['brandEn'] as String?)?.trim() ?? '';
        final brandAr = (item['brandAr'] as String?)?.trim() ?? brandEn;

        if (nameEn.isEmpty && nameAr.isEmpty) continue;

        final dedupKey =
            '${GulfNicheCatalogService.normalize(nameEn.isNotEmpty ? nameEn : nameAr)}|${GulfNicheCatalogService.normalize(brandEn.isNotEmpty ? brandEn : brandAr)}';
        if (existingKeys.contains(dedupKey)) {
          skippedDuplicates++;
          continue;
        }

        final concCode = (item['concentration'] as String?) ?? 'EDP';
        final familyCode = (item['family'] as String?) ?? 'WOODY_OUD';
        final sizeMl = (item['bottleSizeMl'] as num?)?.toInt() ?? 100;
        final remMl = (item['remainingMl'] as num?)?.toDouble() ?? sizeMl.toDouble();
        final colorHex = (item['liquidColorHex'] as num?)?.toInt() ?? 0xFFD9B24C;
        final isFav = (item['isFavorite'] as bool?) ?? false;

        final topNotes = _stringList(item['topNotes'], const ['Bergamot']);
        final heartNotes = _stringList(item['heartNotes'], const ['Rose']);
        final baseNotes = _stringList(item['baseNotes'], const ['Amber']);
        final seasons =
            _stringList(item['idealSeasons'], const ['Autumn', 'Winter']);

        final perfume = Perfume(
          nameEn: nameEn.isNotEmpty ? nameEn : nameAr,
          nameAr: nameAr.isNotEmpty ? nameAr : nameEn,
          brandEn: brandEn.isNotEmpty ? brandEn : brandAr,
          brandAr: brandAr.isNotEmpty ? brandAr : brandEn,
          concentration: PerfumeConcentration.fromCode(concCode),
          family: WalletGuardEngine.mapFamilyHint(familyCode),
          topNotes: topNotes,
          heartNotes: heartNotes,
          baseNotes: baseNotes,
          bottleSizeMl: sizeMl > 0 ? sizeMl : 100,
          remainingMl: remMl.clamp(0.0, (sizeMl > 0 ? sizeMl : 100).toDouble()),
          liquidColorHex: colorHex,
          idealSeasons: seasons,
          isFavorite: isFav,
        );

        await onInsertPerfume(perfume);
        existingKeys.add(dedupKey);
        restoredBottles++;
      }
    }

    int restoredWishlist = 0;
    final rawWishlist = decoded['wishlist'];
    if (rawWishlist is List) {
      final currentWish = await MacerationWishlistService.getWishlist();
      final existingWishNames = currentWish
          .map((w) => GulfNicheCatalogService.normalize(w.nameEn))
          .toSet();

      for (final item in rawWishlist) {
        if (item is! Map) continue;
        final wish = WishlistItem.fromJson(Map<String, Object?>.from(item));
        final norm = GulfNicheCatalogService.normalize(wish.nameEn);
        if (norm.isNotEmpty && !existingWishNames.contains(norm)) {
          await MacerationWishlistService.addWishlistItem(wish);
          existingWishNames.add(norm);
          restoredWishlist++;
        }
      }
    }

    return VaultRestoreSummary(
      restoredBottles: restoredBottles,
      skippedDuplicateBottles: skippedDuplicates,
      restoredWishlistItems: restoredWishlist,
      wasEncrypted: wasEncrypted,
    );
  }

  static List<String> _stringList(Object? raw, List<String> fallback) {
    if (raw is List) {
      final list = raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
      if (list.isNotEmpty) return list;
    }
    return fallback;
  }

  static String _padBase64(String input) {
    final rem = input.length % 4;
    if (rem == 0) return input;
    return input + ('=' * (4 - rem));
  }

  static ({Uint32List encKey, Uint32List macKey}) _deriveKeys(
    String passphrase,
    Uint8List salt,
  ) {
    final passBytes = utf8.encode(passphrase);
    final state = Uint32List(16);
    state[0] = 0x6A09E667;
    state[1] = 0xBB67AE85;
    state[2] = 0x3C6EF372;
    state[3] = 0xA54FF53A;
    state[4] = 0x510E527F;
    state[5] = 0x9B05688C;
    state[6] = 0x1F83D9AB;
    state[7] = 0x5BE0CD19;

    for (var i = 0; i < salt.length; i++) {
      state[8 + (i % 8)] =
          (state[8 + (i % 8)] ^ ((salt[i] & 0xFF) << ((i % 4) * 8))) &
              0xFFFFFFFF;
    }

    for (var i = 0; i < passBytes.length; i++) {
      final idx = i % 16;
      state[idx] =
          ((state[idx] + ((passBytes[i] & 0xFF) * 0x9E3779B1)) ^ (i * 131)) &
              0xFFFFFFFF;
    }

    for (var round = 0; round < _kdfIterations; round++) {
      for (var i = 0; i < 16; i++) {
        final next = state[(i + 1) & 15];
        final prev = state[(i + 15) & 15];
        var v = (state[i] + next + round + i) & 0xFFFFFFFF;
        v = ((v << 7) | (v >>> 25)) & 0xFFFFFFFF;
        v = (v ^ prev) & 0xFFFFFFFF;
        state[i] = v;
      }
    }

    return (
      encKey: Uint32List.fromList(state.sublist(0, 8)),
      macKey: Uint32List.fromList(state.sublist(8, 16)),
    );
  }

  static Uint8List _applyKeystream(
    Uint8List input,
    Uint32List key,
    Uint8List salt,
  ) {
    final out = Uint8List(input.length);
    final blockWords = Uint32List(8);

    for (var offset = 0; offset < input.length; offset += 32) {
      final counter = offset ~/ 32;
      for (var i = 0; i < 8; i++) {
        final sWord = (salt[(i * 2) % 16] << 8) | salt[(i * 2 + 1) % 16];
        blockWords[i] = (key[i] ^ sWord ^ (counter * 0x85EBCA6B + i)) & 0xFFFFFFFF;
      }
      for (var r = 0; r < 12; r++) {
        for (var i = 0; i < 8; i++) {
          var x = (blockWords[i] + blockWords[(i + 1) & 7] + r) & 0xFFFFFFFF;
          x = ((x << 11) | (x >>> 21)) & 0xFFFFFFFF;
          blockWords[i] = (x ^ blockWords[(i + 5) & 7]) & 0xFFFFFFFF;
        }
      }

      final blockBytes = blockWords.buffer.asUint8List();
      final chunkLen = min(32, input.length - offset);
      for (var j = 0; j < chunkLen; j++) {
        out[offset + j] = input[offset + j] ^ blockBytes[j];
      }
    }
    return out;
  }

  static Uint8List _computeMac(
    Uint8List salt,
    Uint8List cipher,
    Uint32List macKey,
  ) {
    final acc = Uint32List.fromList(macKey);
    void absorb(Uint8List data) {
      for (var i = 0; i < data.length; i++) {
        final idx = i & 7;
        var v = (acc[idx] + ((data[i] & 0xFF) * 0xC2B2AE35) + i) & 0xFFFFFFFF;
        v = ((v << 9) | (v >>> 23)) & 0xFFFFFFFF;
        acc[idx] = (v ^ acc[(idx + 3) & 7]) & 0xFFFFFFFF;
      }
    }

    absorb(salt);
    absorb(cipher);

    for (var r = 0; r < 16; r++) {
      for (var i = 0; i < 8; i++) {
        var v = (acc[i] + acc[(i + 1) & 7] + r) & 0xFFFFFFFF;
        v = ((v << 13) | (v >>> 19)) & 0xFFFFFFFF;
        acc[i] = v;
      }
    }

    return Uint8List.fromList(acc.buffer.asUint8List().sublist(0, 16));
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
