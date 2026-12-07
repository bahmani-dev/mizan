import 'package:dio/dio.dart';
import '../../../core/error/failures.dart';
import 'gold_api_config.dart';

class GoldKaratDto {
  final Map<int, double> gramByKarat;
  final DateTime updatedAt;
  const GoldKaratDto(this.gramByKarat, this.updatedAt);
  double get gram24 => gramByKarat[24]!;
}

abstract class GoldRemoteDataSource {
  /// Gold price per gram at every karat, in USD.
  Future<GoldKaratDto> fetchKarats();
}

/// goldApi.dev: GET {base}/karat?currency=USD  (header X-API-Key).
class GoldApiRemoteDataSource implements GoldRemoteDataSource {
  final Dio dio;
  final GoldApiConfig config;
  GoldApiRemoteDataSource(this.dio, this.config);

  static Dio createClient(GoldApiConfig c) => Dio(BaseOptions(
        baseUrl: c.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json', if (c.apiKey.isNotEmpty) 'X-API-Key': c.apiKey},
      ));

  @override
  Future<GoldKaratDto> fetchKarats() async {
    try {
      if (config.isDirect && config.apiKey.isEmpty) throw const AuthFailure();
      final res = await dio.get<dynamic>('/karat', queryParameters: {'currency': 'USD'});
      final json = Map<String, dynamic>.from(res.data as Map);
      final grams = <int, double>{};
      for (final k in json['karats'] as List) {
        final m = Map<String, dynamic>.from(k as Map);
        grams[(m['karat'] as num).toInt()] = (m['gram'] as num).toDouble();
      }
      final g24 = grams[24];
      if (g24 == null || !g24.isFinite || g24 <= 0) throw const ParseFailure();
      return GoldKaratDto(grams, DateTime.parse(json['updatedAt'] as String));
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
        if (code == 401 || code == 403) return const AuthFailure();
        if (code == 429) return const RateLimitFailure();
        if (code == 404) return const NotFoundFailure();
        return const ServerFailure(); // 400 unavailable, 503, 5xx
      default:
        return const NetworkFailure();
    }
  }
}
