import 'package:xml/xml.dart';

import '../domain/daily_rates.dart';
import '../domain/failures.dart';

/// Превратить XML банка в таблицу курсов.
DailyRates decodeBnmXml(String body) {
  if (body.trim().isEmpty) throw const NotPublished();
  final XmlElement root;
  try {
    root = XmlDocument.parse(body).rootElement;
  } on XmlException {
    throw const MalformedResponse();
  }
  final date = _date(root.getAttribute('Date'));
  if (root.name.local != 'ValCurs' || date == null) {
    throw const MalformedResponse();
  }
  final items = root.findElements('Valute').toList();
  if (items.isEmpty) throw const NotPublished();

  final quotes = <String, Quote>{};
  for (final item in items) {
    String field(String tag) => item.getElement(tag)?.innerText.trim() ?? '';
    final code = field('CharCode');
    final nominal = int.tryParse(field('Nominal')) ?? 0;
    final value = double.tryParse(field('Value')) ?? 0;
    final valid =
        RegExp(r'^[A-Z]{3}$').hasMatch(code) &&
        nominal > 0 &&
        value.isFinite &&
        value > 0;
    if (valid) {
      final title = field('Name');
      quotes[code] = Quote(
        title: title.isEmpty ? code : title,
        leiPerUnit: value / nominal,
      );
    }
  }
  if (quotes.isEmpty) throw const MalformedResponse();
  return DailyRates(date, quotes);
}

DateTime? _date(String? text) {
  final match = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$').firstMatch(text ?? '');
  if (match == null) return null;
  final day = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final date = DateTime(int.parse(match[3]!), month, day);
  return date.day == day && date.month == month ? date : null;
}
