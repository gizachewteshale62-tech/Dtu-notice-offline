/// Immutable Ethiopian calendar date (`year`, `month` 1..13, `day` 1..30/5/6).
class EthiopianDate {
  const EthiopianDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  String get monthNameEnglish => EthiopianCalendar.englishMonths[month - 1];
  String get monthNameAmharic => EthiopianCalendar.amharicMonths[month - 1];

  String formatEnglish() => '$monthNameEnglish $day, $year E.C.';
  String formatAmharic() => '$monthNameAmharic $day፣ $year ዓ.ም.';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EthiopianDate &&
          other.year == year &&
          other.month == month &&
          other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

/// Day period for the traditional Ethiopian 12-hour clock.
enum EthiopianDayPeriod {
  morning('ጠዋት', 'Morning (06:00–11:59 EAT)', 6),
  afternoon('ከሰዓት', 'Afternoon (12:00–17:59 EAT)', 12),
  evening('ምሽት', 'Evening (18:00–23:59 EAT)', 18),
  night('ሌሊት', 'Night (00:00–05:59 EAT)', 0);

  const EthiopianDayPeriod(this.amharicLabel, this.englishLabel, this.baseHour24);

  final String amharicLabel;
  final String englishLabel;
  final int baseHour24;
}

/// Time representation in Ethiopian 12-hour clock (sunrise-based EAT).
class EthiopianTime {
  const EthiopianTime({
    required this.hour12,
    required this.minute,
    required this.period,
  });

  final int hour12;
  final int minute;
  final EthiopianDayPeriod period;

  String format() =>
      '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} ${period.amharicLabel}';
}

/// Pure-Dart JDN-based Ethiopian <-> Gregorian calendar & local time converter.
class EthiopianCalendar {
  EthiopianCalendar._();

  static const int _ethiopianEpochOffset = 1723856;

  static const List<String> englishMonths = <String>[
    'Meskerem',
    'Tikimt',
    'Hidar',
    'Tahsas',
    'Tir',
    'Yekatit',
    'Megabit',
    'Miazia',
    'Ginbot',
    'Sene',
    'Hamle',
    'Nehase',
    'Pagume',
  ];

  static const List<String> amharicMonths = <String>[
    'መስከረም',
    'ጥቅምት',
    'ኅዳር',
    'ታኅሣሥ',
    'ጥር',
    'የካቲት',
    'መጋቢት',
    'ሚያዝያ',
    'ግንቦት',
    'ሰኔ',
    'ሐምሌ',
    'ነሐሴ',
    'ጳጉሜን',
  ];

  /// In the Ethiopian calendar, a year has 6 Pagume days when `year % 4 == 3`.
  static bool isEthiopianLeapYear(int ethiopianYear) =>
      ethiopianYear % 4 == 3;

  static int daysInEthiopianMonth(int year, int month) {
    if (month < 1 || month > 13) {
      throw RangeError.range(month, 1, 13, 'month');
    }
    if (month <= 12) return 30;
    return isEthiopianLeapYear(year) ? 6 : 5;
  }

  static bool isValidEthiopianDate(int year, int month, int day) {
    if (year < 1 || month < 1 || month > 13) return false;
    return day >= 1 && day <= daysInEthiopianMonth(year, month);
  }

  /// Converts a Gregorian calendar date to Julian Day Number (JDN).
  static int gregorianToJdn(int year, int month, int day) {
    final a = (14 - month) ~/ 12;
    final y = year + 4800 - a;
    final m = month + (12 * a) - 3;
    return day +
        ((153 * m + 2) ~/ 5) +
        (365 * y) +
        (y ~/ 4) -
        (y ~/ 100) +
        (y ~/ 400) -
        32045;
  }

  /// Converts a Julian Day Number (JDN) to a Gregorian [DateTime] (UTC date).
  static DateTime jdnToGregorian(int jdn) {
    final a = jdn + 32044;
    final b = ((4 * a) + 3) ~/ 146097;
    final c = a - ((146097 * b) ~/ 4);
    final d = ((4 * c) + 3) ~/ 1461;
    final e = c - ((1461 * d) ~/ 4);
    final m = ((5 * e) + 2) ~/ 153;
    final day = e - ((153 * m + 2) ~/ 5) + 1;
    final month = m + 3 - (12 * (m ~/ 10));
    final year = (100 * b) + d - 4800 + (m ~/ 10);
    return DateTime(year, month, day);
  }

  /// Converts an Ethiopian calendar date to Julian Day Number (JDN).
  static int ethiopianToJdn(int year, int month, int day) {
    return _ethiopianEpochOffset +
        365 +
        (365 * (year - 1)) +
        (year ~/ 4) +
        (30 * month) +
        day -
        31;
  }

  /// Converts a Julian Day Number (JDN) to an [EthiopianDate].
  static EthiopianDate jdnToEthiopian(int jdn) {
    final r = (jdn - _ethiopianEpochOffset) % 1461;
    final n = (r % 365) + (365 * (r ~/ 1460));
    final year =
        (4 * ((jdn - _ethiopianEpochOffset) ~/ 1461)) + (r ~/ 365) - (r ~/ 1460);
    final month = (n ~/ 30) + 1;
    final day = (n % 30) + 1;
    return EthiopianDate(year, month, day);
  }

  static EthiopianDate fromGregorian(DateTime date) =>
      jdnToEthiopian(gregorianToJdn(date.year, date.month, date.day));

  static DateTime toGregorian(EthiopianDate date) {
    if (!isValidEthiopianDate(date.year, date.month, date.day)) {
      throw ArgumentError('Invalid Ethiopian date: $date');
    }
    return jdnToGregorian(ethiopianToJdn(date.year, date.month, date.day));
  }

  /// Converts standard 24-hour local EAT time to Ethiopian 12-hour clock time.
  static EthiopianTime toEthiopianTime(int hour24, int minute) {
    final h = ((hour24 % 24) + 24) % 24;
    final m = minute.clamp(0, 59);
    final ethHour24 = (h + 18) % 24;
    final rawHour12 = ethHour24 % 12;
    final hour12 = rawHour12 == 0 ? 12 : rawHour12;

    final EthiopianDayPeriod period;
    if (h >= 6 && h < 12) {
      period = EthiopianDayPeriod.morning;
    } else if (h >= 12 && h < 18) {
      period = EthiopianDayPeriod.afternoon;
    } else if (h >= 18) {
      period = EthiopianDayPeriod.evening;
    } else {
      period = EthiopianDayPeriod.night;
    }

    return EthiopianTime(hour12: hour12, minute: m, period: period);
  }

  /// Converts Ethiopian 12-hour clock time to standard 24-hour EAT `(hour, minute)`.
  static ({int hour24, int minute}) toStandardTime24(EthiopianTime time) {
    final hourOffset = time.hour12 % 12;
    final hour24 = (time.period.baseHour24 + hourOffset) % 24;
    return (hour24: hour24, minute: time.minute.clamp(0, 59));
  }
}
