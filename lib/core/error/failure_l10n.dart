import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'failures.dart';

String failureMessage(Object e) {
  if (e is AuthFailure) return 'err_gold_auth'.tr();
  if (e is AllocationMismatchFailure) return 'err_percent_sum'.tr();
  if (e is PercentRangeFailure) return 'err_pct_range'.tr();
  if (e is NetworkFailure) return 'err_network'.tr();
  if (e is ServerFailure) return 'err_server'.tr();
  if (e is RateLimitFailure) return 'err_rate_limit'.tr();
  if (e is HistoricalRateUnavailableFailure) return 'err_historical'.tr();
  if (e is NotFoundFailure) return 'err_not_found'.tr();
  if (e is ParseFailure) return 'err_parse'.tr();
  if (e is DivisionByZeroFailure) return 'error_div_zero'.tr();
  if (e is InvalidInputFailure) return 'error_invalid'.tr();
  return 'err_unknown'.tr();
}
