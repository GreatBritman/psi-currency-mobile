import 'calendar.dart';

/// Код национальной валюты: её нет в таблице банка, курс равен единице.
const leu = 'MDL';

/// Официальный курс одной валюты, приведённый к одной единице.
class Quote {
  const Quote({required this.title, required this.leiPerUnit});

  final String title;
  final double leiPerUnit;
}

/// Таблица официальных курсов на один календарный день.
class DailyRates {
  DailyRates(DateTime date, this.quotes) : date = dateOnly(date);

  final DateTime date;
  final Map<String, Quote> quotes;

  List<String> get codes => [leu, ...quotes.keys];

  String titleOf(String code) =>
      code == leu ? 'Молдавский Лей' : quotes[code]?.title ?? code;

  /// Сколько единиц [to] стоит единица [from]; null, если валюты нет.
  double? pairRate(String from, String to) {
    if (from == to) return 1;
    final numerator = _lei(from);
    final denominator = _lei(to);
    if (numerator == null || denominator == null) return null;
    return numerator / denominator;
  }

  double? _lei(String code) => code == leu ? 1 : quotes[code]?.leiPerUnit;
}
