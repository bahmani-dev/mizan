import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/error/failure_l10n.dart';
import '../../../../core/utilities/formatters.dart';
import '../../../exchange_rates/presentation/widgets/freshness_chip.dart';
import '../gold_providers.dart';
import 'gold_source_link.dart';

class GoldCard extends ConsumerWidget {
  const GoldCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dashboardGoldProvider);
    final data = async.valueOrNull;
    final text = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: () => context.push('/gold'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.diamond),
              const SizedBox(width: 8),
              Expanded(
                  child: Text('${'gold_prices'.tr()} · ${'per_gram'.tr()}',
                      style: text.titleSmall)),
              IconButton(
                tooltip: 'refresh'.tr(),
                icon: const Icon(Icons.refresh),
                onPressed: async.isLoading
                    ? null
                    : () => ref.read(dashboardGoldProvider.notifier).refresh(),
              ),
            ]),
            if (async.isLoading) const LinearProgressIndicator(),
            if (data != null) ...[
              const SizedBox(height: 8),
              for (final k in const [24, 22, 21])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                        '${k}K: ${formatAmount(data.pricePerGramAt(k))} ${data.currency}',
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
                    child: Text(k.tr(), style: text.bodySmall)),
              const GoldSourceLink(),
            ] else if (async.hasError) ...[
              const SizedBox(height: 8),
              Text(failureMessage(async.error!)),
              TextButton(
                onPressed: () =>
                    ref.read(dashboardGoldProvider.notifier).refresh(),
                child: Text('retry'.tr()),
              ),
              const GoldSourceLink(),
            ],
          ]),
        ),
      ),
    );
  }
}
