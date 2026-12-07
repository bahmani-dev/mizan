import 'notification_prefs.dart';

enum NotificationKind { rates, gold }

/// Pure scheduling / gating rules (no platform code), shared by the app and the FCM background handler.
class NotificationPlanner {
  /// Overnight windows (e.g. 22:00-07:00) are supported. start == end means "no quiet time".
  static bool isInQuietHours(int minute, int start, int end) {
    if (start == end) return false;
    return start < end ? (minute >= start && minute < end) : (minute >= start || minute < end);
  }

  /// If the preferred time falls inside quiet hours it moves to the moment they end.
  static int effectiveMinutes(NotificationPrefs p) =>
      p.quietEnabled && isInQuietHours(p.timeMinutes, p.quietStartMinutes, p.quietEndMinutes)
          ? p.quietEndMinutes
          : p.timeMinutes;

  /// A kind is active only if the master switch, its own switch AND its topic of interest are on.
  static Set<NotificationKind> activeKinds(NotificationPrefs p, List<String> topics) => {
        if (p.masterEnabled && p.ratesEnabled && topics.contains('currency')) NotificationKind.rates,
        if (p.masterEnabled && p.goldEnabled && topics.contains('gold')) NotificationKind.gold,
      };

  /// FCM topics are per language so the server can send localized text: rates_en, gold_fa, ...
  static Set<String> fcmTopics(NotificationPrefs p, List<String> topics, String languageCode) => {
        for (final k in activeKinds(p, topics))
          switch (k) {
            NotificationKind.rates => 'rates_$languageCode',
            NotificationKind.gold => 'gold_$languageCode',
          }
      };

  /// Gate for notifications that arrive while the app runs (foreground / data-only FCM).
  static bool shouldShowNow(NotificationPrefs p, DateTime now) {
    if (!p.masterEnabled) return false;
    if (!p.quietEnabled) return true;
    return !isInQuietHours(now.hour * 60 + now.minute, p.quietStartMinutes, p.quietEndMinutes);
  }

  static String formatMinutes(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}
