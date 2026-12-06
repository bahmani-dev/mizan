import '../../../core/error/failures.dart';

class Shareholder {
  final String name;
  final double contribution;
  const Shareholder(this.name, this.contribution);
}

class ShareResult {
  final String name;
  final double percentage, amount;
  const ShareResult(this.name, this.percentage, this.amount);
}

class ShareholderCalculator {
  /// Allocates (revenue - expenses) proportionally to contribution.
  /// Allocation model is a default pending SRS section 22 confirmation.
  static List<ShareResult> allocate({
    required List<Shareholder> shareholders,
    required double revenue,
    required double expenses,
  }) {
    if (shareholders.isEmpty) throw const InvalidInputFailure('Add at least one shareholder');
    if (revenue < 0 || expenses < 0) throw const InvalidInputFailure('Revenue/expenses cannot be negative');
    if (shareholders.any((s) => s.contribution < 0)) throw const InvalidInputFailure('Invalid contribution');
    final total = shareholders.fold<double>(0, (a, s) => a + s.contribution);
    if (total <= 0) throw const InvalidInputFailure('Total contribution must be positive');
    final net = revenue - expenses;
    return [
      for (final s in shareholders)
        ShareResult(s.name, s.contribution / total * 100, net * s.contribution / total),
    ];
  }
}
