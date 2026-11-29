const _daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

/// Calendar helpers on [DateTime].
///
/// The returned dates are in local time.
extension UnaDateTime on DateTime {
  /// Whether the year [value] is a leap year. It does not read this date.
  bool isLeapYear(int value) =>
      value % 400 == 0 || (value % 4 == 0 && value % 100 != 0);

  /// The number of days in the month of this date.
  int get daysInMonth {
    var result = _daysInMonth[month - 1];
    if (month == 2 && isLeapYear(year)) result++;
    return result;
  }

  /// Whether [other] has the same year, month and day as this date.
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Whether [other] is on the same day as this date, or this date is after
  /// [other].
  bool isSameDayOrGreater(DateTime other) => isSameDay(other) || isAfter(other);

  /// Whether [other] is on the same day as this date, or this date is before
  /// [other].
  bool isSameDayOrLower(DateTime other) => isSameDay(other) || isBefore(other);

  /// This date at midnight.
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// The first day of the month of this date, at midnight.
  DateTime get startOfMonth {
    return DateTime(year, month);
  }

  /// The last day of the month of this date, at midnight.
  DateTime get endOfMonth {
    return DateTime(year, month, daysInMonth);
  }

  /// The day before this date, at the same time of day, in local time.
  DateTime get previousDay => _addDays(-1);

  /// The day after this date, at the same time of day, in local time.
  DateTime get nextDay => _addDays(1);

  /// This date [days] days away, at the same time of day, in local time.
  DateTime _addDays(int days) => DateTime(
    year,
    month,
    day + days,
    hour,
    minute,
    second,
    millisecond,
    microsecond,
  );

  /// The date [days] days from this one, at midnight in local time.
  DateTime addDays(int days) => DateTime(year, month, day + days);

  /// The same day and time in the previous month, with the day clamped to
  /// that month's length: March 31 gives February 28 (29 in a leap year).
  DateTime get previousMonth => _addMonths(-1);

  /// The same day and time in the next month, with the day clamped to that
  /// month's length: January 31 gives February 28 (29 in a leap year).
  DateTime get nextMonth => _addMonths(1);

  /// This date [months] months away, with the day clamped to the target
  /// month's length: Jan 31 + 1 month is Feb 28 (29), not Mar 3.
  DateTime _addMonths(int months) {
    final first = DateTime(year, month + months);
    final lastDay = first.daysInMonth;
    return DateTime(
      first.year,
      first.month,
      day > lastDay ? lastDay : day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );
  }

  /// The ISO 8601 week number [1..53].
  ///
  /// Algorithm from https://en.wikipedia.org/wiki/ISO_week_date#Algorithms
  int get weekNumber {
    // Add 10 to always compare with January 4th, which is always in week 1
    // Add 7 to index weeks starting with 1 instead of 0
    final woy = (ordinalDate - weekday + 10) ~/ 7;

    // If the week number equals zero, it means that the given date belongs to
    // the preceding (week-based) year.
    if (woy == 0) {
      // The 28th of December is always in the last week of the year
      return DateTime(year - 1, 12, 28).weekNumber;
    }

    // If the week number equals 53, one must check that the date is not
    // actually in week 1 of the following year
    if (woy == 53 &&
        DateTime(year).weekday != DateTime.thursday &&
        DateTime(year, 12, 31).weekday != DateTime.thursday) {
      return 1;
    }

    return woy;
  }

  /// The ordinal date, the number of days since December 31st the previous
  /// year.
  ///
  /// January 1st has the ordinal date 1
  ///
  /// December 31st has the ordinal date 365, or 366 in leap years
  int get ordinalDate {
    const offsets = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    return offsets[month - 1] + day + (isLeapYear(year) && month > 2 ? 1 : 0);
  }

  /// Returns the day of the month with its English ordinal suffix, for example
  /// `1st`, `2nd` or `11th`.
  String getOrdinalDay() {
    if (day >= 11 && day <= 13) {
      return '${day}th';
    }
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }
}
