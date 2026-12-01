import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'data/bnm_api.dart';
import 'data/history_store.dart';
import 'data/rates_repository.dart';
import 'ui/home_page.dart';
import 'ui/rates_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = FileHistoryStore(getApplicationSupportDirectory);
  runApp(CurrencyApp(RatesModel(RatesRepository(BnmApi(), store))..start()));
}

class CurrencyApp extends StatelessWidget {
  const CurrencyApp(this.model, {super.key});

  final RatesModel model;

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness brightness) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1F6AA5),
        brightness: brightness,
      ),
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    );
    return MaterialApp(
      title: 'Курс валют',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: HomePage(model),
    );
  }
}
