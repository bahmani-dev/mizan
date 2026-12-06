class DepthSample {
  final double depth; // metres
  final double confidence; // 0..1
  const DepthSample(this.depth, this.confidence);
}

class MeasurementFilter {
  static double? median(List<double> v) {
    if (v.isEmpty) return null;
    final s = [...v]..sort();
    final m = s.length ~/ 2;
    return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) / 2;
  }

  /// Drops invalid (<=0, NaN) and low-confidence samples, then returns the median.
  static double? robustDepth(List<DepthSample> samples, {double minConfidence = 0.5}) {
    final ok = samples
        .where((s) => s.depth.isFinite && s.depth > 0 && s.confidence >= minConfidence)
        .map((s) => s.depth)
        .toList();
    return median(ok);
  }

  /// Removes values further than [k] MADs from the median.
  static List<double> rejectOutliers(List<double> v, {double k = 3}) {
    final m = median(v);
    if (m == null) return [];
    final mad = median(v.map((x) => (x - m).abs()).toList())!;
    if (mad == 0) return v;
    return v.where((x) => (x - m).abs() <= k * mad).toList();
  }

  /// Exponential smoothing for continuous measurement.
  static double smooth(double? previous, double current, {double alpha = 0.3}) =>
      previous == null ? current : previous + alpha * (current - previous);

  /// Stable when the relative spread of recent values is under [tolerance].
  static bool isStable(List<double> recent, {double tolerance = 0.03}) {
    if (recent.length < 5) return false;
    final lo = recent.reduce((a, b) => a < b ? a : b);
    final hi = recent.reduce((a, b) => a > b ? a : b);
    return hi > 0 && (hi - lo) / hi <= tolerance;
  }
}
