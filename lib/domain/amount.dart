/// Результат проверки суммы: значение либо пояснение.
class AmountCheck {
  const AmountCheck.ok(double this.value) : problem = null;
  const AmountCheck.bad(String this.problem) : value = null;

  final double? value;
  final String? problem;
}

final _shape = RegExp(r'^-?(\d+|\d{1,3}( \d{3})+)([.,]\d+)?$');

AmountCheck checkAmount(String raw) {
  final text = raw.replaceAll(' ', ' ').trim();
  if (text.isEmpty) return const AmountCheck.bad('Введите сумму');
  if (!_shape.hasMatch(text)) {
    return const AmountCheck.bad('Введите число, например 99,50');
  }
  final value = double.parse(text.replaceAll(' ', '').replaceAll(',', '.'));
  if (value < 0) return const AmountCheck.bad('Сумма не может быть отрицательной');
  if (value == 0) return const AmountCheck.bad('Сумма должна быть больше нуля');
  if (value > 1e12) return const AmountCheck.bad('Сумма слишком большая');
  return AmountCheck.ok(value);
}
