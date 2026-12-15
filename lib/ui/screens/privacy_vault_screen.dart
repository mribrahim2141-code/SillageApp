import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/services/encrypted_vault_service.dart';
import '../state/sillage_controller.dart';
import '../theme/sillage_theme.dart';
import '../widgets/liquid_glass_card.dart';

/// ATRA Core Value #5: Unconditional Privacy & User Data Sovereignty.
/// Zero mandatory accounts, zero ads/trackers, instant offline speed, and
/// user-controlled PIN-encrypted vault backup & restore.
class PrivacyVaultScreen extends StatefulWidget {
  const PrivacyVaultScreen({super.key});

  @override
  State<PrivacyVaultScreen> createState() => _PrivacyVaultScreenState();
}

class _PrivacyVaultScreenState extends State<PrivacyVaultScreen> {
  final _exportPinController = TextEditingController();
  final _restoreInputController = TextEditingController();
  final _restorePinController = TextEditingController();

  bool _encryptWithPin = true;
  bool _obscureExportPin = true;
  bool _obscureRestorePin = true;
  bool _isWorking = false;
  String? _generatedVaultOutput;
  String? _statusBanner;
  bool _statusIsError = false;

  @override
  void dispose() {
    _exportPinController.dispose();
    _restoreInputController.dispose();
    _restorePinController.dispose();
    super.dispose();
  }

  Future<void> _generateBackup(
    SillageController controller,
    bool isArabic,
  ) async {
    if (_encryptWithPin && _exportPinController.text.trim().length < 4) {
      setState(() {
        _statusIsError = true;
        _statusBanner = isArabic
            ? 'أدخل رمز تشفير من 4 أرقام أو أحرف على الأقل لحماية نسختك.'
            : 'Enter a PIN or passphrase of at least 4 characters.';
      });
      return;
    }

    setState(() {
      _isWorking = true;
      _statusBanner = null;
    });

    try {
      final backup = await EncryptedVaultService.createBackup(
        perfumes: controller.perfumes,
        passphrase: _exportPinController.text,
        encryptWithPin: _encryptWithPin,
      );
      if (!mounted) return;
      setState(() {
        _isWorking = false;
        _generatedVaultOutput = backup;
        _statusIsError = false;
        _statusBanner = _encryptWithPin
            ? (isArabic
                ? 'تم توليد الخزنة المشفرة بنجاح (${controller.perfumes.length} زجاجة + قائمة الأمنيات).'
                : 'Encrypted vault generated (${controller.perfumes.length} bottles + wishlist).')
            : (isArabic
                ? 'تم توليد النسخة الاحتياطية JSON بنجاح.'
                : 'Plain JSON backup generated.');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isWorking = false;
        _statusIsError = true;
        _statusBanner = isArabic
            ? 'تعذّر توليد النسخة الاحتياطية.'
            : 'Could not generate backup.';
      });
    }
  }

