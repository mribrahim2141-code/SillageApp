import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite/sqflite.dart';

import 'data/datasources/sillage_database.dart';
import 'data/repositories/sillage_repository_impl.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/state/sillage_controller.dart';
import 'ui/theme/sillage_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Gracefully ignore offline Google Fonts HTTP fetch errors so the app
  // never crashes offline and seamlessly uses its serif/sans fallback stack.
  PlatformDispatcher.instance.onError = (error, stack) {
    final msg = error.toString();
    if (msg.contains('google_fonts') ||
        msg.contains('SocketException') ||
        msg.contains('ClientException') ||
        msg.contains('Failed host lookup')) {
      return true;
    }
    return false;
  };

  final database = SillageDatabase();
  final repository = SillageRepositoryImpl(database);
  final controller = SillageController(repository: repository);
  await controller.initialize();

  final dbDir = await getDatabasesPath();
  final onboardingFlag = File('$dbDir/onboarding_v1_done.flag');
  final showOnboarding = !await onboardingFlag.exists();

  runApp(
    SillageApp(
      controller: controller,
      showOnboarding: showOnboarding,
    ),
  );
}

/// Root widget for SILLAGE (سيّاج).
class SillageApp extends StatefulWidget {
  const SillageApp({
    super.key,
    required this.controller,
    this.enableGoogleFonts = true,
    this.showOnboarding = false,
  });

  final SillageController controller;
  final bool enableGoogleFonts;
  final bool showOnboarding;

  @override
  State<SillageApp> createState() => _SillageAppState();
}

class _SillageAppState extends State<SillageApp> {
  late bool _onboardingCompleted;
  Locale? _overrideLocale;
  Locale? _lastControllerLocale;

  @override
  void initState() {
    super.initState();
    _onboardingCompleted = !widget.showOnboarding;
    _lastControllerLocale = widget.controller.locale;
  }

  Future<void> _completeOnboarding() async {
    try {
      final dbDir = await getDatabasesPath();
      final onboardingFlag = File('$dbDir/onboarding_v1_done.flag');
      await onboardingFlag.writeAsString('1');
    } catch (_) {
      // Proceed smoothly even if flag write fails.
    }
    if (mounted) {
      setState(() => _onboardingCompleted = true);
    }
  }

  void _toggleOnboardingLanguage(bool currentIsArabic) {
    setState(() {
      _overrideLocale =
          currentIsArabic ? const Locale('en') : const Locale('ar');
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return SillageScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (_lastControllerLocale != controller.locale) {
            _lastControllerLocale = controller.locale;
            _overrideLocale = null;
          }

          final effectiveLocale = _overrideLocale ?? controller.locale;
          final effectiveIsArabic = effectiveLocale.languageCode == 'ar';
          final effectiveDirection =
              effectiveIsArabic ? TextDirection.rtl : TextDirection.ltr;

          final theme = SillageTheme.build(
            isDark: controller.isDarkMode,
            isArabic: effectiveIsArabic,
            enableGoogleFonts: widget.enableGoogleFonts,
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: controller.strings.appTitle,
            locale: effectiveLocale,
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: theme,
            builder: (context, child) {
              return Directionality(
                textDirection: effectiveDirection,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: _onboardingCompleted
                ? const HomeShell()
                : OnboardingScreen(
                    isArabic: effectiveIsArabic,
                    onToggleLanguage: () =>
                        _toggleOnboardingLanguage(effectiveIsArabic),
                    onFinish: _completeOnboarding,
                  ),
          );
        },
      ),
    );
  }
}
