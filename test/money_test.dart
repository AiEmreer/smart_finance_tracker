import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_tracker/money.dart';

void main() {
  test('Turkish currency, decimal and thousands', () {
    expect(parseMoney('1.250,50'), 1250.5);
    expect(parseMoney('45,50'), 45.5);
    expect(parseMoney('45.50'), 45.5);
    expect(parseMoney('1.250'), 1250);
    expect(parseMoney('0', allowZero: true), 0);
    for (final s in ['0', '-1', 'NaN', 'Infinity', '1e3', '1.23.4', '']) {
      expect(parseMoney(s), isNull);
    }
  });
  test('Voice amount chooses currency instead of quantity, ambiguous requests review', () {
    expect(extractVoiceAmount('2 kahveye 90 TL verdim'), 90);
    expect(extractVoiceAmount('12 numaralı otobüse 35 TL verdim'), 35);
    expect(extractVoiceAmount('Kiraya 1.250,50 TL verdim'), 1250.5);
    expect(extractVoiceAmount('markete 85 lira verdim'), 85);
    expect(extractVoiceAmount('45,50'), 45.5);
    expect(extractVoiceAmount('2 kahve 90'), isNull);
    expect(extractVoiceAmount('20 TL ve 50 TL'), isNull);
  });
}
