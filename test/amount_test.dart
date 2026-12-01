import 'package:flutter_test/flutter_test.dart';
import 'package:psi_currency_mobile/domain/amount.dart';
import 'package:psi_currency_mobile/ui/converter_view.dart';

void main() {
  for (final (text, value) in [
    ('100', 100.0),
    (' 99,50 ', 99.5),
    ('1 234.56', 1234.56),
    ('1 000', 1000.0),
    ('0.01', 0.01),
  ]) {
    test('принято: "$text"', () => expect(checkAmount(text).value, value));
  }

  for (final (text, reason) in [
    ('', 'Введите сумму'),
    ('   ', 'Введите сумму'),
    ('abc', 'число'),
    ('1e5', 'число'),
    ('1 2', 'число'),
    ('1,2,3', 'число'),
    ('NaN', 'число'),
    ('-5', 'отрицательной'),
    ('0', 'больше нуля'),
    ('0,00', 'больше нуля'),
    ('9999999999999', 'слишком'),
  ]) {
    test('отклонено: "$text"', () {
      expect(checkAmount(text).value, isNull);
      expect(checkAmount(text).problem, contains(reason));
    });
  }

  test('вывод денег', () {
    expect(formatMoney(2015.12), '2 015.12');
    expect(formatMoney(1234567.5), '1 234 567.50');
    expect(formatMoney(0.005), '0.0050000');
    expect(formatMoney(0.5), '0.50');
  });
}
