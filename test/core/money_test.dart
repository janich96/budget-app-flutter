import 'package:budget_app/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseMoney', () {
    test('accepts dot and comma as decimal separator', () {
      expect(parseMoney('12.5'), 12.5);
      expect(parseMoney('12,5'), 12.5);
    });

    test('ignores spaces, including non-breaking ones', () {
      expect(parseMoney('12 500'), 12500);
      expect(parseMoney('12 500,75'), 12500.75);
    });

    test('rounds to cents', () {
      expect(parseMoney('0.129'), 0.13);
    });

    test('returns null for empty or invalid input', () {
      expect(parseMoney(null), isNull);
      expect(parseMoney(''), isNull);
      expect(parseMoney('  '), isNull);
      expect(parseMoney('abc'), isNull);
      expect(parseMoney('1,2,3'), isNull);
    });
  });

  test('cents arithmetic avoids floating point drift', () {
    expect(0.1 + 0.2 == 0.3, isFalse);
    expect(fromCents(toCents(0.1) + toCents(0.2)), 0.3);
    expect(roundMoney(0.1 + 0.2), 0.3);
  });
}
