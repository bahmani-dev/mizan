import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../dashboard/presentation/tool_catalog.dart';
import '../../settings/presentation/language_menu.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/topics.dart';

class TopicsScreen extends ConsumerStatefulWidget {
  final bool editing;
  const TopicsScreen({super.key, this.editing = false});
  @override
  ConsumerState<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends ConsumerState<TopicsScreen> {
  late final Set<String> selected = {...ref.read(topicsProvider)};

  Future<void> _continue() async {
    await ref.read(topicsProvider.notifier).set(selected);
    if (!mounted) return;
    widget.editing ? context.pop() : context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text('topics_title'.tr()),
          actions: const [LanguageMenu()],
        ),
        body: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text('topics_subtitle'.tr(),
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final k in topicKeys)
                  FilterChip(
                    avatar: Icon(topicIcons[k], size: 18),
                    label: Text('topic_$k'.tr()),
                    selected: selected.contains(k),
                    onSelected: (v) => setState(
                        () => v ? selected.add(k) : selected.remove(k)),
                  ),
              ]),
            ]),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (selected.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('select_one'.tr(),
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: selected.isEmpty ? null : _continue,
                    child: Text('continue'.tr()),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      );
}
