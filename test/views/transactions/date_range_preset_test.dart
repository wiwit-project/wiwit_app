import 'package:flutter_test/flutter_test.dart';
import 'package:wiwit_app/views/transactions/date_range_preset.dart';

void main() {
  group('DateRangePreset.range', () {
    final now = DateTime(2026, 11, 30, 18, 45);

    void expectRange(DateRangePreset preset, DateTime start, DateTime end) {
      final range = preset.range(now);
      expect(range.start, start, reason: '${preset.name} start');
      expect(range.end, end, reason: '${preset.name} end');
    }

    test('uses calendar dates at midnight', () {
      expectRange(.today, DateTime(2026, 11, 30), DateTime(2026, 11, 30));
      expectRange(.yesterday, DateTime(2026, 11, 29), DateTime(2026, 11, 29));
    });

    test('includes today in rolling day counts', () {
      expectRange(.last7Days, DateTime(2026, 11, 24), DateTime(2026, 11, 30));
      expectRange(.last30Days, DateTime(2026, 11, 1), DateTime(2026, 11, 30));
      expectRange(.last90Days, DateTime(2026, 9, 2), DateTime(2026, 11, 30));
    });

    test('covers one year ending today', () {
      expectRange(.lastYear, DateTime(2025, 12, 1), DateTime(2026, 11, 30));
    });

    test('crosses month and year boundaries', () {
      final range = DateRangePreset.yesterday.range(DateTime(2026, 1, 1));
      expect(range.start, DateTime(2025, 12, 31));
      final leap = DateRangePreset.lastYear.range(DateTime(2028, 2, 29));
      expect(leap.start, DateTime(2027, 3, 1));
      expect(leap.end, DateTime(2028, 2, 29));
    });
  });
}
