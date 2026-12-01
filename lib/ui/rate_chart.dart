import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../domain/calendar.dart';
import '../domain/statistics.dart';

/// Линейный график курса по дням. Пропущенные дни остаются на оси.
class RateChart extends StatelessWidget {
  const RateChart(this.points, {super.key});

  final List<Point> points;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final start = points.first.date;
    double x(Point point) => _daysBetween(start, point.date).toDouble();

    final values = points.map((point) => point.value);
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    // Ровный ряд иначе дал бы ось нулевой высоты.
    final pad = high > low ? (high - low) * 0.15 : (high == 0 ? 1.0 : high * 0.01);
    // Общий шаг: линии сетки должны совпадать с подписями.
    final step = (high - low + 2 * pad) / 4;
    final digits = digitsFor(high);
    final width = x(points.last) < 1 ? 1.0 : x(points.last);
    final labels = TextStyle(fontSize: 11, color: colors.onSurfaceVariant);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: width,
        minY: low - pad,
        maxY: high + pad,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: step,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colors.outlineVariant, strokeWidth: 0.6),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 62,
              interval: step,
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, _) =>
                  Text(value.toStringAsFixed(digits), style: labels),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: width <= 7 ? 2 : 7,
              maxIncluded: false,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  formatShortDate(shiftDays(start, value.round())),
                  style: labels,
                ),
              ),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  '${formatShortDate(shiftDays(start, spot.x.round()))}\n'
                  '${spot.y.toStringAsFixed(digits)}',
                  const TextStyle(color: Colors.white),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final point in points) FlSpot(x(point), point.value)],
            color: colors.primary,
            barWidth: 2.5,
            dotData: FlDotData(show: points.length <= 7),
            belowBarData: BarAreaData(
              show: true,
              color: colors.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }

  static int _daysBetween(DateTime a, DateTime b) => DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}
