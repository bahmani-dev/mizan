import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/features/camera_distance/domain/entities.dart';
import 'package:mizan/features/camera_distance/domain/measurement_engine.dart';
import 'package:mizan/features/camera_distance/presentation/distance_controller.dart';

class FakeEngine implements MeasurementEngine {
  final DeviceCapabilities caps;
  bool permission;
  final events = StreamController<RawMeasurement>.broadcast();
  PixelSpan? span;
  (double, double)? target;
  int starts = 0, stops = 0;
  FakeEngine(this.caps, {this.permission = true, this.span});
  @override
  Future<DeviceCapabilities> getCapabilities() async => caps;
  @override
  Future<bool> requestCameraPermission() async => permission;
  @override
  Future<StartResult> start() async {
    starts++;
    return StartResult.started;
  }

  @override
  Future<void> stop() async => stops++;
  @override
  Stream<RawMeasurement> get measurements => events.stream;
  @override
  Future<void> setTarget(double nx, double ny) async => target = (nx, ny);
  @override
  Future<PixelSpan?> pixelSpan(double x1, double y1, double x2, double y2) async => span;
  @override
  CalibrationSource get calibrationSource => CalibrationSource.nativeIntrinsics;
}

RawMeasurement raw(double d) => RawMeasurement(
    distanceMeters: d, confidence: 0.9, technology: MeasurementTechnology.arcoreDepth, timestamp: DateTime.utc(2026, 12, 6));

ProviderContainer make(FakeEngine e) {
  final c = ProviderContainer(overrides: [nativeEngineProvider.overrideWithValue(e)]);
  addTearDown(c.dispose);
  c.listen(distanceControllerProvider, (_, __) {});
  return c;
}

void main() {
  test('permission denied', () async {
    final c = make(FakeEngine(const DeviceCapabilities(arcoreSupported: true), permission: false));
    await c.read(distanceControllerProvider.notifier).initialize();
    expect(c.read(distanceControllerProvider).phase, DistancePhase.permissionDenied);
  });

  test('unsupported device', () async {
    final c = make(FakeEngine(const DeviceCapabilities()));
    await c.read(distanceControllerProvider.notifier).initialize();
    expect(c.read(distanceControllerProvider).phase, DistancePhase.unsupported);
  });

  test('depth device: streams are processed into a measurement; reset clears it', () async {
    final e = FakeEngine(const DeviceCapabilities(arcoreSupported: true, arcoreDepthSupported: true));
    final c = make(e);
    final n = c.read(distanceControllerProvider.notifier);
    await n.initialize();
    expect(c.read(distanceControllerProvider).mode, MeasurementMode.point);
    await n.startEngine();
    expect(e.starts, 1);
    for (final d in [2.0, 2.0, 2.01, 1.99, 2.0, 2.0]) {
      e.events.add(raw(d));
      await Future<void>.delayed(Duration.zero);
    }
    final s = c.read(distanceControllerProvider);
    expect(s.measurement!.distanceMeters, closeTo(2.0, 0.03));
    expect(s.quality, QualityStatus.good);
    n.reset();
    expect(c.read(distanceControllerProvider).measurement, isNull);
  });

  test('tap moves the native target', () async {
    final e = FakeEngine(const DeviceCapabilities(arcoreSupported: true, arcoreDepthSupported: true));
    final c = make(e);
    final n = c.read(distanceControllerProvider.notifier);
    await n.initialize();
    await n.startEngine();
    await n.onTap(0.25, 0.75);
    expect(e.target, (0.25, 0.75));
    expect(c.read(distanceControllerProvider).target, (x: 0.25, y: 0.75));
  });

  test('known object: needs size, then two taps give a pinhole distance with depth cross-check', () async {
    final e = FakeEngine(const DeviceCapabilities(arcoreSupported: true, arcoreDepthSupported: true),
        span: const PixelSpan(pixelLength: 100, focalPx: 1000, depthMeters: 2.05, depthConfidence: 0.9));
    final c = make(e);
    final n = c.read(distanceControllerProvider.notifier);
    await n.initialize();
    await n.startEngine();
    n.setMode(MeasurementMode.knownObject);
    await n.onTap(0.3, 0.5);
    expect(c.read(distanceControllerProvider).messageKey, 'dist_enter_size');
    n.setObjectSize(0.2);
    await n.onTap(0.3, 0.5);
    await n.onTap(0.5, 0.5);
    final s = c.read(distanceControllerProvider);
    expect(s.measurement!.distanceMeters, closeTo(2.0, 1e-9));
    expect(s.known!.depthAgrees, true);
    expect(s.quality, QualityStatus.good);
    expect(s.measurement!.technology, MeasurementTechnology.geometry);
  });

  test('device without depth only offers known-object', () async {
    final c = make(FakeEngine(const DeviceCapabilities(arcoreSupported: true)));
    final n = c.read(distanceControllerProvider.notifier);
    await n.initialize();
    expect(c.read(distanceControllerProvider).mode, MeasurementMode.knownObject);
    n.setMode(MeasurementMode.point); // ignored
    expect(c.read(distanceControllerProvider).mode, MeasurementMode.knownObject);
  });

  test('pause releases the engine', () async {
    final e = FakeEngine(const DeviceCapabilities(arcoreSupported: true, arcoreDepthSupported: true));
    final c = make(e);
    final n = c.read(distanceControllerProvider.notifier);
    await n.initialize();
    await n.pauseEngine();
    expect(e.stops, 1);
  });
}
