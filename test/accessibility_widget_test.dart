import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sillage_app/data/datasources/sillage_database.dart';
import 'package:sillage_app/data/repositories/sillage_repository_impl.dart';
import 'package:sillage_app/main.dart';
import 'package:sillage_app/ui/state/sillage_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<(SillageDatabase, SillageController)> createInitializedController() async {
    final db = SillageDatabase(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final repo = SillageRepositoryImpl(db);
    final controller = SillageController(repository: repo);
    await controller.initialize();
    return (db, controller);
  }

  testWidgets(
    'SILLAGE passes tap target & label accessibility guidelines across tabs and RTL/LTR themes',
    (tester) async {
      final (db, controller) = await createInitializedController();
      addTearDown(() async {
        await db.close();
        controller.dispose();
      });

      final semanticsHandle = tester.ensureSemantics();
      addTearDown(semanticsHandle.dispose);

      await tester.pumpWidget(
        SillageApp(
          controller: controller,
          enableGoogleFonts: false,
        ),
      );
      await tester.pumpAndSettle();

      // Default locale is Arabic (RTL) and Dark Glass mode
      expect(controller.isArabic, isTrue);
      expect(controller.isDarkMode, isTrue);
      expect(controller.textDirection, TextDirection.rtl);
      expect(find.text('سيّاج'), findsOneWidget);

      // Verify accessibility guidelines on Wardrobe (Dark Mode, Arabic RTL)
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // Navigate to Layer Lab tab
      await tester.tap(find.text('المختبر'));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // Navigate to Daily Scent Advisor tab
      await tester.tap(find.text('اليوم'));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // Navigate to Settings tab and switch to English (LTR) + Alabaster Light Glass
      await tester.tap(find.text('الإعدادات'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('English (LTR)'));
      await tester.tap(find.text('English (LTR)'));
      await tester.pumpAndSettle();
      expect(controller.isArabic, isFalse);
      expect(controller.textDirection, TextDirection.ltr);
      expect(find.text('Settings'), findsOneWidget);

      await tester.ensureVisible(find.text('Alabaster Silk (Light Glass)'));
      await tester.tap(find.text('Alabaster Silk (Light Glass)'));
      await tester.pumpAndSettle();
      expect(controller.isDarkMode, isFalse);

      // Verify guidelines in Light Glass + English LTR mode
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    },
  );
}
