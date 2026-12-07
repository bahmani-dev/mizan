import 'dart:math' as math;
import '../domain/entities.dart';
import 'measurement_filter.dart';

class MeasurementLimits {
  static const depthMin = 0.2, depthReliableMax = 5.0;
  static const geometryMin = 0.2, geometryMax = 30.0;
  static (double, double) range(MeasurementTechnology t) => t == MeasurementTechnology.geometry
      ? (geometryMin, geometryMax)
      : (depthMin, depthReliableMax);
}

class ProcessedMeasurement {
  final Measurement? measurement;
  final QualityStatus quality;
  final String? hintKey;
  const ProcessedMeasurement(this.measurement, this.quality, this.hintKey);
}

/// Dedicated measurement-processing layer (SRS 6.3.6): invalid rejection, confidence
/// threshold, outlier rejection, median + temporal smoothing, stability, quality.
class MeasurementProcessor {
  final int window;
  final double minConfidence;
  final DeviceCapabilities? capabilities;
  CalibrationSource calibration;

  final List<double> _dist = [];
  final List<double> _conf = [];
  double? _smoothed;
  int _invalid = 0;

  MeasurementProcessor({
    this.window = 8,
    this.minConfidence = 0.5,
    this.capabilities,
    this.calibration = CalibrationSource.none,
  });

  void reset() {
    _dist.clear();
    _conf.clear();
    _smoothed = null;
    _invalid = 0;
  }

  ProcessedMeasurement add(RawMeasurement raw) {
    final d = raw.distanceMeters;
    if (raw.reason == 'not_tracking') return _invalidSample('dist_hint_tracking');
    if (d == null || !d.isFinite || d <= 0) return _invalidSample('dist_hint_low_conf');
    if (raw.confidence < minConfidence) return _invalidSample('dist_hint_low_conf');
    _invalid = 0;

    // A big jump means the user aimed at something else: restart the window.
    if (_smoothed != null && (d - _smoothed!).abs() / _smoothed! > 0.25) reset();

    _dist.add(d);
    _conf.add(raw.confidence);
    while (_dist.length > window) {
      _dist.removeAt(0);
      _conf.removeAt(0);
    }
    final inliers = MeasurementFilter.rejectOutliers(_dist);
    final med = MeasurementFilter.median(inliers) ?? d;
    _smoothed = MeasurementFilter.smooth(_smoothed, med, alpha: 0.4);

    final tail = _dist.sublist(math.max(0, _dist.length - 5));
    final stable = MeasurementFilter.isStable(tail, tolerance: 0.03);
    final meanConf = _conf.reduce((a, b) => a + b) / _conf.length;
    final (lo, hi) = MeasurementLimits.range(raw.technology);
    final value = _smoothed!;

    String? hint;
    QualityStatus q;
    if (value < lo) {
      q = QualityStatus.poor;
      hint = 'dist_hint_too_close';
    } else if (value > hi) {
      q = QualityStatus.poor;
      hint = 'dist_hint_too_far';
    } else if (stable && meanConf >= 0.75 && _dist.length >= 5) {
      q = QualityStatus.good;
    } else if (meanConf >= 0.5) {
      q = QualityStatus.fair;
      if (!stable) hint = 'dist_hint_hold_steady';
    } else {
      q = QualityStatus.poor;
      hint = 'dist_hint_low_conf';
    }

    return ProcessedMeasurement(
      Measurement(
        distanceMeters: value,
        technology: raw.technology,
        confidence: meanConf,
        level: levelOf(meanConf),
        timestamp: raw.timestamp,
        quality: q,
        capabilities: capabilities,
        calibration: calibration,
      ),
      q,
      hint,
    );
  }

  ProcessedMeasurement _invalidSample(String hint) {
    _invalid++;
    if (_invalid >= 5) reset();
    return ProcessedMeasurement(null, QualityStatus.unavailable, hint);
  }
}

/// Unit conversion and display precision. Precision is deliberately coarse so the UI
/// never implies accuracy it has not validated (SRS 6.3.6).
class MeasurementFormatter {
  static double convert(double meters, DistanceUnit u) => switch (u) {
        DistanceUnit.meters => meters,
        DistanceUnit.centimeters => meters * 100,
        DistanceUnit.feet => meters / 0.3048,
        DistanceUnit.inches => meters / 0.0254,
      };

  static double toMeters(double value, DistanceUnit u) => switch (u) {
        DistanceUnit.meters => value,
        DistanceUnit.centimeters => value / 100,
        DistanceUnit.feet => value * 0.3048,
        DistanceUnit.inches => value * 0.0254,
      };

  static String unitLabel(DistanceUnit u) => switch (u) {
        DistanceUnit.meters => 'm',
        DistanceUnit.centimeters => 'cm',
        DistanceUnit.feet => 'ft',
        DistanceUnit.inches => 'in',
      };

  static double _step(DistanceUnit u, MeasurementTechnology t) {
    final depth = t != MeasurementTechnology.geometry;
    return switch (u) {
      DistanceUnit.meters => depth ? 0.01 : 0.1,
      DistanceUnit.centimeters => depth ? 1 : 10,
      DistanceUnit.feet => depth ? 0.1 : 0.5,
      DistanceUnit.inches => depth ? 1 : 5,
    };
  }

  static String format(double meters, DistanceUnit u, MeasurementTechnology t) {
    final step = _step(u, t);
    final v = (convert(meters, u) / step).round() * step;
    final decimals = step >= 1 ? 0 : (step >= 0.1 ? 1 : 2);
    return v.toStringAsFixed(decimals);
  }
}
