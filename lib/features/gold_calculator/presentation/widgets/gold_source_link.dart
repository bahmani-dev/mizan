import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// goldApi.dev's free plan requires a visible link near the prices.
class GoldSourceLink extends StatelessWidget {
  const GoldSourceLink({super.key});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => launchUrl(Uri.parse('https://goldapi.dev'),
            mode: LaunchMode.externalApplication),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            'gold_source'.tr(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  decoration: TextDecoration.underline,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
      );
}
