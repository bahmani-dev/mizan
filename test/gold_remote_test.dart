import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/gold_calculator/data/gold_api_config.dart';
import 'package:mizan/features/gold_calculator/data/gold_remote_data_source.dart';

class _Adapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions) handler;
  _Adapter(this.handler);
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) => handler(o);
  @override
  void close({bool force = false}) {}
}

ResponseBody _json(String b, [int status = 200]) =>
    ResponseBody.fromString(b, status, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});

const _ok = '{"currency":"USD","karats":[{"karat":24,"gram":117.3569},{"karat":22,"gram":107.5693},{"karat":21,"gram":102.6873},{"karat":18,"gram":88.0177},{"karat":14,"gram":68.4543}],"updatedAt":"2026-12-04T14:49:40+02:00"}';

GoldApiRemoteDataSource _ds(Future<ResponseBody> Function(RequestOptions) h, {String key = 'k'}) {
  final cfg = GoldApiConfig(baseUrl: 'https://goldapi.dev/api/v1', apiKey: key);
  final dio = GoldApiRemoteDataSource.createClient(cfg)..httpClientAdapter = _Adapter(h);
  return GoldApiRemoteDataSource(dio, cfg);
}

void main() {
  test('parses all five karats, sends key and USD currency', () async {
    late RequestOptions seen;
    final r = await _ds((o) async {
      seen = o;
      return _json(_ok);
    }).fetchKarats();
    expect(r.gram24, 117.3569);
    expect(r.gramByKarat.keys.toSet(), {24, 22, 21, 18, 14});
    expect(seen.path, '/karat');
    expect(seen.queryParameters['currency'], 'USD');
    expect(seen.headers['X-API-Key'], 'k');
  });

  test('direct access without a key fails before any request', () async {
    var called = false;
    final ds = _ds((o) async {
      called = true;
      return _json(_ok);
    }, key: '');
    expect(() => ds.fetchKarats(), throwsA(isA<AuthFailure>()));
    expect(called, false);
  });

  test('error mapping', () async {
    expect(() => _ds((o) async => _json('{"error":"invalid_api_key"}', 401)).fetchKarats(), throwsA(isA<AuthFailure>()));
    expect(() => _ds((o) async => _json('{"error":"key_disabled"}', 403)).fetchKarats(), throwsA(isA<AuthFailure>()));
    expect(() => _ds((o) async => _json('{"error":"rate_limit_exceeded"}', 429)).fetchKarats(), throwsA(isA<RateLimitFailure>()));
    expect(() => _ds((o) async => _json('{"error":"prices_unavailable"}', 503)).fetchKarats(), throwsA(isA<ServerFailure>()));
    expect(() => _ds((o) async => throw DioException(requestOptions: o, type: DioExceptionType.connectionError)).fetchKarats(),
        throwsA(isA<NetworkFailure>()));
    expect(() => _ds((o) async => _json('{"karats":[],"updatedAt":"2026-12-04T14:49:40+02:00"}')).fetchKarats(),
        throwsA(isA<ParseFailure>()));
  });
}
