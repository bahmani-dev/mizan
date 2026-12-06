import 'dart:math' as math;
import '../../../core/error/failures.dart';

class Point3D {
  final double x, y, z;
  const Point3D(this.x, this.y, this.z);
}

class DistanceCalculator {
  /// Reconstructs a camera-relative 3D point from pixel (u,v), depth Z and intrinsics.
  static Point3D reconstruct({
    required double u, required double v, required double depthZ,
    required double fx, required double fy, required double cx, required double cy,
  }) {
    if (fx <= 0 || fy <= 0 || depthZ <= 0) throw const InvalidInputFailure('Invalid intrinsics or depth');
    return Point3D((u - cx) * depthZ / fx, (v - cy) * depthZ / fy, depthZ);
  }

  /// Straight-line camera-to-point distance (not the same as axis depth Z).
  static double euclidean(Point3D p) => math.sqrt(p.x * p.x + p.y * p.y + p.z * p.z);

  /// Pinhole model: valid only if the object is roughly parallel to the image plane.
  static double pinhole({
    required double focalLengthPixels,
    required double actualDimension,
    required double pixelDimension,
  }) {
    if (pixelDimension <= 0 || focalLengthPixels <= 0 || actualDimension <= 0) {
      throw const InvalidInputFailure('Invalid pinhole inputs');
    }
    return focalLengthPixels * actualDimension / pixelDimension;
  }

  /// Maps image coordinates to depth-map coordinates (resolutions may differ).
  static (double, double) imageToDepth(
      double u, double v, int imgW, int imgH, int depthW, int depthH) =>
      (u * depthW / imgW, v * depthH / imgH);
}
