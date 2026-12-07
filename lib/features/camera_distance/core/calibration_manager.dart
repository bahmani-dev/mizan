import 'dart:math' as math;
import '../../../core/error/failures.dart';
import '../domain/entities.dart';

class CameraIntrinsics {
  final double fx, fy, cx, cy;
  final int width, height;
  const CameraIntrinsics({
    required this.fx,
    required this.fy,
    required this.cx,
    required this.cy,
    required this.width,
    required this.height,
  });

  double get meanFocal => (fx + fy) / 2;

  /// Intrinsics for the same camera at another resolution (e.g. depth map vs colour image).
  CameraIntrinsics scaledTo(int w, int h) => CameraIntrinsics(
        fx: fx * w / width,
        fy: fy * h / height,
        cx: cx * w / width,
        cy: cy * h / height,
        width: w,
        height: h,
      );
}

class CalibrationResult {
  final CameraIntrinsics? intrinsics;
  final CalibrationSource source;
  const CalibrationResult(this.intrinsics, this.source);

  /// Device-info and known-object calibration are estimates.
  bool get approximate => source == CalibrationSource.deviceInfo || source == CalibrationSource.knownObject;
}

/// Calibration hierarchy (SRS 6.3.5):
///   1. native camera intrinsics  2. device camera info  3. (checkerboard: development only)
///   4. known-object calibration  5. AR tracking / depth confidence (handled by the processor).
/// Users are never asked to run checkerboard calibration.
class CalibrationManager {
  CameraIntrinsics? nativeIntrinsics;
  CameraIntrinsics? deviceInfo;
  CameraIntrinsics? knownObject;

  CalibrationResult resolve() {
    if (nativeIntrinsics != null) return CalibrationResult(nativeIntrinsics, CalibrationSource.nativeIntrinsics);
    if (deviceInfo != null) return CalibrationResult(deviceInfo, CalibrationSource.deviceInfo);
    if (knownObject != null) return CalibrationResult(knownObject, CalibrationSource.knownObject);
    return const CalibrationResult(null, CalibrationSource.none);
  }

  /// Camera2-style characteristics -> pixel focal lengths, assuming the image spans the sensor width.
  static CameraIntrinsics fromDeviceInfo({
    required double focalLengthMm,
    required double sensorWidthMm,
    required double sensorHeightMm,
    required int imageWidth,
    required int imageHeight,
  }) {
    if (focalLengthMm <= 0 || sensorWidthMm <= 0 || sensorHeightMm <= 0 || imageWidth <= 0 || imageHeight <= 0) {
      throw const InvalidInputFailure('Invalid camera info');
    }
    return CameraIntrinsics(
      fx: focalLengthMm / sensorWidthMm * imageWidth,
      fy: focalLengthMm / sensorHeightMm * imageHeight,
      cx: imageWidth / 2,
      cy: imageHeight / 2,
      width: imageWidth,
      height: imageHeight,
    );
  }

  /// Focal length in pixels from an object of known size at a known distance.
  static double focalFromKnownObject({
    required double pixelDimension,
    required double actualDimension,
    required double knownDistance,
  }) {
    if (pixelDimension <= 0 || actualDimension <= 0 || knownDistance <= 0) {
      throw const InvalidInputFailure('Invalid calibration inputs');
    }
    return pixelDimension * knownDistance / actualDimension;
  }

  /// Image pixels per view pixel when the image is shown with BoxFit.cover.
  static double viewToImageScale(double viewW, double viewH, double imageW, double imageH) {
    if (viewW <= 0 || viewH <= 0 || imageW <= 0 || imageH <= 0) {
      throw const InvalidInputFailure('Invalid sizes');
    }
    return 1 / math.max(viewW / imageW, viewH / imageH);
  }
}
