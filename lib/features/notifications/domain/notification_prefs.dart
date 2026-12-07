class NotificationPrefs {
  final bool masterEnabled, ratesEnabled, goldEnabled, quietEnabled;
  final int timeMinutes, quietStartMinutes, quietEndMinutes; // minutes after midnight, 0..1439

  const NotificationPrefs({
    this.masterEnabled = false, // off until the user opts in (permission is requested then)
    this.ratesEnabled = false,
    this.goldEnabled = false,
    this.timeMinutes = 9 * 60,
    this.quietEnabled = false,
    this.quietStartMinutes = 22 * 60,
    this.quietEndMinutes = 7 * 60,
  });

  NotificationPrefs copyWith({
    bool? masterEnabled,
    bool? ratesEnabled,
    bool? goldEnabled,
    bool? quietEnabled,
    int? timeMinutes,
    int? quietStartMinutes,
    int? quietEndMinutes,
  }) =>
      NotificationPrefs(
        masterEnabled: masterEnabled ?? this.masterEnabled,
        ratesEnabled: ratesEnabled ?? this.ratesEnabled,
        goldEnabled: goldEnabled ?? this.goldEnabled,
        quietEnabled: quietEnabled ?? this.quietEnabled,
        timeMinutes: timeMinutes ?? this.timeMinutes,
        quietStartMinutes: quietStartMinutes ?? this.quietStartMinutes,
        quietEndMinutes: quietEndMinutes ?? this.quietEndMinutes,
      );

  Map<String, dynamic> toJson() => {
        'masterEnabled': masterEnabled,
        'ratesEnabled': ratesEnabled,
        'goldEnabled': goldEnabled,
        'quietEnabled': quietEnabled,
        'timeMinutes': timeMinutes,
        'quietStartMinutes': quietStartMinutes,
        'quietEndMinutes': quietEndMinutes,
      };

  factory NotificationPrefs.fromJson(Map<String, dynamic> j) {
    const d = NotificationPrefs();
    int m(String k, int def) => ((j[k] as num?)?.toInt() ?? def).clamp(0, 1439);
    return NotificationPrefs(
      masterEnabled: j['masterEnabled'] == true,
      ratesEnabled: j['ratesEnabled'] == true,
      goldEnabled: j['goldEnabled'] == true,
      quietEnabled: j['quietEnabled'] == true,
      timeMinutes: m('timeMinutes', d.timeMinutes),
      quietStartMinutes: m('quietStartMinutes', d.quietStartMinutes),
      quietEndMinutes: m('quietEndMinutes', d.quietEndMinutes),
    );
  }
}
