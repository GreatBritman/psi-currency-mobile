import '../domain/calendar.dart';
import '../domain/daily_rates.dart';
import '../domain/failures.dart';
import 'bnm_api.dart';
import 'history_store.dart';

/// Что известно приложению о курсах.
class RatesSnapshot {
  const RatesSnapshot({required this.history, required this.updatedAt, this.failure});

  final Map<DateTime, DailyRates> history;
  final DateTime? updatedAt;

  /// Не null, если последнее обновление не удалось.
  final RatesFailure? failure;

  /// Самая свежая таблица.
  DailyRates? get latest {
    if (history.isEmpty) return null;
    return history[history.keys.reduce((a, b) => a.isAfter(b) ? a : b)];
  }
}

/// История за месяц: прошедшие дни берутся из файла, недостающие — из сети.
class RatesRepository {
  RatesRepository(this._source, this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const historyLength = 30;
  static const _parallel = 5;

  final RatesSource _source;
  final HistoryStore _store;
  final DateTime Function() _clock;

  Future<RatesSnapshot> saved() async {
    final stored = await _store.read();
    return RatesSnapshot(history: _recent(stored.days), updatedAt: stored.updatedAt);
  }

  Future<RatesSnapshot> refresh() async {
    final stored = await _store.read();
    final today = dateOnly(_clock());
    final known = {...stored.days};
    // Сегодняшний день запрашивается всегда: иначе нельзя узнать, есть ли связь.
    final wanted = [
      today,
      for (var back = 1; back < historyLength; back++)
        if (!known.containsKey(shiftDays(today, -back))) shiftDays(today, -back),
    ];

    RatesFailure? failure;
    var received = false;
    for (var i = 0; i < wanted.length && failure is! NoConnection; i += _parallel) {
      final part = wanted.skip(i).take(_parallel);
      for (final result in await Future.wait(part.map(_tryDay))) {
        switch (result) {
          case (final DateTime date, final DailyRates rates):
            known[date] = DailyRates(date, rates.quotes);
            received = true;
          case (_, NotPublished()):
            received = true; // сервер ответил, просто курса нет
          case (_, final RatesFailure problem):
            failure = problem;
        }
      }
    }

    final history = _recent(known);
    final updatedAt = received && failure == null ? _clock() : stored.updatedAt;
    if (history.isNotEmpty) {
      await _store.write(SavedHistory(history, updatedAt));
    }
    return RatesSnapshot(history: history, updatedAt: updatedAt, failure: failure);
  }

  Future<(DateTime, Object)> _tryDay(DateTime date) async {
    try {
      return (date, await _source.day(date));
    } on RatesFailure catch (problem) {
      return (date, problem);
    }
  }

  /// Отсчёт идёт от последнего известного дня, а не от сегодняшнего: после
  /// долгой работы без сети старые данные всё ещё нужны.
  static Map<DateTime, DailyRates> _recent(Map<DateTime, DailyRates> days) {
    if (days.isEmpty) return {};
    final newest = days.keys.reduce((a, b) => a.isAfter(b) ? a : b);
    final oldest = shiftDays(newest, 1 - historyLength);
    return {
      for (final entry in days.entries)
        if (!entry.key.isBefore(oldest)) entry.key: entry.value,
    };
  }
}
