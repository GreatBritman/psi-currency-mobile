import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:psi_currency_mobile/data/history_store.dart';
import 'package:psi_currency_mobile/data/rates_repository.dart';
import 'package:psi_currency_mobile/domain/calendar.dart';
import 'package:psi_currency_mobile/domain/failures.dart';

import 'support.dart';

final now = DateTime(2026, 12, 1, 15, 30);
final today = DateTime(2026, 12, 1);

void main() {
  late MemoryStore store;

  setUp(() => store = MemoryStore());

  RatesRepository repository(FakeSource source, {DateTime? clock}) =>
      RatesRepository(source, store, clock: () => clock ?? now);

  test('первый запуск загружает 30 дней', () async {
    final source = FakeSource((date) => table(date, 20));
    final snapshot = await repository(source).refresh();
    expect(source.asked, hasLength(30));
    expect(snapshot.history, hasLength(30));
    expect(snapshot.latest!.date, today);
    expect(snapshot.failure, isNull);
    expect(snapshot.updatedAt, now);
  });

  test('повторно запрашивается только сегодняшний день', () async {
    final source = FakeSource((date) => table(date, 20));
    await repository(source).refresh();
    source.asked.clear();
    await repository(source).refresh();
    expect(source.asked, [today]);
  });

  test('без сети остаются сохранённые данные и время обновления', () async {
    await repository(FakeSource((date) => table(date, 20))).refresh();
    final offline = FakeSource((_) => const NoConnection());
    final later = now.add(const Duration(days: 3));
    final snapshot = await repository(offline, clock: later).refresh();
    expect(snapshot.failure, isA<NoConnection>());
    expect(snapshot.latest!.date, today);
    expect(snapshot.history, hasLength(30));
    expect(snapshot.updatedAt, now);
  });

  test('долгая работа без сети не стирает данные', () async {
    await repository(FakeSource((date) => table(date, 20))).refresh();
    final offline = FakeSource((_) => const NoConnection());
    final later = now.add(const Duration(days: 90));
    final snapshot = await repository(offline, clock: later).refresh();
    expect(snapshot.history, hasLength(30));
    expect(store.saved.days, hasLength(30));
  });

  test('без сети и без данных', () async {
    final source = FakeSource((_) => const NoConnection());
    final snapshot = await repository(source).refresh();
    expect(snapshot.latest, isNull);
    expect(snapshot.failure, isA<NoConnection>());
    expect(source.asked.length, lessThan(30));
  });

  test('неопубликованный день пропускается без ошибки', () async {
    final source = FakeSource(
      (date) => date == today ? const NotPublished() : table(date, 20),
    );
    final snapshot = await repository(source).refresh();
    expect(snapshot.failure, isNull);
    expect(snapshot.latest!.date, shiftDays(today, -1));
  });

  test('некорректный ответ за один день не мешает остальным', () async {
    final source = FakeSource(
      (date) =>
          date == shiftDays(today, -3) ? const MalformedResponse() : table(date, 20),
    );
    final snapshot = await repository(source).refresh();
    expect(snapshot.failure, isA<MalformedResponse>());
    expect(snapshot.history, hasLength(29));
  });

  test('обрыв сети посреди загрузки сохраняет полученное', () async {
    final source = FakeSource(
      (date) =>
          date.isBefore(shiftDays(today, -9)) ? const NoConnection() : table(date, 20),
    );
    final snapshot = await repository(source).refresh();
    expect(snapshot.history, hasLength(10));
    expect(store.saved.days, hasLength(10));
    expect(snapshot.updatedAt, isNull);
  });

  group('файл', () {
    late Directory folder;
    late FileHistoryStore files;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('rates');
      files = FileHistoryStore(() async => folder);
    });
    tearDown(() => folder.deleteSync(recursive: true));

    test('данные переживают перезапуск', () async {
      await files.write(SavedHistory({today: table(today, 20.1512)}, now));
      final read = await FileHistoryStore(() async => folder).read();
      expect(read.updatedAt, now);
      expect(read.days[today]!.quotes['EUR']!.leiPerUnit, 20.1512);
      expect(read.days[today]!.quotes['EUR']!.title, 'Евро');
    });

    test('неизвестное время обновления', () async {
      await files.write(SavedHistory({today: table(today, 20)}, null));
      final read = await files.read();
      expect(read.updatedAt, isNull);
      expect(read.days, hasLength(1));
    });

    test('нет файла', () async => expect((await files.read()).days, isEmpty));

    for (final text in ['', '{', '[]', 'null', '{"days": 5}', '{"days":{"x":{}}}']) {
      test('повреждённый файл: "$text"', () async {
        File('${folder.path}/history.json').writeAsStringSync(text);
        expect((await files.read()).days, isEmpty);
      });
    }

    test('сбой записи не роняет приложение', () async {
      final broken = FileHistoryStore(() async => Directory('${folder.path}/нет/такой'));
      await broken.write(SavedHistory({today: table(today, 20)}, now));
    });
  });
}
