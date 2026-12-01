import 'package:flutter_test/flutter_test.dart';
import 'package:psi_currency_mobile/data/bnm_xml.dart';
import 'package:psi_currency_mobile/domain/failures.dart';

String document(String items, {String date = '01.12.2026', String root = 'ValCurs'}) =>
    '<?xml version="1.0" encoding="UTF-8"?><$root Date="$date">$items</$root>';

String item({
  String code = 'EUR',
  String nominal = '1',
  String name = 'Евро',
  String value = '20.1512',
}) =>
    '<Valute><CharCode>$code</CharCode><Nominal>$nominal</Nominal>'
    '<Name>$name</Name><Value>$value</Value></Valute>';

void main() {
  test('дата, код, название и курс', () {
    final rates = decodeBnmXml(document(item()));
    expect(rates.date, DateTime(2026, 12, 1));
    expect(rates.quotes['EUR']!.title, 'Евро');
    expect(rates.quotes['EUR']!.leiPerUnit, 20.1512);
  });

  test('курс приводится к одной единице', () {
    final rates = decodeBnmXml(
      document(item(code: 'JPY', nominal: '100', value: '11.5737')),
    );
    expect(rates.quotes['JPY']!.leiPerUnit, closeTo(0.115737, 1e-12));
  });

  for (final body in ['', '  \n', document('')]) {
    test('пустой ответ: "$body"', () {
      expect(() => decodeBnmXml(body), throwsA(isA<NotPublished>()));
    });
  }

  for (final body in [
    'не xml',
    '<html>',
    document(item()).substring(0, 70),
    document(item(), root: 'Other'),
    document(item(), date: ''),
    document(item(), date: '31.02.2026'),
    document(item(), date: '2026-12-01'),
  ]) {
    test('некорректный ответ: "$body"', () {
      expect(() => decodeBnmXml(body), throwsA(isA<MalformedResponse>()));
    });
  }

  for (final broken in [
    item(value: '0'),
    item(value: '-1'),
    item(value: 'abc'),
    item(value: 'NaN'),
    item(value: ''),
    item(nominal: '0'),
    item(nominal: 'x'),
    item(code: 'EURO'),
  ]) {
    test('испорченная запись пропускается: $broken', () {
      final rates = decodeBnmXml(document(broken + item(code: 'USD')));
      expect(rates.quotes.keys, ['USD']);
      expect(() => decodeBnmXml(document(broken)), throwsA(isA<MalformedResponse>()));
    });
  }
}
