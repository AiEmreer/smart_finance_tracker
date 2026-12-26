import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_tracker/categories.dart';

void main() {
  test('Every requested bill type is an independent expense category', () {
    expect(
      expenseCategories,
      containsAll([
        'Kira',
        'Elektrik Faturası',
        'Su Faturası',
        'Telefon Faturası',
        'Doğalgaz Faturası',
        'İnternet Faturası',
        'Diğer Faturalar',
      ]),
    );
    expect(expenseCategories.toSet().length, expenseCategories.length);
  });

  test(
    'Voice entry suggests the specific bill instead of generic Faturalar',
    () {
      const cases = {
        'Kiraya 12000 TL verdim': 'Kira',
        'ELEKTRİK faturası 350 TL': 'Elektrik Faturası',
        'Su faturasına 120 lira verdim': 'Su Faturası',
        'telefon faturam 500 TL': 'Telefon Faturası',
        'Doğal gaz faturası 250 TL': 'Doğalgaz Faturası',
        'İNTERNET faturası 600 lira': 'İnternet Faturası',
        'fatura ödedim 200 TL': 'Diğer Faturalar',
        'marketten su aldım 20 TL': 'Alışveriş',
        'kahveye 90 TL verdim': 'Yemek',
        'otobüs 35 TL': 'Ulaşım',
      };
      for (final entry in cases.entries) {
        expect(categoryFromSpeech(entry.key), entry.value, reason: entry.key);
      }
    },
  );
}
