import '../domain/entities.dart';
import 'distance_calculator.dart';

class KnownObjectResult {
  final double distanceMeters, confidence;
  final double? depthMeters, discrepancy;
  final List<String> warnings;
  final bool depthAgrees;
  const KnownObjectResult({
    required this.distanceMeters,
    required this.confidence,
    required this.warnings,
    this.depthMeters,
    this.discrepancy,
    this.depthAgrees = false,
  });
}

/// Distance = (FocalLengthPixels × ActualObjectDimension) / PixelDimension.
/// Valid only if the measured edge is roughly parallel to the image plane; when native
/// depth is available the two results are compared and disagreement is reported.
class KnownObjectMeasurement {
  static KnownObjectResult compute({
    required double focalLengthPx,
    required double actualDimensionMeters,
    required double pixelDimension,
    required CalibrationSource source,
    double? depthMeters,
    double depthConfidence = 0,
  }) {
    final distance = DistanceCalculator.pinhole(
      focalLengthPixels: focalLengthPx,
      actualDimension: actualDimensionMeters,
      pixelDimension: pixelDimension,
    );

    // Heuristic confidence (not a validated accuracy figure).
    var conf = switch (source) {
      CalibrationSource.nativeIntrinsics => 0.6,
      CalibrationSource.deviceInfo => 0.4,
      CalibrationSource.knownObject => 0.35,
      CalibrationSource.none => 0.2,
    };
    final warnings = <String>[];
    if (pixelDimension < 30) {
      conf *= 0.6;
      warnings.add('dist_warn_small_pixels');
    } else if (pixelDimension < 60) {
      conf *= 0.8;
    }
    if (distance < 0.2 || distance > 30) warnings.add('dist_warn_range');

    double? disc;
    var agrees = false;
    if (depthMeters != null && depthMeters > 0 && depthConfidence >= 0.5) {
      disc = (distance - depthMeters).abs() / depthMeters;
      if (disc > 0.15) {
        warnings.add('dist_warn_mismatch');
        conf *= 0.7;
      } else {
        agrees = true;
        conf = conf + 0.2 > 0.9 ? 0.9 : conf + 0.2;
      }
    }
    return KnownObjectResult(
      distanceMeters: distance,
      confidence: conf,
      warnings: warnings,
      depthMeters: depthMeters,
      discrepancy: disc,
      depthAgrees: agrees,
    );
  }
}
