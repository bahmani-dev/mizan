import '../../../core/utilities/formatters.dart';
import '../../exchange_rates/domain/entities.dart';
import '../../gold_calculator/domain/entities.dart';

class NotificationContentBuilder {
  /// "1 USD = 67.12 AFN" (rates are stored as AFN -> X, so invert).
  static List<String> rateLines(List<ExchangeRate> rates) =>
      [for (final r in rates) '1 ${r.quote} = ${formatAmount(1 / r.rate)} ${r.base}'];

  static List<String> goldLines(LocalGoldPrice p, {List<int> karats = const [22, 21]}) =>
      [for (final k in karats) '${k}K: ${formatAmount(p.pricePerGramAt(k))} ${p.currency}/g'];
}
