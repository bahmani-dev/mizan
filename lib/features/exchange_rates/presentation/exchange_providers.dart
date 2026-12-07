import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../widgets/presentation/widget_providers.dart';
import '../data/exchange_rate_local_data_source.dart';
import '../data/exchange_rate_repository_impl.dart';
import '../data/frankfurter_remote_data_source.dart';
import '../domain/convert_currency.dart';
import '../domain/entities.dart';
import '../domain/exchange_rate_repository.dart';

/// Dashboard shows "1 <code> = N AFN".
const dashboardTarget = 'AFN';
const dashboardCodes = ['USD', 'EUR', 'GBP', 'PKR'];

final dioProvider = Provider<Dio>((ref) => FrankfurterRemoteDataSource.createClient());

final exchangeRepositoryProvider = Provider<ExchangeRateRepository>((ref) => ExchangeRateRepositoryImpl(
      FrankfurterRemoteDataSource(ref.watch(dioProvider)),
      ExchangeRateLocalDataSource(ref.watch(databaseProvider)),
    ));

final convertCurrencyProvider =
    Provider((ref) => ConvertCurrencyUseCase(ref.watch(exchangeRepositoryProvider)));

final currenciesProvider = FutureProvider<List<Currency>>(
    (ref) => ref.watch(exchangeRepositoryProvider).getCurrencies());

class DashboardRatesNotifier extends AutoDisposeAsyncNotifier<RatesResult> {
  @override
  Future<RatesResult> build() => _load(false);

  Future<RatesResult> _load(bool force) async {
    final r = await ref
        .read(exchangeRepositoryProvider)
        .getLatestRates(base: dashboardTarget, quotes: dashboardCodes, forceRefresh: force);
    ref.read(widgetSyncProvider).update(rates: r.rates, updatedAt: r.fetchedAt); // home-screen widget
    return r;
  }

  Future<void> refresh() async {
    state = const AsyncLoading<RatesResult>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _load(true));
  }
}

final dashboardRatesProvider =
    AsyncNotifierProvider.autoDispose<DashboardRatesNotifier, RatesResult>(DashboardRatesNotifier.new);
