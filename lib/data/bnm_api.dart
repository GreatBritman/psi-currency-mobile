import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../domain/daily_rates.dart';
import '../domain/failures.dart';
import 'bnm_xml.dart';

/// Источник курсов; в тестах подменяется.
abstract interface class RatesSource {
  Future<DailyRates> day(DateTime date);
}

/// Национальный банк Молдовы.
class BnmApi implements RatesSource {
  BnmApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  @override
  Future<DailyRates> day(DateTime date) async {
    final http.Response response;
    try {
      response = await _client.get(_address(date)).timeout(timeout);
    } on TimeoutException {
      throw const NoConnection('Сервер банка не ответил вовремя.');
    } on IOException {
      throw const NoConnection();
    } on http.ClientException {
      throw const NoConnection();
    }
    switch (response.statusCode) {
      case 200:
        try {
          return decodeBnmXml(utf8.decode(response.bodyBytes));
        } on FormatException {
          throw const MalformedResponse();
        }
      case 404:
        throw const NotPublished();
      default:
        throw NoConnection('Сервер банка ответил ошибкой ${response.statusCode}.');
    }
  }

  static Uri _address(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return Uri.https('www.bnm.md', '/ru/official_exchange_rates', {
      'get_xml': '1',
      'date': '${two(date.day)}.${two(date.month)}.${date.year}',
    });
  }
}
