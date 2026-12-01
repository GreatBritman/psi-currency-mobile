import 'package:psi_currency_mobile/data/bnm_api.dart';
import 'package:psi_currency_mobile/data/history_store.dart';
import 'package:psi_currency_mobile/domain/daily_rates.dart';
import 'package:psi_currency_mobile/domain/failures.dart';

DailyRates table(DateTime date, double euro) => DailyRates(date, {
  'EUR': Quote(title: 'Евро', leiPerUnit: euro),
  'JPY': const Quote(title: 'Японская Йена', leiPerUnit: 0.115737),
});

class FakeSource implements RatesSource {
  FakeSource(this.reply);

  Object Function(DateTime date) reply;
  final asked = <DateTime>[];

  @override
  Future<DailyRates> day(DateTime date) async {
    asked.add(date);
    return switch (reply(date)) {
      final DailyRates rates => rates,
      final RatesFailure failure => throw failure,
      _ => throw StateError('неверный ответ'),
    };
  }
}

class MemoryStore implements HistoryStore {
  SavedHistory saved = SavedHistory.empty;

  @override
  Future<SavedHistory> read() async => saved;

  @override
  Future<void> write(SavedHistory history) async => saved = history;
}
