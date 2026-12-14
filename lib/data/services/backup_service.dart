import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';

import '../../domain/entities/enums.dart';
import '../../domain/entities/perfume.dart';
import 'wear_calendar_service.dart';

class BackupPayload {
  final String exportedAt;
  final List<Perfume> perfumes;
  final List<WearLogEntry> wearLogs;

  const BackupPayload({
    required this.exportedAt,
    required this.perfumes,
    required this.wearLogs,
  });
}

class BackupExportResult {
  final String jsonContent;
  final String internalFilePath;
  final String? publicDownloadPath;

  const BackupExportResult({
    required this.jsonContent,
    required this.internalFilePath,
    this.publicDownloadPath,
  });
}

/// Offline-first JSON Backup & Restore engine for SILLAGE wardrobe and wear logs.
class BackupService {
  static const String _latestBackupFileName = 'sillage_latest_backup.json';

  static Map<String, dynamic> _perfumeToMap(Perfume p) {
    return {
      'nameEn': p.nameEn,
      'nameAr': p.nameAr,
      'brandEn': p.brandEn,
      'brandAr': p.brandAr,
      'concentration': p.concentration.name,
      'family': p.family.name,
      'topNotes': p.topNotes,
      'heartNotes': p.heartNotes,
      'baseNotes': p.baseNotes,
      'bottleSizeMl': p.bottleSizeMl,
      'remainingMl': p.remainingMl,
      'liquidColorHex': p.liquidColorHex,
      'idealSeasons': p.idealSeasons,
    };
  }

  static Perfume? _perfumeFromMap(Map<String, dynamic> map) {
    final nameEn = (map['nameEn'] ?? '').toString().trim();
    final nameAr = (map['nameAr'] ?? '').toString().trim();
    if (nameEn.isEmpty && nameAr.isEmpty) return null;

    final brandEn = (map['brandEn'] ?? '').toString().trim();
    final brandAr = (map['brandAr'] ?? '').toString().trim();

    final concRaw = (map['concentration'] ?? '').toString();
    final concentration = PerfumeConcentration.values.firstWhere(
      (c) => c.name == concRaw,
      orElse: () => PerfumeConcentration.edp,
    );

    final famRaw = (map['family'] ?? '').toString();
    final family = OlfactoryFamily.values.firstWhere(
      (f) => f.name == famRaw,
      orElse: () => OlfactoryFamily.woodyOud,
    );

    final sizeRaw = map['bottleSizeMl'];
    final int bottleSizeMl =
        sizeRaw is num && sizeRaw.toInt() > 0 ? sizeRaw.toInt() : 100;

    final remRaw = map['remainingMl'];
    final double remainingMl = remRaw is num
        ? remRaw.toDouble().clamp(0.0, bottleSizeMl.toDouble())
        : bottleSizeMl.toDouble();

    final colorRaw = map['liquidColorHex'];
    final int liquidColorHex = colorRaw is int ? colorRaw : 0xFFD4AF37;

    return Perfume(
      nameEn: nameEn.isNotEmpty ? nameEn : nameAr,
      nameAr: nameAr.isNotEmpty ? nameAr : nameEn,
      brandEn: brandEn.isNotEmpty ? brandEn : brandAr,
      brandAr: brandAr.isNotEmpty ? brandAr : brandEn,
      concentration: concentration,
      family: family,
      topNotes: _parseStringList(map['topNotes'], const ['Bergamot']),
      heartNotes: _parseStringList(map['heartNotes'], const ['Rose']),
      baseNotes: _parseStringList(map['baseNotes'], const ['Amber']),
      bottleSizeMl: bottleSizeMl,
      remainingMl: remainingMl,
      liquidColorHex: liquidColorHex,
      idealSeasons:
          _parseStringList(map['idealSeasons'], const ['Autumn', 'Winter']),
    );
  }

  static List<String> _parseStringList(dynamic raw, List<String> fallback) {
    if (raw is List) {
      final items = raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
      if (items.isNotEmpty) return items;
    }
    return fallback;
  }

  /// Creates a formatted JSON backup string and saves it locally.
  static Future<BackupExportResult> exportBackup({
    required List<Perfume> perfumes,
  }) async {
    final wearLogs = await WearCalendarService.loadAll();
    final now = DateTime.now();
    final payload = {
      'app': 'SILLAGE',
      'schemaVersion': 1,
      'exportedAt': now.toIso8601String(),
      'perfumes': perfumes.map(_perfumeToMap).toList(growable: false),
      'wearLogs': wearLogs.map((e) => e.toJson()).toList(growable: false),
    };

    final jsonContent = const JsonEncoder.withIndent('  ').convert(payload);

    // 1. Always save inside app database directory (works without extra permissions)
    final dbDir = await getDatabasesPath();
    final internalFile = File('$dbDir/$_latestBackupFileName');
    await internalFile.writeAsString(jsonContent);

    // 2. Also attempt saving a dated file in Android Downloads folder
    String? publicPath;
    try {
      final dateStamp = WearCalendarService.formatDateKey(now);
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (await downloadDir.exists()) {
        final downloadFile =
            File('${downloadDir.path}/SILLAGE_Backup_$dateStamp.json');
        await downloadFile.writeAsString(jsonContent);
        publicPath = downloadFile.path;
      }
    } catch (_) {
      // Scoped storage fallback: internalFile + clipboard copy remain available.
    }

    return BackupExportResult(
      jsonContent: jsonContent,
      internalFilePath: internalFile.path,
      publicDownloadPath: publicPath,
    );
  }

  /// Reads the latest saved local backup file if available.
  static Future<String?> readLatestInternalBackup() async {
    try {
      final dbDir = await getDatabasesPath();
      final internalFile = File('$dbDir/$_latestBackupFileName');
      if (!await internalFile.exists()) return null;
      return await internalFile.readAsString();
    } catch (_) {
      return null;
    }
  }

  /// Parses and validates a JSON backup string.
  static BackupPayload? parseBackupJson(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson.trim());
      if (decoded is! Map) return null;

      final exportedAt = (decoded['exportedAt'] ?? '').toString();
      final List<Perfume> perfumes = [];
      final rawPerfumes = decoded['perfumes'];
      if (rawPerfumes is List) {
        for (final item in rawPerfumes) {
          if (item is Map) {
            final parsed = _perfumeFromMap(Map<String, dynamic>.from(item));
            if (parsed != null) perfumes.add(parsed);
          }
        }
      }

      final List<WearLogEntry> wearLogs = [];
      final rawLogs = decoded['wearLogs'];
      if (rawLogs is List) {
        for (final item in rawLogs) {
          if (item is Map) {
            wearLogs.add(
              WearLogEntry.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      if (perfumes.isEmpty && wearLogs.isEmpty) return null;

      return BackupPayload(
        exportedAt: exportedAt,
        perfumes: perfumes,
        wearLogs: wearLogs,
      );
    } catch (_) {
      return null;
    }
  }
}
