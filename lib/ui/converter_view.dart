import 'package:flutter/material.dart';

import '../domain/amount.dart';
import '../domain/calendar.dart';
import '../domain/statistics.dart';
import 'pair_picker.dart';
import 'rates_model.dart';

class ConverterView extends StatefulWidget {
  const ConverterView(this.model, {super.key});

  final RatesModel model;

  @override
  State<ConverterView> createState() => _ConverterViewState();
}

class _ConverterViewState extends State<ConverterView> {
  final _amount = TextEditingController(text: '100');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final latest = model.latest!;
    final check = checkAmount(_amount.text);
    final rate = latest.pairRate(model.from, model.to);
    final text = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: model.refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Сумма', errorText: check.problem),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          PairPicker(model),
          const SizedBox(height: 24),
          if (check.value case final amount? when rate != null) ...[
            Text(
              '${formatMoney(amount * rate)} ${model.to}',
              key: const Key('result'),
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
            const SizedBox(height: 8),
          ],
          if (rate != null)
            Text(
              '1 ${model.from} = ${rate.toStringAsFixed(digitsFor(rate))} ${model.to}',
              textAlign: TextAlign.center,
            )
          else
            const Text(
              'Для этой валюты нет курса, выберите другую.',
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 24),
          Text(
            'Курс на ${formatDate(latest.date)}\n'
            'Источник: Национальный банк Молдовы',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Два знака, для малых сумм больше, чтобы не показать 0.00.
String formatMoney(double value) {
  final digits = value > 0 && value < 0.01 ? digitsFor(value) : 2;
  final parts = value.toStringAsFixed(digits).split('.');
  final grouped = parts[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]} ',
  );
  return '$grouped.${parts[1]}';
}
