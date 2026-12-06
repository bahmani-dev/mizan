import 'package:dio/dio.dart';
import '../../../core/error/failures.dart';

class RateDto {
  final String date, base, quote;
  final double rate;
  const RateDto({required this.date, required this.base, required this.quote, required this.rate});
  factory RateDto.fromJson(Map<String, dynamic> j) => RateDto(
        date: j['date'] as String,
        base: j['base'] as String,
        quote: j['quote'] as String,
        rate: (j['rate'] as num).toDouble(),
      );
}

class CurrencyDto {
  final String code, name, type;
  final String? symbol, startDate;
  const CurrencyDto({required this.code, required this.name, required this.type, this.symbol, this.startDate});
  factory CurrencyDto.fromJson(Map<String, dynamic> j) => CurrencyDto(
        code: j['iso_code'] as String,
        name: j['name'] as String,
        type: j['type'] as String,
        symbol: j['symbol'] as String?,
        startDate: j['start_date'] as String?,
      );
}

abstract class ExchangeRateRemoteDataSource {
  Future<List<CurrencyDto>> fetchCurrencies();
  Future<RateDto> fetchRate(String base, String quote, {String? date});
  Future<List<RateDto>> fetchRates(String base, List<String> quotes);
}

/// Frankfurter v2: https://api.frankfurter.dev/v2 (no API key; reference rates).
class FrankfurterRemoteDataSource implements ExchangeRateRemoteDataSource {
  final Dio dio;
  FrankfurterRemoteDataSource(this.dio);

  static Dio createClient() => Dio(BaseOptions(
        baseUrl: 'https://api.frankfurter.dev/v2',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
      ));

  @override
  Future<List<CurrencyDto>> fetchCurrencies() => _guard(() async {
        final res = await dio.get<dynamic>('/currencies');
        return (res.data as List)
            .map((e) => CurrencyDto.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      });

  @override
  Future<RateDto> fetchRate(String base, String quote, {String? date}) => _guard(() async {
        final res = await dio.get<dynamic>('/rate/$base/$quote',
            queryParameters: {if (date != null) 'date': date});
        return RateDto.fromJson(Map<String, dynamic>.from(res.data as Map));
      });

  @override
  Future<List<RateDto>> fetchRates(String base, List<String> quotes) => _guard(() async {
        final res = await dio.get<dynamic>('/rates',
            queryParameters: {'base': base, 'quotes': quotes.join(',')});
        return (res.data as List)
            .map((e) => RateDto.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      });

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw _map(e);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ParseFailure();
    }
  }

  Failure _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        if (code == 404) return const NotFoundFailure();
        if (code == 422) return const InvalidInputFailure('Rejected by service');
        if (code == 429) return const RateLimitFailure();
        return const ServerFailure();
      default:
        return const NetworkFailure();
    }
  }
}
