import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psi_currency_mobile/data/rates_repository.dart';
import 'package:psi_currency_mobile/domain/failures.dart';
import 'package:psi_currency_mobile/main.dart';
import 'package:psi_currency_mobile/ui/rates_model.dart';

import 'support.dart';

final now = DateTime(2026, 12, 1, 15, 30);

Future<RatesModel> open(
  WidgetTester tester,
  FakeSource source, {
  MemoryStore? store,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  final model = RatesModel(
    RatesRepository(source, store ?? MemoryStore(), clock: () => now),
  );
  await model.start();
  await tester.pumpWidget(CurrencyApp(model));
  await tester.pumpAndSettle();
  return model;
}

FakeSource growing() => FakeSource(
  (date) => table(date, 20 + date.difference(DateTime(2026, 11, 1)).inDays / 100),
);

void main() {
  testWidgets('конвертер считает и показывает дату и источник', (tester) async {
    await open(tester, FakeSource((date) => table(date, 20.1512)));
    expect(find.text('2 015.12 MDL'), findsOneWidget);
    expect(find.textContaining('Курс на 01.12.2026'), findsOneWidget);
    expect(find.textContaining('Национальный банк Молдовы'), findsOneWidget);
  });

  testWidgets('обратное направление', (tester) async {
    await open(tester, FakeSource((date) => table(date, 20)));
    await tester.tap(find.byTooltip('Поменять местами').first);
    await tester.pumpAndSettle();
    expect(find.text('5.00 EUR'), findsOneWidget);
  });

  testWidgets('неверная сумма', (tester) async {
    await open(tester, growing());
    await tester.enterText(find.byType(TextField), '-5');
    await tester.pump();
    expect(find.text('Сумма не может быть отрицательной'), findsOneWidget);
    expect(find.byKey(const Key('result')), findsNothing);
  });

  testWidgets('экраны недели и месяца', (tester) async {
    await open(tester, growing());
    for (final (tab, days) in [('Неделя', '7 из 7'), ('Месяц', '30 из 30')]) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      for (final label in [
        'Минимум',
        'Максимум',
        'Среднее',
        'Изменение',
        'Изменение, %',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Тенденция: Рост'), findsOneWidget);
      expect(find.textContaining(days), findsOneWidget);
    }
  });

  testWidgets('без сети видна дата сохранённых данных', (tester) async {
    final store = MemoryStore();
    final source = growing();
    await open(tester, source, store: store);
    source.reply = (_) => const NoConnection();
    await tester.tap(find.byTooltip('Обновить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Показаны сохранённые данные'), findsOneWidget);
    expect(find.textContaining('обновлено 01.12.2026 15:30'), findsOneWidget);
    expect(find.byKey(const Key('result')), findsOneWidget);
  });

  testWidgets('без сети и без данных есть кнопка повтора', (tester) async {
    final source = FakeSource((_) => const NoConnection());
    await open(tester, source);
    expect(find.textContaining('Сохранённых данных нет'), findsOneWidget);
    source.reply = (date) => table(date, 20);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('result')), findsOneWidget);
  });
}
