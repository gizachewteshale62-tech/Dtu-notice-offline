import 'dart:convert';

import 'package:dtu_notice_offline/services/ics_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IcsExporter', () {
    test('generates valid UTF-8 RFC 5545 event with Amharic text', () {
      final ics = IcsExporter.buildEventIcs(
        summary: 'የማጠቃለያ ፈተና, Final Exam; DTU',
        description: 'Line 1\nLine 2 በደብረ ታቦር ዩኒቨርሲቲ',
        startLocal: DateTime(2026, 12, 20, 8, 30),
        uid: 'test-uid-1',
      );

      expect(ics, contains('BEGIN:VCALENDAR\r\n'));
      expect(ics, contains('BEGIN:VEVENT\r\n'));
      expect(ics, contains('UID:test-uid-1\r\n'));
      expect(ics, contains('DTSTART:20261220T083000\r\n'));
      expect(ics, contains('DTEND:20261220T093000\r\n'));
      expect(ics, contains(r'Final Exam\; DTU'));
      expect(ics, contains(r'Line 1\nLine 2'));
      expect(ics, contains('END:VCALENDAR\r\n'));

      final bytes = IcsExporter.encodeUtf8(ics);
      expect(utf8.decode(bytes), equals(ics));
    });
  });
}
