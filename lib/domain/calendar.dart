/// Календарные дни без времени суток.
DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

/// Сдвиг на целое число дней; переход на летнее время на него не влияет.
DateTime shiftDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String _two(int value) => value.toString().padLeft(2, '0');

String formatDate(DateTime date) => '${_two(date.day)}.${_two(date.month)}.${date.year}';

String formatShortDate(DateTime date) => '${_two(date.day)}.${_two(date.month)}';

String formatMoment(DateTime moment) =>
    '${formatDate(moment)} ${_two(moment.hour)}:${_two(moment.minute)}';
