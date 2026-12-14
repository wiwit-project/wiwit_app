import 'package:flutter_test/flutter_test.dart';
import 'package:wiwit_app/shared/models/currency.dart';

void main() {
  test('finds a currency by ISO code, ignoring case', () {
    expect(Currency.fromIsoCode('MYR'), Currency.myr);
    expect(Currency.fromIsoCode('myr'), Currency.myr);
    expect(Currency.myr.symbol, 'RM');
    expect(Currency.myr.currencyName, 'Malaysian Ringgit');
  });

  test('returns null for an unknown ISO code', () {
    expect(Currency.fromIsoCode('ZZZ'), isNull);
  });

  test('renames codes that clash with Dart keywords', () {
    expect(Currency.tryCurrency.isoCode, 'TRY');
  });
}
