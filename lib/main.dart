import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/datasources/sillage_database.dart';
import 'data/repositories/sillage_repository_impl.dart';
import 'ui/screens/home_shell.dart';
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

  runApp(SillageApp(controller: controller));
}

/// Root widget for SILLAGE (سيّاج).
class SillageApp extends StatelessWidget {
  const SillageApp({
    super.key,
    required this.controller,
    this.enableGoogleFonts = true,
  });

  final SillageController controller;
  final bool enableGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return SillageScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final theme = SillageTheme.build(
            isDark: controller.isDarkMode,
            isArabic: controller.isArabic,
            enableGoogleFonts: enableGoogleFonts,
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: controller.strings.appTitle,
            locale: controller.locale,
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
                textDirection: controller.textDirection,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
