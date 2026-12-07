import 'package:flutter/services.dart';
import '../domain/entities.dart';
import '../domain/measurement_engine.dart';
import 'measurement_channel.dart';

/// ARCore (Android) / ARKit (iOS) engine. Depth is processed natively; only compact
/// samples cross the channel (SRS 6.3.10).
class NativeMeasurementEngine implements MeasurementEngine {
  Stream<RawMeasurement>? _stream;

  @override
  Future<DeviceCapabilities> getCapabilities() => MeasurementChannel.getCapabilities();

  @override
  Future<bool> requestCameraPermission() => MeasurementChannel.requestCameraPermission();

  @override
  Future<StartResult> start() async {
    final r = await MeasurementChannel.method.invokeMethod<String>('start');
    return r == 'install_requested' ? StartResult.installRequired : StartResult.started;
  }

  @override
  Future<void> stop() async {
    try {
      await MeasurementChannel.method.invokeMethod<void>('stop');
    } on PlatformException {
      // already stopped
    }
  }

  @override
  Stream<RawMeasurement> get measurements => _stream ??= MeasurementChannel.events
      .receiveBroadcastStream()
      .where((e) => e is Map)
      .map((e) => RawMeasurement.fromMap(e as Map));

  @override
  Future<void> setTarget(double nx, double ny) =>
      MeasurementChannel.method.invokeMethod<void>('setTarget', {'x': nx, 'y': ny});

  @override
  Future<PixelSpan?> pixelSpan(double x1, double y1, double x2, double y2) async {
    final m = await MeasurementChannel.method
        .invokeMapMethod<dynamic, dynamic>('pixelSpan', {'x1': x1, 'y1': y1, 'x2': x2, 'y2': y2});
    return m == null ? null : PixelSpan.fromMap(m);
  }

  @override
  CalibrationSource get calibrationSource => CalibrationSource.nativeIntrinsics;
}
