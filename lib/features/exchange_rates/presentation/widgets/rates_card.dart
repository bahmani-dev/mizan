import 'package:easy_localization/easy_localization.dart'
    hide TextDirection
    hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/error/failure_l10n.dart';
import '../../../../core/utilities/formatters.dart';
import '../exchange_providers.dart';
import 'freshness_chip.dart';

class RatesCard extends ConsumerWidget {
  const RatesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dashboardRatesProvider);
    final data = async.valueOrNull;
    final text = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: () => context.push('/exchange'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.currency_exchange),
              const SizedBox(width: 8),
              Expanded(child: Text('currency'.tr(), style: text.titleSmall)),
              IconButton(
                tooltip: 'refresh'.tr(),
                icon: const Icon(Icons.refresh),
                onPressed: async.isLoading
                    ? null
                    : () => ref.read(dashboardRatesProvider.notifier).refresh(),
              ),
            ]),
            if (async.isLoading) const LinearProgressIndicator(),
            if (data != null) ...[
              const SizedBox(height: 8),
              for (final r in data.rates)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                        '1 ${r.quote} = ${formatRate(1 / r.rate)} ${r.base}',
                        style: text.bodyLarge),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FreshnessChip(data.freshness),
                    Text('updated'.tr(args: [formatDateTime(data.fetchedAt)]),
                        style: text.bodySmall),
                  ]),
              if (freshnessNoteKey(data.freshness) case final k?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(k.tr(), style: text.bodySmall),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('source'.tr(), style: text.bodySmall),
              ),
            ] else if (async.hasError) ...[
              const SizedBox(height: 8),
              Text(failureMessage(async.error!)),
              TextButton(
                onPressed: () =>
                    ref.read(dashboardRatesProvider.notifier).refresh(),
                child: Text('retry'.tr()),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
