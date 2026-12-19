import 'package:dtu_notice_offline/services/ethiopian_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EthiopianCalendar', () {
    test('converts known Gregorian anchors accurately', () {
      // Meskerem 1, 2017 E.C. == 2024-09-11 G.C.
      final ec2017 = EthiopianCalendar.fromGregorian(DateTime(2024, 9, 11));
      expect(ec2017, const EthiopianDate(2017, 1, 1));
      expect(EthiopianCalendar.toGregorian(ec2017), DateTime(2024, 9, 11));

      // Meskerem 1, 2016 E.C. == 2023-09-12 G.C.
      final ec2016 = EthiopianCalendar.fromGregorian(DateTime(2023, 9, 12));
      expect(ec2016, const EthiopianDate(2016, 1, 1));
      expect(EthiopianCalendar.toGregorian(ec2016), DateTime(2023, 9, 12));

      // Today anchor: 2026-12-19 G.C. == Tahsas 10, 2019 E.C.
      final ecToday = EthiopianCalendar.fromGregorian(DateTime(2026, 12, 19));
      expect(ecToday, const EthiopianDate(2019, 4, 10));
      expect(EthiopianCalendar.toGregorian(ecToday), DateTime(2026, 12, 19));
    });

    test('handles Ethiopian leap year Pagume 6', () {
      expect(EthiopianCalendar.isEthiopianLeapYear(2015), isTrue);
      expect(EthiopianCalendar.daysInEthiopianMonth(2015, 13), 6);
      expect(EthiopianCalendar.isEthiopianLeapYear(2016), isFalse);
      expect(EthiopianCalendar.daysInEthiopianMonth(2016, 13), 5);

      final pagume6 = EthiopianCalendar.toGregorian(const EthiopianDate(2015, 13, 6));
      expect(pagume6, DateTime(2023, 9, 11));
    });

    test('converts standard EAT time <-> Ethiopian local clock', () {
      final eightAm = EthiopianCalendar.toEthiopianTime(8, 30);
      expect(eightAm.hour12, 2);
      expect(eightAm.minute, 30);
      expect(eightAm.period, EthiopianDayPeriod.morning);

      final roundTrip = EthiopianCalendar.toStandardTime24(eightAm);
      expect(roundTrip.hour24, 8);
      expect(roundTrip.minute, 30);

      final noon = EthiopianCalendar.toEthiopianTime(12, 0);
      expect(noon.hour12, 6);
      expect(noon.period, EthiopianDayPeriod.afternoon);
      expect(EthiopianCalendar.toStandardTime24(noon).hour24, 12);

      final sixAm = EthiopianCalendar.toEthiopianTime(6, 0);
      expect(sixAm.hour12, 12);
      expect(sixAm.period, EthiopianDayPeriod.morning);
    });
  });
}
