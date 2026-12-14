import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';

class WearLogEntry {
  final String id;
  final String dateKey; // Format: YYYY-MM-DD
  final int? perfumeId;
  final String nameAr;
  final String nameEn;
  final String brandAr;
  final String brandEn;
  final int colorHex;
  final int sprays;
  final String note;

  const WearLogEntry({
    required this.id,
    required this.dateKey,
    this.perfumeId,
    required this.nameAr,
    required this.nameEn,
    required this.brandAr,
    required this.brandEn,
    required this.colorHex,
    required this.sprays,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateKey': dateKey,
        'perfumeId': perfumeId,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'brandAr': brandAr,
        'brandEn': brandEn,
        'colorHex': colorHex,
        'sprays': sprays,
        'note': note,
      };

  factory WearLogEntry.fromJson(Map<String, dynamic> map) {
    return WearLogEntry(
      id: (map['id'] ?? '').toString(),
      dateKey: (map['dateKey'] ?? '').toString(),
      perfumeId: map['perfumeId'] is int ? map['perfumeId'] as int : null,
      nameAr: (map['nameAr'] ?? '').toString(),
      nameEn: (map['nameEn'] ?? '').toString(),
      brandAr: (map['brandAr'] ?? '').toString(),
      brandEn: (map['brandEn'] ?? '').toString(),
      colorHex: map['colorHex'] is int ? map['colorHex'] as int : 0xFFD4AF37,
      sprays: map['sprays'] is int ? map['sprays'] as int : 3,
      note: (map['note'] ?? '').toString(),
    );
  }
}

class PerfumeUsageRank {
  final String nameAr;
  final String nameEn;
  final String brandAr;
  final String brandEn;
  final int colorHex;
  final int wearCount;
  final int totalSprays;

  const PerfumeUsageRank({
    required this.nameAr,
    required this.nameEn,
    required this.brandAr,
    required this.brandEn,
    required this.colorHex,
    required this.wearCount,
    required this.totalSprays,
  });
}

class WearCalendarStats {
  final int totalWears;
  final int monthActiveDays;
  final int currentStreak;
  final List<PerfumeUsageRank> topRanking;

  const WearCalendarStats({
    required this.totalWears,
    required this.monthActiveDays,
    required this.currentStreak,
    required this.topRanking,
  });
}

/// Offline-first storage & analytics engine for Daily Wear Calendar.
class WearCalendarService {
  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Future<File> _getStorageFile() async {
    final dbDir = await getDatabasesPath();
    return File('$dbDir/wear_calendar_logs.json');
  }

  static Future<List<WearLogEntry>> loadAll() async {
    try {
      final file = await _getStorageFile();
      if (!await file.exists()) return [];
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final List<WearLogEntry> entries = [];
      for (final item in decoded) {
        if (item is Map) {
          entries.add(
            WearLogEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      entries.sort((a, b) => b.dateKey.compareTo(a.dateKey));
      return entries;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveAll(List<WearLogEntry> entries) async {
    final file = await _getStorageFile();
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await file.writeAsString(encoded);
  }

  static Future<List<WearLogEntry>> addEntry(WearLogEntry entry) async {
    final current = await loadAll();
    final updated = [entry, ...current];
    await _saveAll(updated);
    return updated;
  }

  static Future<List<WearLogEntry>> deleteEntry(String id) async {
    final current = await loadAll();
    final updated = current.where((e) => e.id != id).toList();
    await _saveAll(updated);
    return updated;
  }

  static WearCalendarStats computeStats(
    List<WearLogEntry> entries,
    DateTime referenceMonth,
  ) {
    final monthPrefix =
        '${referenceMonth.year.toString().padLeft(4, '0')}-${referenceMonth.month.toString().padLeft(2, '0')}';

    final Set<String> monthDays = {};
    final Set<String> allDays = {};
    final Map<String, _MutableRank> rankMap = {};

    for (final e in entries) {
      allDays.add(e.dateKey);
      if (e.dateKey.startsWith(monthPrefix)) {
        monthDays.add(e.dateKey);
      }

      final key = e.nameEn.trim().toLowerCase();
      final existing = rankMap[key];
      if (existing == null) {
        rankMap[key] = _MutableRank(
          nameAr: e.nameAr,
          nameEn: e.nameEn,
          brandAr: e.brandAr,
          brandEn: e.brandEn,
          colorHex: e.colorHex,
          wearCount: 1,
          totalSprays: e.sprays,
        );
      } else {
        existing.wearCount += 1;
        existing.totalSprays += e.sprays;
      }
    }

    // Calculate current consecutive-day streak up to today or yesterday
    int streak = 0;
    final now = DateTime.now();
    DateTime cursor = DateTime(now.year, now.month, now.day);
    if (!allDays.contains(formatDateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (allDays.contains(formatDateKey(cursor))) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final ranking = rankMap.values
        .map(
          (r) => PerfumeUsageRank(
            nameAr: r.nameAr,
            nameEn: r.nameEn,
            brandAr: r.brandAr,
            brandEn: r.brandEn,
            colorHex: r.colorHex,
            wearCount: r.wearCount,
            totalSprays: r.totalSprays,
          ),
        )
        .toList()
      ..sort((a, b) => b.wearCount.compareTo(a.wearCount));

    return WearCalendarStats(
      totalWears: entries.length,
      monthActiveDays: monthDays.length,
      currentStreak: streak,
      topRanking: ranking.take(5).toList(growable: false),
    );
  }
}

class _MutableRank {
  final String nameAr;
  final String nameEn;
  final String brandAr;
  final String brandEn;
  final int colorHex;
  int wearCount;
  int totalSprays;

  _MutableRank({
    required this.nameAr,
    required this.nameEn,
    required this.brandAr,
    required this.brandEn,
    required this.colorHex,
    required this.wearCount,
    required this.totalSprays,
  });
}
