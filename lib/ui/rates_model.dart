import 'package:flutter/foundation.dart';

import '../data/rates_repository.dart';
import '../domain/daily_rates.dart';
import '../domain/failures.dart';
import '../domain/statistics.dart';

/// Состояние экранов: данные, выбранная пара, ход загрузки.
class RatesModel extends ChangeNotifier {
  RatesModel(this._repository);

  final RatesRepository _repository;

  RatesSnapshot? _snapshot;
  bool loading = false;
  String from = 'EUR';
  String to = leu;

  DailyRates? get latest => _snapshot?.latest;
  DateTime? get updatedAt => _snapshot?.updatedAt;
  RatesFailure? get failure => _snapshot?.failure;

  /// Сначала показать сохранённое, затем обновить из сети.
  Future<void> start() async {
    _snapshot = await _repository.saved();
    notifyListeners();
    await refresh();
  }

  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    notifyListeners();
    try {
      _snapshot = await _repository.refresh();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void choose({String? from, String? to}) {
    this.from = from ?? this.from;
    this.to = to ?? this.to;
    notifyListeners();
  }

  void swap() => choose(from: to, to: from);

  List<Point> series(int length) {
    final end = latest?.date;
    if (end == null) return const [];
    return pairSeries(_snapshot!.history, from, to, end: end, length: length);
  }
}
