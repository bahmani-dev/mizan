import 'package:easy_localization/easy_localization.dart';
import 'failures.dart';

String failureMessage(Object e) => switch (e) {
      AuthFailure() => 'err_gold_auth'.tr(),
      AllocationMismatchFailure() => 'err_percent_sum'.tr(),
      PercentRangeFailure() => 'err_pct_range'.tr(),
      NetworkFailure() => 'err_network'.tr(),
      ServerFailure() => 'err_server'.tr(),
      RateLimitFailure() => 'err_rate_limit'.tr(),
      HistoricalRateUnavailableFailure() => 'err_historical'.tr(),
      NotFoundFailure() => 'err_not_found'.tr(),
      ParseFailure() => 'err_parse'.tr(),
      DivisionByZeroFailure() => 'error_div_zero'.tr(),
      InvalidInputFailure() => 'error_invalid'.tr(),
      _ => 'err_unknown'.tr(),
    };
