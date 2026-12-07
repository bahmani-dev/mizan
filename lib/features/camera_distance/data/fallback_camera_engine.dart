import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../core/calibration_manager.dart';
import '../domain/entities.dart';
import '../domain/measurement_engine.dart';
import 'measurement_channel.dart';

/// Geometry-only engine for devices without ARCore/ARKit (SRS 6.3.4). No depth, so the
/// only mode is known-object (pinhole). Intrinsics are estimated from Camera2 info and
/// are therefore approximate; the UI says so.
class FallbackCameraEngine implements MeasurementEngine {
  Map<dynamic, dynamic>? _info;
  CameraIntrinsics? _intrinsics;
  double _viewW = 1, _viewH = 1, _upW = 1, _upH = 1;

  @override
  Future<DeviceCapabilities> getCapabilities() => MeasurementChannel.getCapabilities();

  @override
  Future<bool> requestCameraPermission() => MeasurementChannel.requestCameraPermission();

  @override
  Future<StartResult> start() async {
    try {
      _info = await MeasurementChannel.method.invokeMapMethod<dynamic, dynamic>('getFallbackCameraInfo');
    } on PlatformException {
      _info = null;
    }
    return StartResult.started;
  }

  /// Call once the preview is running. [previewW]/[previewH] are the camera plugin's
  /// preview size (landscape); the view is shown upright with BoxFit.cover.
  void configure({required double viewW, required double viewH, required double previewW, required double previewH}) {
    _viewW = viewW;
    _viewH = viewH;
    _upW = math.min(previewW, previewH);
    _upH = math.max(previewW, previewH);
    final i = _info;
    if (i == null) {
      _intrinsics = null;
      return;
    }
    try {
      _intrinsics = CalibrationManager.fromDeviceInfo(
        focalLengthMm: (i['focalLengthMm'] as num).toDouble(),
        sensorWidthMm: (i['sensorWidthMm'] as num).toDouble(),
        sensorHeightMm: (i['sensorHeightMm'] as num).toDouble(),
        imageWidth: _upH.round(), // landscape width of the sensor image
        imageHeight: _upW.round(),
      );
    } catch (_) {
      _intrinsics = null;
    }
  }

  @override
  Future<void> stop() async {}

  @override
  Stream<RawMeasurement> get measurements => const Stream.empty();

  @override
  Future<void> setTarget(double nx, double ny) async {}

  @override
  Future<PixelSpan?> pixelSpan(double x1, double y1, double x2, double y2) async {
    final k = _intrinsics;
    if (k == null) return null;
    final viewLen = math.sqrt(math.pow((x2 - x1) * _viewW, 2) + math.pow((y2 - y1) * _viewH, 2));
    final scale = CalibrationManager.viewToImageScale(_viewW, _viewH, _upW, _upH);
    return PixelSpan(pixelLength: viewLen * scale, focalPx: k.meanFocal);
  }

  @override
  CalibrationSource get calibrationSource =>
      _intrinsics == null ? CalibrationSource.none : CalibrationSource.deviceInfo;
}
