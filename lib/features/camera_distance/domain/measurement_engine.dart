import 'entities.dart';

enum StartResult { started, installRequired }

/// Common interface (SRS 6.3.9): Flutter never needs to know whether a result came
/// from ARCore, ARKit or camera geometry.
abstract class MeasurementEngine {
  Future<DeviceCapabilities> getCapabilities();
  Future<bool> requestCameraPermission();
  Future<StartResult> start();
  Future<void> stop();

  /// Compact, throttled samples at the current target point (never full depth maps).
  Stream<RawMeasurement> get measurements;

  /// Normalised view coordinates (0..1) the continuous stream should measure.
  Future<void> setTarget(double nx, double ny);

  /// Pixel distance between two normalised view points + depth at their midpoint if available.
  Future<PixelSpan?> pixelSpan(double x1, double y1, double x2, double y2);

  CalibrationSource get calibrationSource;
}
