import 'package:flutter/material.dart';

import '../domain/calendar.dart';
import 'comparison_view.dart';
import 'converter_view.dart';
import 'rates_model.dart';

class HomePage extends StatefulWidget {
  const HomePage(this.model, {super.key});

  final RatesModel model;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _titles = ['Конвертер', 'Сравнение за неделю', 'Сравнение за месяц'];

  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(_titles[_page]),
          actions: [
            IconButton(
              tooltip: 'Обновить',
              onPressed: model.loading ? null : model.refresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: model.loading
                ? const LinearProgressIndicator(minHeight: 3)
                : const SizedBox(height: 3),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              _StatusBanner(model),
              Expanded(
                child: model.latest == null
                    ? _NoData(model)
                    : IndexedStack(
                        index: _page,
                        children: [
                          ConverterView(model),
                          ComparisonView(model, length: 7),
                          ComparisonView(model, length: 30),
                        ],
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _page,
          onDestinationSelected: (index) => setState(() => _page = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.currency_exchange),
              label: 'Конвертер',
            ),
            NavigationDestination(icon: Icon(Icons.view_week_outlined), label: 'Неделя'),
            NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Месяц'),
          ],
        ),
      ),
    );
  }
}

/// Предупреждение о сохранённых данных.
class _StatusBanner extends StatelessWidget {
  const _StatusBanner(this.model);

  final RatesModel model;

  @override
  Widget build(BuildContext context) {
    final failure = model.failure;
    final latest = model.latest;
    if (failure == null || latest == null) return const SizedBox.shrink();
    final updated = model.updatedAt;
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        '${failure.message} Показаны сохранённые данные: курс на '
        '${formatDate(latest.date)}'
        '${updated == null ? '' : ', обновлено ${formatMoment(updated)}'}.',
        style: TextStyle(color: colors.onErrorContainer),
      ),
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData(this.model);

  final RatesModel model;

  @override
  Widget build(BuildContext context) {
    if (model.loading) return const Center(child: Text('Загрузка курсов…'));
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56),
            const SizedBox(height: 16),
            Text(
              '${model.failure?.message ?? 'Курсы пока не опубликованы.'}\n'
              'Сохранённых данных нет.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: model.refresh, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}
