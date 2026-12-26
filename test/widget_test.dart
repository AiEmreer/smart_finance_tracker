import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_finance_tracker/main.dart';

Future<void> openApp(
  WidgetTester tester, [
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  await tester.pumpWidget(const FinanceApp());
  expect(find.text('Emre Erginler.'), findsOneWidget);
  await tester.pump(const Duration(seconds: 12));
  await tester.pumpAndSettle();
}

String remaining(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('remainingBudget'))).data!;
Future<void> tapLabel(WidgetTester tester, String label) async {
  final f = find.text(label);
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Brand splash and fresh budget start at zero', (tester) async {
    await openApp(tester);
    expect(remaining(tester), '0,00 TL');
    expect(find.text('Finans Takibim'), findsOneWidget);
  });

  testWidgets('Brand name remains visible for 12 seconds and can be skipped', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FinanceApp());
    expect(find.text('Emre Erginler.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 11));
    expect(find.text('Emre Erginler.'), findsOneWidget);
    expect(find.text('Finans Takibim'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Finans Takibim'), findsOneWidget);
    expect(find.text('Emre Erginler.'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const FinanceApp());
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();
    expect(find.text('Finans Takibim'), findsOneWidget);
  });

  testWidgets(
    'Separate bills are selectable and legacy records retain their category',
    (tester) async {
      final date = DateTime.now().toIso8601String();
      await openApp(tester, {
        'expenses': jsonEncode([
          {
            'amount': 100,
            'category': 'Faturalar',
            'description': 'Eski kayıt',
            'date': date,
          },
        ]),
      });
      await tapLabel(tester, 'Harcama Ekle');
      await tester.enterText(find.byType(TextFormField), '350');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elektrik Faturası').last);
      await tester.pumpAndSettle();
      await tapLabel(tester, 'Kaydet');
      final prefs = await SharedPreferences.getInstance();
      final records = jsonDecode(prefs.getString('expenses')!) as List;
      expect(records.first['category'], 'Faturalar');
      expect(records.last['category'], 'Elektrik Faturası');
      expect(records.last['amount'], 350);
    },
  );

  testWidgets('Existing budget is retained; zero saves and reloads', (
    tester,
  ) async {
    await openApp(tester, {'monthlyBudget': 1250.0});
    expect(remaining(tester), '1250,00 TL');
    await tester.tap(find.byTooltip('Bütçeyi Değiştir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '-1');
    await tapLabel(tester, 'Kaydet');
    expect(find.text('Geçerli bir tutar giriniz.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '0');
    await tapLabel(tester, 'Kaydet');
    expect(remaining(tester), '0,00 TL');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('monthlyBudget'), 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const FinanceApp());
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    expect(remaining(tester), '0,00 TL');
  });

  testWidgets('Manual expense validation and persistence', (tester) async {
    await openApp(tester);
    await tapLabel(tester, 'Harcama Ekle');
    await tester.enterText(find.byType(TextFormField), '0');
    await tapLabel(tester, 'Kaydet');
    expect(find.text('Geçerli bir tutar giriniz.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '85');
    await tapLabel(tester, 'Kaydet');
    expect(remaining(tester), '-85,00 TL');
    final prefs = await SharedPreferences.getInstance();
    final data = jsonDecode(prefs.getString('expenses')!) as List;
    expect(data.single['amount'], 85);
  });

  testWidgets('Income entry persists and adjusts monthly balance', (
    tester,
  ) async {
    await openApp(tester);
    await tapLabel(tester, 'Gelir Ekle');
    await tester.enterText(find.byType(TextFormField), '1250,50');
    await tapLabel(tester, 'Kaydet');
    final prefs = await SharedPreferences.getInstance();
    final data = jsonDecode(prefs.getString('incomes')!) as List;
    expect(data.single['amount'], 1250.5);
    expect(find.text('1250,50 TL'), findsWidgets);
  });

  testWidgets('Existing income edits preserve date and delete persists', (
    tester,
  ) async {
    final date = DateTime(2025, 12, 3).toIso8601String();
    await openApp(tester, {
      'monthlyBudget': 1250.0,
      'incomes': jsonEncode([
        {
          'amount': 100,
          'category': 'Burs',
          'description': 'Örnek',
          'date': date,
        },
      ]),
    });
    await tester.ensureVisible(find.byTooltip('Gelir işlemleri'));
    await tester.tap(find.byTooltip('Gelir işlemleri'));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Düzenle');
    await tester.enterText(find.byType(TextFormField), '200');
    await tapLabel(tester, 'Kaydet');
    final prefs = await SharedPreferences.getInstance();
    final data = jsonDecode(prefs.getString('incomes')!) as List;
    expect(data.single['amount'], 200);
    expect(data.single['date'], date);
    await tester.ensureVisible(find.byTooltip('Gelir işlemleri'));
    await tester.tap(find.byTooltip('Gelir işlemleri'));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Sil');
    await tapLabel(tester, 'İptal');
    expect((jsonDecode(prefs.getString('incomes')!) as List).length, 1);
    await tester.tap(find.byTooltip('Gelir işlemleri'));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Sil');
    await tapLabel(tester, 'Sil');
    expect(jsonDecode(prefs.getString('incomes')!), isEmpty);
  });

  testWidgets('Corrupt data is not overwritten and entry is disabled', (
    tester,
  ) async {
    await openApp(tester, {'expenses': 'invalid json'});
    expect(find.text('Kayıtlar okunamadı. Veriler silinmedi.'), findsOneWidget);
    expect(find.text('Harcama Ekle'), findsNothing);
    expect(
      (await SharedPreferences.getInstance()).getString('expenses'),
      'invalid json',
    );
  });

  testWidgets('Voice disclaimer can be declined without saving', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Sesli Harcama'));
    await tester.pumpAndSettle();
    expect(find.text('Sesli harcama girişi'), findsOneWidget);
    await tapLabel(tester, 'Vazgeç');
    expect(
      (await SharedPreferences.getInstance()).getString('expenses'),
      isNull,
    );
    expect(find.text('Harcama Ekle'), findsOneWidget);
  });

  testWidgets('Compact phone layout and privacy page', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openApp(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Gizlilik Politikası'));
    await tester.pumpAndSettle();
    expect(find.text('Gizlilik Politikası'), findsOneWidget);
  });
}
