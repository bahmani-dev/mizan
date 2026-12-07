import '../../../core/utilities/formatters.dart';
import '../../exchange_rates/domain/entities.dart';
import '../../gold_calculator/domain/entities.dart';

/// Compact text for the home-screen widgets. Prices only: never calculation inputs.
class WidgetContentBuilder {
  static String rates(List<ExchangeRate> rates, {int max = 3}) =>
      rates.take(max).map((r) => '${r.quote} ${formatAmount(1 / r.rate)}').join('\n');

  static String gold(LocalGoldPrice p) =>
      [22, 21].map((k) => '${k}K ${formatAmount(p.pricePerGramAt(k))}').join('\n');

  static String updated(DateTime d) => formatDateTime(d);
}