  Future<void> _copyGeneratedVault(bool isArabic) async {
    final text = _generatedVaultOutput;
    if (text == null || text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تم نسخ النسخة المشفرة إلى الحافظة — احفظها في مكان آمن.'
              : 'Encrypted vault copied to clipboard.',
        ),
      ),
    );
  }

  Future<void> _shareGeneratedVault(bool isArabic) async {
    final text = _generatedVaultOutput;
    if (text == null || text.isEmpty) return;
    await Share.share(text);
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && text.trim().isNotEmpty && mounted) {
      setState(() {
        _restoreInputController.text = text.trim();
      });
    }
  }

  Future<void> _restoreVault(
    SillageController controller,
    bool isArabic,
  ) async {
    final raw = _restoreInputController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _statusIsError = true;
        _statusBanner = isArabic
            ? 'ألصق نص النسخة المشفرة (ATRA-VAULT-V1) أو ملف JSON أولاً.'
            : 'Paste your encrypted vault or JSON backup first.';
      });
      return;
    }

    setState(() {
      _isWorking = true;
      _statusBanner = null;
    });

    try {
      final summary = await EncryptedVaultService.restoreBackup(
        rawBackupInput: raw,
        passphrase: _restorePinController.text,
        currentWardrobe: controller.perfumes,
        onInsertPerfume: controller.addPerfume,
      );
      if (!mounted) return;
      setState(() {
        _isWorking = false;
        _statusIsError = false;
        _statusBanner = isArabic
            ? 'تمت الاستعادة بنجاح: أُضيف ${summary.restoredBottles} عطر و${summary.restoredWishlistItems} أمنية (تم تخطي ${summary.skippedDuplicateBottles} مكرر).'
            : 'Restored ${summary.restoredBottles} bottles & ${summary.restoredWishlistItems} wishes (${summary.skippedDuplicateBottles} duplicates skipped).';
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _isWorking = false;
        _statusIsError = true;
        _statusBanner = isArabic
            ? 'رمز فك التشفير غير صحيح أو نص النسخة غير مكتمل.'
            : 'Incorrect decryption PIN or corrupted backup text.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isWorking = false;
        _statusIsError = true;
        _statusBanner = isArabic
            ? 'حدث خطأ أثناء قراءة النسخة الاحتياطية.'
            : 'Error reading backup payload.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = SillageScope.of(context);
    final isAr = controller.strings.isArabic;
    final palette = SillageTheme.paletteOf(context);

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isAr
                ? 'السيادة والنسخ المشفر'
                : 'Privacy & Encrypted Vault',
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            // Sovereignty Charter Card
            LiquidGlassCard(
              ambientColor: palette.primaryAccent,
              isHighlighted: true,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        color: palette.accentText,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'خزانتك ملكك وحدك — بلا حسابات ولا قيود'
                              : 'Your Wardrobe Belongs Solely to You',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: palette.accentText,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SovereigntyBadge(
                          icon: Icons.person_off_outlined,
                          label: isAr ? '0 حسابات' : '0 Accounts',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SovereigntyBadge(
                          icon: Icons.visibility_off_outlined,
                          label: isAr ? '0 تتبع' : '0 Trackers',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SovereigntyBadge(
                          icon: Icons.airplanemode_active_rounded,
                          label: isAr ? '100% محلي' : '100% Offline',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (_statusBanner != null) ...[
              const SizedBox(height: 12),
              LiquidGlassCard(
                ambientColor:
                    _statusIsError ? palette.warningColor : palette.successColor,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      _statusIsError
                          ? Icons.error_outline_rounded
                          : Icons.check_circle_rounded,
                      color: _statusIsError
                          ? palette.warningColor
                          : palette.successColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusBanner!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: palette.primaryText,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Section 1: Encrypted Backup Export
            LiquidGlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        color: palette.accentText,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'تصدير نسخة احتياطية مشفرة'
                              : 'Export Encrypted Backup Vault',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isAr
                        ? 'احفظ نسخة كاملة من زجاجاتك (${controller.perfumes.length}) وأمنياتك مشفرة برمزك السري لنقلها إلى أي جوال آخر بأمان.'
                        : 'Export your ${controller.perfumes.length} bottles & wishlist encrypted with your personal PIN for safe transfer.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _encryptWithPin,
                    activeColor: palette.primaryAccent,
                    title: Text(
                      isAr
                          ? 'تشفير النسخة برمز سري (PIN)'
                          : 'Encrypt Backup With Personal PIN',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    onChanged: (v) => setState(() => _encryptWithPin = v),
                  ),
                  if (_encryptWithPin) ...[
                    const SizedBox(height: 6),
                    TextField(
                      controller: _exportPinController,
                      obscureText: _obscureExportPin,
                      decoration: InputDecoration(
                        labelText: isAr
                            ? 'رمز التشفير السري (4 أحرف أو أرقام فأكثر)'
                            : 'Encryption PIN / Passphrase (4+ chars)',
                        prefixIcon: const Icon(Icons.key_rounded),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscureExportPin = !_obscureExportPin,
                          ),
                          icon: Icon(
                            _obscureExportPin
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _isWorking
                        ? null
                        : () => _generateBackup(controller, isAr),
                    icon: const Icon(Icons.shield_rounded, size: 18),
                    label: Text(
                      _encryptWithPin
                          ? (isAr
                              ? 'توليد الخزنة المشفرة'
                              : 'Generate Encrypted Vault')
                          : (isAr
                              ? 'توليد نسخة JSON'
                              : 'Generate Plain JSON'),
                    ),
                  ),
                  if (_generatedVaultOutput != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.glassSurfaceStrong,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.specularBorderStart),
                      ),
                      child: Text(
                        _generatedVaultOutput!,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _copyGeneratedVault(isAr),
                            icon: const Icon(Icons.copy_rounded, size: 17),
                            label: Text(isAr ? 'نسخ الحزمة' : 'Copy Vault'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _shareGeneratedVault(isAr),
                            icon: const Icon(Icons.share_rounded, size: 17),
                            label: Text(isAr ? 'مشاركة / حفظ' : 'Share / Save'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Section 2: Restore Encrypted Vault or JSON
            LiquidGlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.restore_rounded,
                        color: palette.accentText,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'استعادة خزانة محفوظة'
                              : 'Restore Saved Wardrobe Vault',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _pasteFromClipboard,
                        icon: const Icon(Icons.content_paste_rounded, size: 16),
                        label: Text(isAr ? 'لصق' : 'Paste'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _restoreInputController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: isAr
                          ? 'نص الخزنة المشفرة (ATRA-VAULT-V1) أو JSON'
                          : 'Paste ATRA-VAULT-V1 or JSON backup',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _restorePinController,
                    obscureText: _obscureRestorePin,
                    decoration: InputDecoration(
                      labelText: isAr
                          ? 'رمز فك التشفير (اتركه فارغاً لملفات JSON غير المشفرة)'
                          : 'Decryption PIN (leave blank for plain JSON)',
                      prefixIcon: const Icon(Icons.lock_open_rounded),
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscureRestorePin = !_obscureRestorePin,
                        ),
                        icon: Icon(
                          _obscureRestorePin
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _isWorking
                        ? null
                        : () => _restoreVault(controller, isAr),
                    icon: const Icon(Icons.download_done_rounded, size: 18),
                    label: Text(
                      isAr
                          ? 'فك التشفير واستعادة العطور'
                          : 'Decrypt & Restore Wardrobe',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SovereigntyBadge extends StatelessWidget {
  const _SovereigntyBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = SillageTheme.paletteOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: palette.glassSurfaceStrong,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.specularBorderEnd),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: palette.accentText),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
