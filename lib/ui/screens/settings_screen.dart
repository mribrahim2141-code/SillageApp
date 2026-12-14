import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/services/backup_service.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/liquid_glass_card.dart';

/// Screen 4: Settings (الإعدادات) — Instant RTL/LTR switcher, Obsidian/Alabaster
/// Liquid Glass theme toggle, wardrobe stats, and offline JSON Backup & Restore.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _liveStatus;

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final strings = controller.strings;
    final palette = SillageTheme.paletteOf(context);
    final isAr = strings.isArabic;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        Semantics(
          header: true,
          child: Text(
            strings.settingsTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 14),

        if (_liveStatus != null) ...[
          Semantics(
            container: true,
            liveRegion: true,
            child: LiquidGlassCard(
              isHighlighted: true,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: palette.successColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _liveStatus!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Quick Wardrobe Overview
        LiquidGlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _StatBadge(
                  value: '${controller.totalBottles}',
                  label: strings.totalBottles,
                ),
              ),
              Expanded(
                child: _StatBadge(
                  value: '${controller.recipes.length}',
                  label: strings.statsRecipes,
                ),
              ),
              Expanded(
                child: _StatBadge(
                  value: '${controller.wearLogs.length}',
                  label: strings.statsWears,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Language & Direction Switcher (Arabic RTL / English LTR)
        LiquidGlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.translate_rounded, color: palette.accentText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        strings.languageSection,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _SelectionPillButton(
                      label: strings.arabicOption,
                      selected: controller.isArabic,
                      icon: Icons.format_textdirection_r_to_l_rounded,
                      onTap: () => controller.setLanguage(arabic: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SelectionPillButton(
                      label: strings.englishOption,
                      selected: !controller.isArabic,
                      icon: Icons.format_textdirection_l_to_r_rounded,
                      onTap: () => controller.setLanguage(arabic: false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Theme Mode Toggle (Obsidian Noir Dark Glass / Alabaster Silk Light Glass)
        LiquidGlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.palette_outlined, color: palette.accentText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        strings.appearanceSection,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _ThemeOptionTile(
                title: strings.darkGlassTitle,
                icon: Icons.dark_mode_rounded,
                selected: controller.isDarkMode,
                previewColor: const Color(0xFF0A0A0D),
                accentColor: const Color(0xFFD4AF37),
                onTap: () => controller.setDarkMode(true),
              ),
              const SizedBox(height: 10),
              _ThemeOptionTile(
                title: strings.lightGlassTitle,
                icon: Icons.light_mode_rounded,
                selected: !controller.isDarkMode,
                previewColor: const Color(0xFFF6F4EF),
                accentColor: const Color(0xFF9E7B23),
                onTap: () => controller.setDarkMode(false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Data & JSON Backup + Restore Section
        LiquidGlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.storage_rounded, color: palette.accentText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        strings.dataBackupSection,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                strings.exportJsonTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                isAr
                    ? 'احفظ نسخة كاملة من خزانتك العطرية وسجل تقويم الاستخدام في ملف JSON محلي أو انسخها.'
                    : 'Save a full backup of your fragrance wardrobe and wear calendar logs as a local JSON file or copy it.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _exportFullBackup(controller),
                      icon: const Icon(Icons.save_alt_rounded, size: 18),
                      label: Text(
                        isAr ? 'حفظ ونسخ النسخة' : 'Export & Copy',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => _previewJsonBackup(context, controller),
                    icon: const Icon(Icons.code_rounded, size: 18),
                    label: Text(strings.viewJsonButton),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _openRestoreDialog(context, controller),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: palette.primaryAccent.withValues(alpha: 0.6),
                  ),
                ),
                icon: Icon(
                  Icons.restore_page_outlined,
                  size: 18,
                  color: palette.accentText,
                ),
                label: Text(
                  isAr
                      ? 'استعادة نسخة احتياطية (JSON)'
                      : 'Restore Backup (JSON)',
                  style: TextStyle(
                    color: palette.accentText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Divider(color: palette.specularBorderEnd),
              const SizedBox(height: 12),
              Text(
                strings.resetDemoTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                strings.resetDemoSubtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmReset(context, controller),
                  icon: Icon(
                    Icons.restart_alt_rounded,
                    color: palette.warningColor,
                  ),
                  label: Text(
                    strings.resetButton,
                    style: TextStyle(color: palette.warningColor),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // About SILLAGE Card
        LiquidGlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  strings.aboutTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.aboutBody,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.primaryText,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _exportFullBackup(SillageController controller) async {
    final isAr = controller.strings.isArabic;
    final result = await BackupService.exportBackup(
      perfumes: controller.perfumes,
    );
    await Clipboard.setData(ClipboardData(text: result.jsonContent));
    if (mounted) {
      setState(() {
        if (result.publicDownloadPath != null) {
          _liveStatus = isAr
              ? 'تم حفظ النسخة في مجلد التنزيلات (Downloads) ونسخها للحافظة.'
              : 'Backup saved to Downloads folder and copied to clipboard.';
        } else {
          _liveStatus = isAr
              ? 'تم حفظ النسخة الاحتياطية محلياً ونسخها للحافظة.'
              : 'Backup saved locally and copied to clipboard.';
        }
      });
    }
  }

  Future<void> _previewJsonBackup(
    BuildContext context,
    SillageController controller,
  ) async {
    final result = await BackupService.exportBackup(
      perfumes: controller.perfumes,
    );
    if (!context.mounted) return;
    final strings = controller.strings;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(strings.exportJsonTitle),
          content: SizedBox(
            width: double.maxFinite,
            height: 320,
            child: SingleChildScrollView(
              child: SelectableText(
                result.jsonContent,
                style: Theme.of(dialogCtx).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(strings.cancel),
            ),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: result.jsonContent),
                );
                if (dialogCtx.mounted) {
                  Navigator.of(dialogCtx).pop();
                }
                if (mounted) {
                  setState(() => _liveStatus = strings.jsonCopiedMessage);
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(strings.copyBackupButton),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openRestoreDialog(
    BuildContext context,
    SillageController controller,
  ) async {
    final isAr = controller.strings.isArabic;
    final jsonInputController = TextEditingController();
    bool replaceExisting = false;
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              title: Text(
                isAr ? 'استعادة نسخة احتياطية' : 'Restore Backup',
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              final saved = await BackupService
                                  .readLatestInternalBackup();
                              if (saved != null && saved.isNotEmpty) {
                                setDialogState(() {
                                  jsonInputController.text = saved;
                                  dialogError = null;
                                });
                              } else {
                                setDialogState(() {
                                  dialogError = isAr
                                      ? 'لا توجد نسخة محفوظة مسبقاً على هذا الجهاز.'
                                      : 'No saved local backup found on this device.';
                                });
                              }
                            },
                            icon: const Icon(Icons.history_rounded, size: 16),
                            label: Text(
                              isAr ? 'آخر نسخة محفوظة' : 'Load Saved',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final clip =
                                  await Clipboard.getData(Clipboard.kTextPlain);
                              final text = clip?.text ?? '';
                              if (text.trim().isNotEmpty) {
                                setDialogState(() {
                                  jsonInputController.text = text;
                                  dialogError = null;
                                });
                              }
                            },
                            icon:
                                const Icon(Icons.content_paste_rounded, size: 16),
                            label: Text(
                              isAr ? 'لصق من الحافظة' : 'Paste Clipboard',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: jsonInputController,
                        maxLines: 6,
                        style: Theme.of(dialogCtx).textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                        decoration: InputDecoration(
                          hintText: isAr
                              ? 'ألصق نص النسخة الاحتياطية (JSON) هنا...'
                              : 'Paste backup JSON text here...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(
                              isAr ? 'دمج مع الحالية' : 'Merge',
                            ),
                            selected: !replaceExisting,
                            onSelected: (_) =>
                                setDialogState(() => replaceExisting = false),
                          ),
                          ChoiceChip(
                            label: Text(
                              isAr ? 'استبدال الكل' : 'Replace All',
                            ),
                            selected: replaceExisting,
                            onSelected: (_) =>
                                setDialogState(() => replaceExisting = true),
                          ),
                        ],
                      ),
                      if (dialogError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          dialogError!,
                          style: TextStyle(
                            color: Theme.of(dialogCtx).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: Text(controller.strings.cancel),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    final parsed = BackupService.parseBackupJson(
                      jsonInputController.text,
                    );
                    if (parsed == null) {
                      setDialogState(() {
                        dialogError = isAr
                            ? 'صيغة JSON غير صالحة أو فارغة.'
                            : 'Invalid or empty backup JSON.';
                      });
                      return;
                    }
                    final summary = await controller.restoreBackup(
                      parsed,
                      replaceExisting: replaceExisting,
                    );
                    if (dialogCtx.mounted) {
                      Navigator.of(dialogCtx).pop();
                    }
                    if (mounted) {
                      setState(() {
                        _liveStatus = isAr
                            ? 'تمت استعادة ${summary.perfumesRestored} عطر و ${summary.logsRestored} سجل تقويم بنجاح.'
                            : 'Restored ${summary.perfumesRestored} perfumes and ${summary.logsRestored} calendar logs.';
                      });
                    }
                  },
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(isAr ? 'استعادة الآن' : 'Restore Now'),
                ),
              ],
            );
          },
        );
      },
    );

    jsonInputController.dispose();
  }

  Future<void> _confirmReset(
    BuildContext context,
    SillageController controller,
  ) async {
    final strings = controller.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(strings.resetDemoTitle),
          content: Text(strings.resetConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(strings.resetButton),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await controller.resetToSeedData();
      if (mounted) {
        setState(() => _liveStatus = strings.resetCompleteMessage);
      }
    }
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    return MergeSemantics(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: palette.accentText,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _SelectionPillButton extends StatelessWidget {
  const _SelectionPillButton({
    required this.label,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: selected
                    ? palette.primaryAccent.withValues(
                        alpha: palette.isDark ? 0.22 : 0.16,
                      )
                    : palette.glassSurfaceStrong,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? palette.primaryAccent
                      : palette.specularBorderEnd,
                  width: selected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? Icons.check_circle_rounded : icon,
                    size: 18,
                    color: selected ? palette.accentText : palette.secondaryText,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: selected
                                ? palette.accentText
                                : palette.primaryText,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.previewColor,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final Color previewColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? palette.primaryAccent.withValues(
                        alpha: palette.isDark ? 0.18 : 0.14,
                      )
                    : palette.glassSurfaceStrong,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? palette.primaryAccent
                      : palette.specularBorderEnd,
                  width: selected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: previewColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: accentColor, width: 2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: selected
                                ? palette.accentText
                                : palette.primaryText,
                          ),
                    ),
                  ),
                  Icon(
                    selected ? Icons.check_circle_rounded : icon,
                    size: 20,
                    color: selected ? palette.accentText : palette.secondaryText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
