// Renders actual Flutter widgets with synthetic data, not a physical Android screenshot.
// Run: CUZDANIM_RENDER_PREVIEWS=1 flutter test --no-pub test/store_previews_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_finance_tracker/main.dart';

void main() {
  testWidgets('Render Play listing previews from actual app UI', (
    tester,
  ) async {
    final font =
        Platform.environment['CUZDANIM_PREVIEW_FONT'] ??
        '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';
    final loader = FontLoader('Roboto')
      ..addFont(
        Future.value(ByteData.sublistView(File(font).readAsBytesSync())),
      );
    await loader.load();
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final icons =
        Platform.environment['CUZDANIM_ICONS_FONT'] ??
        '${flutterRoot ?? '../tools/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(ByteData.sublistView(File(icons).readAsBytesSync())),
      );
    await iconLoader.load();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final date = DateTime.now().toIso8601String();
    SharedPreferences.setMockInitialValues({
      'monthlyBudget': 3500.0,
      'incomes': jsonEncode([
        {
          'amount': 4800.0,
          'category': 'Harçlık',
          'description': 'Örnek gelir',
          'date': date,
        },
      ]),
      'expenses': jsonEncode([
        {
          'amount': 175.0,
          'category': 'Yemek',
          'description': 'Örnek öğle yemeği',
          'date': date,
        },
        {
          'amount': 85.0,
          'category': 'Ulaşım',
          'description': 'Örnek ulaşım',
          'date': date,
        },
        {
          'amount': 290.0,
          'category': 'Alışveriş',
          'description': 'Örnek market',
          'date': date,
        },
      ]),
    });
    const key = Key('preview');
    await tester.pumpWidget(
      const RepaintBoundary(key: key, child: FinanceApp()),
    );
    Future<void> capture(String name) async {
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(key),
        );
        final image = await boundary.toImage(pixelRatio: 3);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/store-previews').createSync(recursive: true);
        File('build/store-previews/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/brand_logo.png'),
        tester.element(find.byType(Image)),
      );
    });
    await tester.pump(const Duration(milliseconds: 200));
    await capture('01-opening');
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    await capture('02-dashboard');
    await tester.tap(find.text('Harcama Ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '85,00');
    await tester.pumpAndSettle();
    await capture('03-expense');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await capture('04-bill-categories');
  }, skip: Platform.environment['CUZDANIM_RENDER_PREVIEWS'] != '1');
}
