import 'dart:math' as math;

import 'calendar.dart';
import 'daily_rates.dart';

/// Значение показателя в один день.
class Point {
  const Point(this.date, this.value);

  final DateTime date;
  final double value;
}

enum Trend { rising, falling, flat }

/// Сводка по ряду значений за период.
class PeriodSummary {
  const PeriodSummary._({
    required this.lowest,
    required this.highest,
    required this.average,
    required this.change,
    required this.percent,
    required this.trend,
  });

  final Point lowest;
  final Point highest;
  final double average;
  final double change;
  final double percent;
  final Trend trend;

  /// Изменение меньше этой доли процента на экране выглядит как 0.00 %.
  static const flatThreshold = 0.005;

  /// null для пустого ряда: показывать нечего.
  static PeriodSummary? of(List<Point> points) {
    if (points.isEmpty) return null;
    var lowest = points.first;
    var highest = points.first;
    var sum = 0.0;
    for (final point in points) {
      if (point.value < lowest.value) lowest = point;
      if (point.value > highest.value) highest = point;
      sum += point.value;
    }
    final start = points.first.value;
    final change = points.last.value - start;
    final percent = start == 0 ? 0.0 : change / start * 100;
    final trend = percent.abs() < flatThreshold
        ? Trend.flat
        : (percent > 0 ? Trend.rising : Trend.falling);
    return PeriodSummary._(
      lowest: lowest,
      highest: highest,
      average: sum / points.length,
      change: change,
      percent: percent,
      trend: trend,
    );
  }
}

/// Ряд курса пары за [length] календарных дней, заканчивая днём [end].
List<Point> pairSeries(
  Map<DateTime, DailyRates> history,
  String from,
  String to, {
  required DateTime end,
  required int length,
}) {
  final last = dateOnly(end);
  return [
    for (var back = length - 1; back >= 0; back--)
      if (history[shiftDays(last, -back)]?.pairRate(from, to) case final rate?)
        Point(shiftDays(last, -back), rate),
  ];
}

/// Число знаков, при котором разница внутри ряда видна.
int digitsFor(double value) {
  if (value <= 0) return 4;
  final magnitude = (math.log(value) / math.ln10).floor();
  return magnitude >= 0 ? 4 : math.min(4 - magnitude, 8);
}
