import 'package:flutter_test/flutter_test.dart';
import 'package:wiwit_app/shared/models/frankfurter_api/rates/rate_response.dart';

void main() {
  test('parses a rate', () {
    final rate = RateResponse.fromJson({
      'date': '2026-12-14',
      'base': 'JPY',
      'quote': 'MYR',
      'rate': 0.025831,
    });

    expect(rate.date, DateTime(2026, 12, 14));
    expect(rate.base, 'JPY');
    expect(rate.quote, 'MYR');
    expect(rate.rate, 0.025831);
  });

  test('parses a whole number rate', () {
    final rate = RateResponse.fromJson({
      'date': '2026-12-14',
      'base': 'USD',
      'quote': 'USD',
      'rate': 1,
    });

    expect(rate.rate, 1.0);
  });
}
