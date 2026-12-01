import 'package:flutter/material.dart';

import 'rates_model.dart';

/// Выбор пары валют, общий для всех экранов.
class PairPicker extends StatelessWidget {
  const PairPicker(this.model, {super.key});

  final RatesModel model;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _menu('Из валюты', model.from, (code) => model.choose(from: code)),
        ),
        IconButton(
          tooltip: 'Поменять местами',
          onPressed: model.swap,
          icon: const Icon(Icons.swap_horiz),
        ),
        Expanded(child: _menu('В валюту', model.to, (code) => model.choose(to: code))),
      ],
    );
  }

  Widget _menu(String label, String value, ValueChanged<String?> onChanged) {
    final latest = model.latest!;
    final codes = latest.codes;
    return DropdownButtonFormField<String>(
      // Ключ пересоздаёт поле, когда пару меняют кнопкой или на другом экране.
      key: ValueKey('$label $value'),
      initialValue: codes.contains(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      selectedItemBuilder: (_) => [for (final code in codes) Text(code)],
      items: [
        for (final code in codes)
          DropdownMenuItem(
            value: code,
            child: Text(
              '$code · ${latest.titleOf(code)}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
