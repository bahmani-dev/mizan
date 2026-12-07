import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../domain/entities.dart';

/// Icon + text (not colour alone) so the status is accessible in light and dark themes.
class FreshnessChip extends StatelessWidget {
  final DataFreshness freshness;
  const FreshnessChip(this.freshness, {super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (icon, key, color) = switch (freshness) {
      DataFreshness.fresh => (
          Icons.check_circle,
          'fresh',
          dark ? Colors.greenAccent.shade200 : Colors.green.shade800
        ),
      DataFreshness.cached => (
          Icons.history,
          'cached',
          dark ? Colors.amber.shade300 : Colors.orange.shade900
        ),
      DataFreshness.outdated => (
          Icons.warning_amber_rounded,
          'outdated',
          dark ? Colors.redAccent.shade100 : Colors.red.shade800
        ),
    };
    return Chip(
      avatar: Icon(icon, size: 18, color: color),
      label: Text(key.tr(),
          style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: color),
      backgroundColor: Colors.transparent,
    );
  }
}

String? freshnessNoteKey(DataFreshness f) => switch (f) {
      DataFreshness.fresh => null,
      DataFreshness.cached => 'cached_note',
      DataFreshness.outdated => 'outdated_note',
    };
