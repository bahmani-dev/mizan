import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/notification_planner.dart';
import '../domain/notification_prefs.dart';
import 'notification_controller.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  Future<int?> _pick(BuildContext context, int minutes) async {
    final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));
    return t == null ? null : t.hour * 60 + t.minute;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(notificationControllerProvider);
    final p = s.prefs;
    final topics = ref.watch(topicsProvider);
    final c = ref.read(notificationControllerProvider.notifier);
    final text = Theme.of(context).textTheme;
    final effective = NotificationPlanner.effectiveMinutes(p);

    Widget time(String label, int minutes, ValueChanged<int> onPick,
            {bool enabled = true}) =>
        ListTile(
          enabled: enabled,
          title: Text(label),
          trailing: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(NotificationPlanner.formatMinutes(minutes),
                style: text.titleMedium),
          ),
          onTap: enabled
              ? () async {
                  final m = await _pick(context, minutes);
                  if (m != null) onPick(m);
                }
              : null,
        );

    Widget kindSwitch(String titleKey, bool value, bool topicOn,
            ValueChanged<bool> onChanged) =>
        SwitchListTile(
          title: Text(titleKey.tr()),
          subtitle: topicOn ? null : Text('notif_topic_hint'.tr()),
          value: value && topicOn,
          onChanged: (p.masterEnabled && topicOn) ? onChanged : null,
        );

    return Scaffold(
      appBar: AppBar(title: Text('notifications'.tr())),
      body: ListView(children: [
        SwitchListTile(
          title: Text('notif_master'.tr()),
          value: p.masterEnabled,
          onChanged: (v) => c.update(p.copyWith(masterEnabled: v)),
        ),
        if (s.permissionDenied)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text('notif_denied'.tr(),
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        if (!s.firebaseReady)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text('notif_fcm_unavailable'.tr(), style: text.bodySmall),
          ),
        const Divider(),
        kindSwitch('notif_rates', p.ratesEnabled, topics.contains('currency'),
            (v) => c.update(p.copyWith(ratesEnabled: v))),
        kindSwitch('notif_gold', p.goldEnabled, topics.contains('gold'),
            (v) => c.update(p.copyWith(goldEnabled: v))),
        const Divider(),
        time('notif_time'.tr(), p.timeMinutes,
            (m) => c.update(p.copyWith(timeMinutes: m)),
            enabled: p.masterEnabled),
        if (effective != p.timeMinutes)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
                'notif_effective'
                    .tr(args: [NotificationPlanner.formatMinutes(effective)]),
                style: text.bodySmall),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text('notif_time_note'.tr(), style: text.bodySmall),
        ),
        const Divider(),
        SwitchListTile(
          title: Text('notif_quiet'.tr()),
          value: p.quietEnabled,
          onChanged: p.masterEnabled
              ? (v) => c.update(p.copyWith(quietEnabled: v))
              : null,
        ),
        if (p.quietEnabled) ...[
          time('notif_quiet_start'.tr(), p.quietStartMinutes,
              (m) => c.update(p.copyWith(quietStartMinutes: m))),
          time('notif_quiet_end'.tr(), p.quietEndMinutes,
              (m) => c.update(p.copyWith(quietEndMinutes: m))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Text('notif_quiet_note'.tr(), style: text.bodySmall),
          ),
        ],
      ]),
    );
  }
}
