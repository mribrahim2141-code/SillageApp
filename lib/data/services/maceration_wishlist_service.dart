import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Tracks resting/maturation (Maceration) countdown for newly opened fragrances.
class MacerationPlan {
  const MacerationPlan({
    required this.perfumeId,
    required this.startMillis,
    required this.durationDays,
  });

  final int perfumeId;
  final int startMillis;
  final int durationDays;

  int get elapsedDays {
    final diff = DateTime.now().millisecondsSinceEpoch - startMillis;
    if (diff <= 0) return 0;
    return (diff / Duration.millisecondsPerDay).floor();
  }

  int get remainingDays => (durationDays - elapsedDays).clamp(0, durationDays);

  double get progress {
    if (durationDays <= 0) return 1.0;
    return (elapsedDays / durationDays).clamp(0.0, 1.0);
  }

  bool get isReady => elapsedDays >= durationDays;

  DateTime get targetReadyDate =>
      DateTime.fromMillisecondsSinceEpoch(startMillis)
          .add(Duration(days: durationDays));

  Map<String, dynamic> toJson() => {
        'perfumeId': perfumeId,
        'startMillis': startMillis,
        'durationDays': durationDays,
      };

  factory MacerationPlan.fromJson(Map<String, dynamic> json) {
    return MacerationPlan(
      perfumeId: (json['perfumeId'] as num).toInt(),
      startMillis: (json['startMillis'] as num).toInt(),
      durationDays: (json['durationDays'] as num).toInt(),
    );
  }
}

/// Represents a target fragrance saved in the user's Wishlist for sampling or purchase.
class WishlistItem {
  const WishlistItem({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.brandEn,
    required this.brandAr,
    required this.concentrationCode,
    required this.familyCode,
    required this.bottleSizeMl,
    required this.notes,
    required this.colorHex,
    required this.createdAt,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String brandEn;
  final String brandAr;
  final String concentrationCode;
  final String familyCode;
  final int bottleSizeMl;
  final String notes;
  final int colorHex;
  final int createdAt;

  String localizedName(bool isArabic) =>
      isArabic && nameAr.trim().isNotEmpty ? nameAr : nameEn;

  String localizedBrand(bool isArabic) =>
      isArabic && brandAr.trim().isNotEmpty ? brandAr : brandEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameAr': nameAr,
        'brandEn': brandEn,
        'brandAr': brandAr,
        'concentrationCode': concentrationCode,
        'familyCode': familyCode,
        'bottleSizeMl': bottleSizeMl,
        'notes': notes,
        'colorHex': colorHex,
        'createdAt': createdAt,
      };

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: json['id'] as String,
      nameEn: (json['nameEn'] as String?) ?? '',
      nameAr: (json['nameAr'] as String?) ?? '',
      brandEn: (json['brandEn'] as String?) ?? '',
      brandAr: (json['brandAr'] as String?) ?? '',
      concentrationCode: (json['concentrationCode'] as String?) ?? 'EDP',
      familyCode: (json['familyCode'] as String?) ?? 'woody_oud',
      bottleSizeMl: (json['bottleSizeMl'] as num?)?.toInt() ?? 100,
      notes: (json['notes'] as String?) ?? '',
      colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFFD4AF37,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Offline JSON storage service for Maceration timers and Fragrance Wishlist.
class MacerationWishlistService {
  static Future<File> _storageFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/sillage_maceration_wishlist.json');
  }

  static Future> _readRoot() async {
    try {
      final file = await _storageFile();
      if (!await file.exists()) {
        return {'macerations': <String, dynamic>{}, 'wishlist': <dynamic>[]};
      }
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Fallback to empty structure if file is corrupted
    }
    return {'macerations': <String, dynamic>{}, 'wishlist': <dynamic>[]};
  }

  static Future<void> _writeRoot(Map<String, dynamic> root) async {
    final file = await _storageFile();
    await file.writeAsString(jsonEncode(root));
  }

  static Future<MacerationPlan?> getMacerationForPerfume(int perfumeId) async {
    final root = await _readRoot();
    final map = root['macerations'];
    if (map is Map<String, dynamic>) {
      final entry = map['$perfumeId'];
      if (entry is Map<String, dynamic>) {
        return MacerationPlan.fromJson(entry);
      }
    }
    return null;
  }

  static Future<void> setMacerationPlan(MacerationPlan plan) async {
    final root = await _readRoot();
    final map = (root['macerations'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    map['${plan.perfumeId}'] = plan.toJson();
    root['macerations'] = map;
    await _writeRoot(root);
  }

  static Future<void> removeMacerationPlan(int perfumeId) async {
    final root = await _readRoot();
    final map = root['macerations'];
    if (map is Map<String, dynamic>) {
      map.remove('$perfumeId');
      root['macerations'] = map;
      await _writeRoot(root);
    }
  }

  static Future<List<WishlistItem>> getWishlist() async {
    final root = await _readRoot();
    final list = root['wishlist'];
    if (list is List) {
      return list
          .whereType>()
          .map(WishlistItem.fromJson)
          .toList(growable: false);
    }
    return const [];
  }

  static Future<void> addWishlistItem(WishlistItem item) async {
    final root = await _readRoot();
    final current = await getWishlist();
    final updated = [item, ...current];
    root['wishlist'] = updated.map((e) => e.toJson()).toList(growable: false);
    await _writeRoot(root);
  }

  static Future<void> removeWishlistItem(String id) async {
    final root = await _readRoot();
    final current = await getWishlist();
    final updated = current.where((e) => e.id != id).toList(growable: false);
    root['wishlist'] = updated.map((e) => e.toJson()).toList(growable: false);
    await _writeRoot(root);
  }
}
