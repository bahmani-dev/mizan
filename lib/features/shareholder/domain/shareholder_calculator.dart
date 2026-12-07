import '../../../core/error/failures.dart';

enum AllocationMode {
  /// Each shareholder enters the amount they put in; ownership = their amount / total.
  byContribution,

  /// Total investment is entered once; each shareholder holds a percentage of it.
  byPercentage,
}

class ShareholderInput {
  final String name;
  final double value; // amount (byContribution) or percent (byPercentage)
  const ShareholderInput(this.name, this.value);
}

class ShareholderShare {
  final String name;
  final double ownershipPercent, contribution;

  /// Profit (+) or loss (−) share, rounded to cents.
  final double amount;

  /// amount / contribution × 100.
  final double returnPercent;

  /// contribution + amount.
  final double finalValue;
  const ShareholderShare({
    required this.name,
    required this.ownershipPercent,
    required this.contribution,
    required this.amount,
    required this.returnPercent,
    required this.finalValue,
  });
}

class AllocationResult {
  final AllocationMode mode;
  final double totalInvestment, revenue, expenses, net;
  final List<ShareholderShare> shares;
  const AllocationResult({
    required this.mode,
    required this.totalInvestment,
    required this.revenue,
    required this.expenses,
    required this.net,
    required this.shares,
  });

  bool get isProfit => net > 0;
  bool get isLoss => net < 0;

  /// Always equals [net] to the cent.
  double get allocatedTotal => shares.fold(0.0, (a, s) => a + s.amount);
}

/// Standard pro-rata allocation:
///   net            = revenue − expenses          (investment is capital, not an expense)
///   ownership_i    = contribution_i / Σ contribution   (or the entered percentage)
///   share_i        = net × ownership_i           (losses are shared identically)
/// Shares are rounded to cents with the largest-remainder method so that
/// Σ share_i == net exactly.
class ShareholderCalculator {
  static const maxShareholders = 50;
  static const percentTolerance = 0.01;

  static AllocationResult allocate({
    required AllocationMode mode,
    required List<ShareholderInput> shareholders,
    required double revenue,
    required double expenses,
    double? totalInvestment,
  }) {
    if (shareholders.isEmpty || shareholders.length > maxShareholders) {
      throw const InvalidInputFailure('Invalid number of shareholders');
    }
    if (!revenue.isFinite || !expenses.isFinite || revenue < 0 || expenses < 0) {
      throw const InvalidInputFailure('Revenue and expenses must be zero or more');
    }
    for (final s in shareholders) {
      if (!s.value.isFinite || s.value <= 0) throw const InvalidInputFailure('Values must be greater than zero');
    }

    final weights = [for (final s in shareholders) s.value];
    final sum = weights.fold(0.0, (a, b) => a + b);
    late final double investment;
    late final List<double> contributions;

    if (mode == AllocationMode.byContribution) {
      investment = sum;
      contributions = weights;
    } else {
      if (totalInvestment == null || !totalInvestment.isFinite || totalInvestment <= 0) {
        throw const InvalidInputFailure('Total investment is required');
      }
      if (weights.any((w) => w > 100)) throw const PercentRangeFailure();
      if ((sum - 100).abs() > percentTolerance) throw const AllocationMismatchFailure();
      investment = totalInvestment;
      contributions = [for (final w in weights) totalInvestment * w / sum];
    }

    final netCents = ((revenue - expenses) * 100).round();
    final cents = splitCents(netCents, weights);

    return AllocationResult(
      mode: mode,
      totalInvestment: investment,
      revenue: revenue,
      expenses: expenses,
      net: netCents / 100,
      shares: [
        for (var i = 0; i < shareholders.length; i++)
          ShareholderShare(
            name: shareholders[i].name,
            ownershipPercent: weights[i] / sum * 100,
            contribution: contributions[i],
            amount: cents[i] / 100,
            returnPercent: cents[i] / 100 / contributions[i] * 100,
            finalValue: contributions[i] + cents[i] / 100,
          ),
      ],
    );
  }

  /// Splits [totalCents] (may be negative) in proportion to [weights] so the
  /// parts add up exactly to the total (largest-remainder method).
  static List<int> splitCents(int totalCents, List<double> weights) {
    final sign = totalCents < 0 ? -1 : 1;
    final abs = totalCents.abs();
    final sum = weights.fold(0.0, (a, b) => a + b);
    final exact = [for (final w in weights) abs * w / sum];
    final parts = [for (final e in exact) e.floor()];
    final rem = abs - parts.fold(0, (a, b) => a + b);
    final order = List<int>.generate(weights.length, (i) => i)
      ..sort((a, b) {
        final c = (exact[b] - parts[b]).compareTo(exact[a] - parts[a]);
        return c != 0 ? c : a.compareTo(b);
      });
    for (var k = 0; k < rem && k < order.length; k++) {
      parts[order[k]]++;
    }
    return [for (final p in parts) sign * p];
  }
}
