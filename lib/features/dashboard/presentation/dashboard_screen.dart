import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../settings/presentation/language_menu.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../exchange_rates/presentation/widgets/rates_card.dart';
import '../../gold_calculator/presentation/widgets/gold_card.dart';
import 'tool_catalog.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topics = ref.watch(topicsProvider);
    final favs = ref.watch(favoritesProvider);
    final favNotifier = ref.read(favoritesProvider.notifier);
    final text = Theme.of(context).textTheme;

    Widget header(String key, {Widget? trailing}) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Row(children: [
            Expanded(child: Text(key.tr(), style: text.titleMedium)),
            if (trailing != null) trailing,
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text('app_name'.tr()), actions: [
        const LanguageMenu(),
        IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings')),
      ]),
      body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            // 1. Topics of interest: always at the very top.
            header('my_topics',
                trailing: TextButton(
                    onPressed: () => context.push('/topics?edit=true'),
                    child: Text('edit'.tr()))),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final k in topics)
                ActionChip(
                  avatar: Icon(topicIcons[k], size: 18),
                  label: Text('topic_$k'.tr()),
                  onPressed: () {
                    final t = toolFor(k);
                    if (t != null) {
                      context.push(t.route);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('coming_soon'.tr())));
                    }
                  },
                ),
            ]),

            // 2. Favorites (reorderable).
            header('favorites'),
            if (favs.isEmpty)
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('favorites_empty'.tr())))
            else
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                onReorder: favNotifier.reorder,
                children: [
                  for (final k in favs)
                    if (toolFor(k) case final t?)
                      Card(
                        key: ValueKey(k),
                        child: ListTile(
                          leading: Icon(t.icon),
                          title: Text(t.key.tr()),
                          onTap: () => context.push(t.route),
                          trailing: IconButton(
                            icon: const Icon(Icons.star),
                            onPressed: () => favNotifier.toggle(k),
                          ),
                        ),
                      ),
                ],
              ),

            // 3. Exchange rates.
            header('exchange_rates'),
            const RatesCard(),

            // 3b. Gold prices.
            header('gold_prices'),
            const GoldCard(),

            // 4. All tools.
            header('all_tools'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final t in tools)
                  Card(
                    child: InkWell(
                      onTap: () => context.push(t.route),
                      child: Stack(children: [
                        Center(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(t.icon, size: 40),
                            const SizedBox(height: 8),
                            Text(t.key.tr()),
                          ]),
                        ),
                        PositionedDirectional(
                          top: 0,
                          end: 0,
                          child: IconButton(
                            icon: Icon(favs.contains(t.key)
                                ? Icons.star
                                : Icons.star_border),
                            onPressed: () => favNotifier.toggle(t.key),
                          ),
                        ),
                      ]),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ]),
    );
  }
}
