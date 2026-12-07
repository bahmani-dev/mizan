import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../exchange_rates/presentation/exchange_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../widgets/presentation/widget_providers.dart';
import '../data/gold_api_config.dart';
import '../data/gold_local_data_source.dart';
import '../data/gold_price_repository_impl.dart';
import '../data/gold_remote_data_source.dart';
import '../domain/entities.dart';
import '../domain/get_local_gold_price.dart';
import '../domain/gold_price_repository.dart';

const goldApiConfig = GoldApiConfig.fromEnv;
const goldCurrencies = ['AFN', 'USD', 'PKR', 'EUR', 'GBP'];

final goldDioProvider = Provider<Dio>((ref) => GoldApiRemoteDataSource.createClient(goldApiConfig));

final goldRepositoryProvider = Provider<GoldPriceRepository>((ref) => GoldPriceRepositoryImpl(
      GoldApiRemoteDataSource(ref.watch(goldDioProvider), goldApiConfig),
      GoldLocalDataSource(ref.watch(databaseProvider)),
    ));

final localGoldPriceProvider = Provider((ref) => GetLocalGoldPriceUseCase(
      ref.watch(goldRepositoryProvider),
      ref.watch(exchangeRepositoryProvider),
    ));

class DashboardGoldNotifier extends AutoDisposeAsyncNotifier<LocalGoldPrice> {
  @override
  Future<LocalGoldPrice> build() => _load(false);

  Future<LocalGoldPrice> _load(bool force) async {
    final g = await ref.read(localGoldPriceProvider)(currency: dashboardTarget, forceRefresh: force);
    ref.read(widgetSyncProvider).update(gold: g, updatedAt: g.fetchedAt); // home-screen widget
    return g;
  }

  Future<void> refresh() async {
    state = const AsyncLoading<LocalGoldPrice>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _load(true));
  }
}

final dashboardGoldProvider =
    AsyncNotifierProvider.autoDispose<DashboardGoldNotifier, LocalGoldPrice>(DashboardGoldNotifier.new);
