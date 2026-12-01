import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:psi_currency_mobile/data/bnm_api.dart';
import 'package:psi_currency_mobile/domain/failures.dart';

import 'bnm_xml_test.dart' show document, item;

final day = DateTime(2026, 12, 1);

BnmApi api(Future<http.Response> Function(http.Request) handler) =>
    BnmApi(client: MockClient(handler), timeout: const Duration(milliseconds: 50));

void main() {
  test('адрес запроса и кириллица в ответе', () async {
    late Uri uri;
    final rates = await api((request) async {
      uri = request.url;
      return http.Response.bytes(utf8.encode(document(item())), 200);
    }).day(day);
    expect(uri.host, 'www.bnm.md');
    expect(uri.queryParameters, {'get_xml': '1', 'date': '01.12.2026'});
    expect(rates.quotes['EUR']!.title, 'Евро');
  });

  test('404 означает, что курса нет', () {
    expect(
      api((_) async => http.Response('', 404)).day(day),
      throwsA(isA<NotPublished>()),
    );
  });

  test('сбой сервера', () {
    expect(
      api((_) async => http.Response('', 503)).day(day),
      throwsA(isA<NoConnection>()),
    );
  });

  test('нет сети', () {
    expect(
      api((_) => throw const SocketException('нет сети')).day(day),
      throwsA(isA<NoConnection>()),
    );
    expect(
      api((_) => throw http.ClientException('обрыв')).day(day),
      throwsA(isA<NoConnection>()),
    );
  });

  test('таймаут', () {
    expect(
      api((_) => Completer<http.Response>().future).day(day),
      throwsA(isA<NoConnection>()),
    );
  });

  test('не UTF-8', () {
    expect(
      api((_) async => http.Response.bytes([0xff, 0xfe, 0xfd], 200)).day(day),
      throwsA(isA<MalformedResponse>()),
    );
  });
}
