import 'package:flutter_test/flutter_test.dart';
import 'package:solarisv2/widgets/calendar_dropdown.dart';

void main() {
  group('formatDateDmy', () {
    test('formats DateTime as DD-MM-YYYY', () {
      expect(formatDateDmy(DateTime(2026, 12, 5)), '05-12-2026');
    });

    test('returns fallback when null', () {
      expect(formatDateDmy(null, fallback: 'Select date'), 'Select date');
    });
  });

  group('formatDateDmyFromString', () {
    test('converts DD/MM/YYYY to DD-MM-YYYY', () {
      expect(formatDateDmyFromString('8/12/2026'), '08-12-2026');
    });

    test('converts ISO YYYY-MM-DD to DD-MM-YYYY', () {
      expect(formatDateDmyFromString('2026-12-21'), '21-12-2026');
    });
  });
}
