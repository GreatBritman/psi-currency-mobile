import 'dart:convert';
import 'dart:io';

import '../domain/calendar.dart';
import '../domain/daily_rates.dart';

/// Сохранённая история и время последнего успешного обновления.
class SavedHistory {
  const SavedHistory(this.days, this.updatedAt);

  static const empty = SavedHistory({}, null);

  final Map<DateTime, DailyRates> days;
  final DateTime? updatedAt;
}

abstract interface class HistoryStore {
  Future<SavedHistory> read();
  Future<void> write(SavedHistory history);
}

/// История в JSON-файле. Повреждённый файл считается пустым.
class FileHistoryStore implements HistoryStore {
  FileHistoryStore(this._folder);

  final Future<Directory> Function() _folder;

  Future<File> _file() async => File('${(await _folder()).path}/history.json');

  @override
  Future<SavedHistory> read() async {
    try {
      final root = jsonDecode(await (await _file()).readAsString()) as Map;
      final days = <DateTime, DailyRates>{};
      (root['days'] as Map).forEach((key, value) {
        final date = dateOnly(DateTime.parse(key as String));
        final quotes = <String, Quote>{};
        (value as Map).forEach((code, quote) {
          final rate = (quote[1] as num).toDouble();
          if (rate.isFinite && rate > 0) {
            quotes[code as String] = Quote(title: quote[0] as String, leiPerUnit: rate);
          }
        });
        if (quotes.isNotEmpty) days[date] = DailyRates(date, quotes);
      });
      return SavedHistory(days, DateTime.tryParse('${root['updatedAt']}'));
    } on Object {
      return SavedHistory.empty;
    }
  }

  @override
  Future<void> write(SavedHistory history) async {
    final data = {
      'updatedAt': history.updatedAt?.toIso8601String(),
      'days': {
        for (final entry in history.days.entries)
          entry.key.toIso8601String(): {
            for (final quote in entry.value.quotes.entries)
              quote.key: [quote.value.title, quote.value.leiPerUnit],
          },
      },
    };
    try {
      final file = await _file();
      final draft = File('${file.path}.tmp');
      await draft.writeAsString(jsonEncode(data), flush: true);
      await draft.rename(file.path);
    } on IOException {
      // Без записи приложение работает, но не сохранит данные до перезапуска.
    }
  }
}
