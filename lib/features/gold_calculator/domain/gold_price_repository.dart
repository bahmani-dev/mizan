import 'entities.dart';

abstract class GoldPriceRepository {
  Future<GoldPriceResult> getGoldPrice({bool forceRefresh = false});
}
