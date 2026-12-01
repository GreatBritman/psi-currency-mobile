import 'package:flutter_test/flutter_test.dart';
import 'package:psi_currency_mobile/domain/daily_rates.dart';
import 'package:psi_currency_mobile/domain/statistics.dart';

import 'support.dart';

List<Point> row(List<double> values) => [
  for (final (index, value) in values.indexed)
    Point(DateTime(2026, 11, index + 1), value),
];

void main() {
  test('минимум, максимум, среднее, изменение', () {
    final summary = PeriodSummary.of(row([20, 18, 25, 21]))!;
    expect(summary.lowest.value, 18);
    expect(summary.lowest.date, DateTime(2026, 11, 2));
    expect(summary.highest.value, 25);
    expect(summary.highest.date, DateTime(2026, 11, 3));
    expect(summary.average, 21);
    expect(summary.change, 1);
    expect(summary.percent, closeTo(5, 1e-9));
    expect(summary.trend, Trend.rising);
  });

  test('падение', () {
    final summary = PeriodSummary.of(row([20, 19]))!;
    expect(summary.percent, closeTo(-5, 1e-9));
    expect(summary.trend, Trend.falling);
  });

  test('без изменений: ровный ряд и возврат к началу', () {
    expect(PeriodSummary.of(row([20, 20, 20]))!.trend, Trend.flat);
    expect(PeriodSummary.of(row([20, 25, 20]))!.trend, Trend.flat);
  });

  test('изменение меньше показываемой точности', () {
    expect(PeriodSummary.of(row([20, 20.0009]))!.trend, Trend.flat);
    expect(PeriodSummary.of(row([20, 20.0011]))!.trend, Trend.rising);
  });

  test('пустой ряд', () => expect(PeriodSummary.of([]), isNull));

  test('одно значение', () {
    final summary = PeriodSummary.of(row([20]))!;
    expect([summary.change, summary.percent], [0, 0]);
    expect(summary.trend, Trend.flat);
  });

  group('ряд пары', () {
    final end = DateTime(2026, 12, 1);
    final history = {
      for (var i = 0; i < 40; i++)
        DateTime(2026, 12, 1 - i): table(DateTime(2026, 12, 1 - i), 20 + i / 10),
    };

    test('ровно 7 и 30 дней по возрастанию даты', () {
      final week = pairSeries(history, 'EUR', leu, end: end, length: 7);
      expect(week.first.date, DateTime(2026, 11, 25));
      expect(week.last.date, end);
      expect(week.last.value, 20);
      expect(pairSeries(history, 'EUR', leu, end: end, length: 30), hasLength(30));
    });

    test('пропущенные дни не выдумываются', () {
      final partial = {...history}..remove(DateTime(2026, 11, 28));
      expect(pairSeries(partial, 'EUR', leu, end: end, length: 7), hasLength(6));
    });

    test('переход на зимнее время не теряет день', () {
      final days = {
        for (var i = 20; i <= 31; i++)
          DateTime(2026, 10, i): table(DateTime(2026, 10, i), 20),
      };
      final series = pairSeries(days, 'EUR', leu, end: DateTime(2026, 10, 28), length: 7);
      expect(series.map((p) => p.date.day), [22, 23, 24, 25, 26, 27, 28]);
    });

    test('неизвестная валюта и пустая история', () {
      expect(pairSeries(history, 'XXX', leu, end: end, length: 7), isEmpty);
      expect(pairSeries({}, 'EUR', leu, end: end, length: 7), isEmpty);
    });

    test('курс пары и обратный курс', () {
      final rates = table(end, 20);
      expect(rates.pairRate('EUR', leu), 20);
      expect(rates.pairRate(leu, 'EUR'), 0.05);
      expect(rates.pairRate('EUR', 'EUR'), 1);
      expect(rates.pairRate('EUR', 'XXX'), isNull);
    });
  });

  test('число знаков растёт для мелких курсов', () {
    expect(digitsFor(20.15), 4);
    expect(digitsFor(0.1157), 5);
    expect(digitsFor(0.0057), 7);
    expect(digitsFor(0), 4);
  });
}
