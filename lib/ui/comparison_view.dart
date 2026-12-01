import 'package:flutter/material.dart';

import '../domain/calendar.dart';
import '../domain/statistics.dart';
import 'pair_picker.dart';
import 'rate_chart.dart';
import 'rates_model.dart';

/// Динамика пары за период: график и статистика.
class ComparisonView extends StatelessWidget {
  const ComparisonView(this.model, {required this.length, super.key});

  final RatesModel model;
  final int length;

  @override
  Widget build(BuildContext context) {
    final points = model.series(length);
    final summary = PeriodSummary.of(points);
    return RefreshIndicator(
      onRefresh: model.refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PairPicker(model),
          const SizedBox(height: 20),
          if (summary == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Для этой пары нет данных за период.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            SizedBox(
              height: 220,
              // Поле справа, чтобы подпись последней даты не обрезалась.
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: RateChart(points),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${formatDate(points.first.date)} – ${formatDate(points.last.date)}, '
              'дней с данными: ${points.length} из $length',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            _TrendCard(summary),
            _Statistics(summary, unit: model.to),
            const SizedBox(height: 8),
            Text(
              'В выходные и праздники банк не меняет курс, поэтому график горизонтален.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard(this.summary);

  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (icon, title, color) = switch (summary.trend) {
      Trend.rising => (
        Icons.trending_up,
        'Рост',
        dark ? Colors.green.shade300 : Colors.green.shade800,
      ),
      Trend.falling => (
        Icons.trending_down,
        'Падение',
        dark ? Colors.red.shade300 : Colors.red.shade800,
      ),
      Trend.flat => (
        Icons.trending_flat,
        'Без изменений',
        Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    };
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text('Тенденция: $title', style: TextStyle(color: color)),
      ),
    );
  }
}

class _Statistics extends StatelessWidget {
  const _Statistics(this.summary, {required this.unit});

  final PeriodSummary summary;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final digits = digitsFor(summary.average);
    String number(double value) => value.toStringAsFixed(digits);
    String signed(double value, int digits) {
      final text = value.toStringAsFixed(digits);
      // «-0.00» после округления выглядит как падение.
      if (double.parse(text) == 0) return text.replaceFirst('-', '');
      return value > 0 ? '+$text' : text;
    }

    final rows = [
      (
        'Минимум',
        '${number(summary.lowest.value)} $unit (${formatShortDate(summary.lowest.date)})',
      ),
      (
        'Максимум',
        '${number(summary.highest.value)} $unit (${formatShortDate(summary.highest.date)})',
      ),
      ('Среднее', '${number(summary.average)} $unit'),
      ('Изменение', '${signed(summary.change, digits)} $unit'),
      ('Изменение, %', '${signed(summary.percent, 2)} %'),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final (name, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Text(name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
