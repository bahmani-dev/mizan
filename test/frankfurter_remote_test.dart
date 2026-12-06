import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/exchange_rates/data/frankfurter_remote_data_source.dart';

class _Adapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions) handler;
  _Adapter(this.handler);
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) => handler(o);
  @override
  void close({bool force = false}) {}
}

ResponseBody _json(String body, [int status = 200]) =>
    ResponseBody.fromString(body, status, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});

FrankfurterRemoteDataSource _ds(Future<ResponseBody> Function(RequestOptions) h) {
  final dio = FrankfurterRemoteDataSource.createClient()..httpClientAdapter = _Adapter(h);
  return FrankfurterRemoteDataSource(dio);
}

void main() {
  test('parses a single rate and sends date', () async {
    late RequestOptions seen;
    final ds = _ds((o) async {
      seen = o;
      return _json('{"date":"2026-12-01","base":"USD","quote":"AFN","rate":67.5}');
    });
    final r = await ds.fetchRate('USD', 'AFN', date: '2026-12-01');
    expect(r.rate, 67.5);
    expect(r.date, '2026-12-01');
    expect(seen.path, '/rate/USD/AFN');
    expect(seen.queryParameters['date'], '2026-12-01');
  });

  test('parses rate list', () async {
    final ds = _ds((o) async => _json(
        '[{"date":"2026-12-05","base":"AFN","quote":"USD","rate":0.015},{"date":"2026-12-05","base":"AFN","quote":"EUR","rate":0.013}]'));
    final rows = await ds.fetchRates('AFN', ['USD', 'EUR']);
    expect(rows.length, 2);
    expect(rows.first.quote, 'USD');
  });

  test('parses currencies', () async {
    final ds = _ds((o) async => _json(
        '[{"iso_code":"AFN","name":"Afghan Afghani","type":"currency","start_date":"2003-01-01"},{"iso_code":"XAU","name":"Gold","type":"metal"}]'));
    final list = await ds.fetchCurrencies();
    expect(list.first.code, 'AFN');
    expect(list.last.type, 'metal');
  });

  test('maps errors to typed failures', () async {
    expect(() => _ds((o) async => _json('{"message":"x"}', 404)).fetchRate('USD', 'AFN'), throwsA(isA<NotFoundFailure>()));
    expect(() => _ds((o) async => _json('{"message":"x"}', 422)).fetchRate('USD', 'AFN'), throwsA(isA<InvalidInputFailure>()));
    expect(() => _ds((o) async => _json('{"message":"x"}', 429)).fetchRate('USD', 'AFN'), throwsA(isA<RateLimitFailure>()));
    expect(() => _ds((o) async => _json('{"message":"x"}', 503)).fetchRate('USD', 'AFN'), throwsA(isA<ServerFailure>()));
    expect(() => _ds((o) async => throw DioException(requestOptions: o, type: DioExceptionType.connectionTimeout)).fetchRate('USD', 'AFN'),
        throwsA(isA<NetworkFailure>()));
    expect(() => _ds((o) async => _json('{"unexpected":true}')).fetchRate('USD', 'AFN'), throwsA(isA<ParseFailure>()));
  });
}
