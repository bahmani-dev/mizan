import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/camera_distance/core/calibration_manager.dart';
import 'package:mizan/features/camera_distance/core/distance_calculator.dart';
import 'package:mizan/features/camera_distance/core/known_object_measurement.dart';
import 'package:mizan/features/camera_distance/core/measurement_processor.dart';
import 'package:mizan/features/camera_distance/domain/entities.dart';
import 'package:mizan/features/camera_distance/domain/measurement_planner.dart';

RawMeasurement raw(double? d, {double c = 0.9, String? reason, MeasurementTechnology t = MeasurementTechnology.arcoreDepth}) =>
    RawMeasurement(distanceMeters: d, confidence: c, technology: t, timestamp: DateTime.utc(2026, 12, 6), reason: reason);

void main() {
  group('calibration', () {
    test('intrinsics scale to another resolution', () {
      const k = CameraIntrinsics(fx: 1000, fy: 1000, cx: 640, cy: 480, width: 1280, height: 960);
      final d = k.scaledTo(160, 120);
      expect(d.fx, 125);
      expect(d.cx, 80);
      expect(d.cy, 60);
    });

    test('hierarchy: native > device info > known object > none', () {
      final m = CalibrationManager();
      expect(m.resolve().source, CalibrationSource.none);
      m.knownObject = const CameraIntrinsics(fx: 1, fy: 1, cx: 0, cy: 0, width: 1, height: 1);
      expect(m.resolve().source, CalibrationSource.knownObject);
      m.deviceInfo = const CameraIntrinsics(fx: 2, fy: 2, cx: 0, cy: 0, width: 1, height: 1);
      expect(m.resolve().source, CalibrationSource.deviceInfo);
      expect(m.resolve().approximate, true);
      m.nativeIntrinsics = const CameraIntrinsics(fx: 3, fy: 3, cx: 0, cy: 0, width: 1, height: 1);
      expect(m.resolve().source, CalibrationSource.nativeIntrinsics);
      expect(m.resolve().approximate, false);
    });

    test('device info -> pixel focal length', () {
      final k = CalibrationManager.fromDeviceInfo(
          focalLengthMm: 4.0, sensorWidthMm: 6.4, sensorHeightMm: 4.8, imageWidth: 1280, imageHeight: 960);
      expect(k.fx, closeTo(800, 1e-9));
      expect(k.fy, closeTo(800, 1e-9));
      expect(() => CalibrationManager.fromDeviceInfo(focalLengthMm: 0, sensorWidthMm: 1, sensorHeightMm: 1, imageWidth: 1, imageHeight: 1),
          throwsA(isA<InvalidInputFailure>()));
    });

    test('known-object calibration inverts the pinhole equation', () {
      final f = CalibrationManager.focalFromKnownObject(pixelDimension: 200, actualDimension: 0.2, knownDistance: 1);
      expect(f, 1000);
      expect(DistanceCalculator.pinhole(focalLengthPixels: f, actualDimension: 0.2, pixelDimension: 200), closeTo(1, 1e-9));
    });

    test('cover-fit scale', () {
      // 1080x1920 image shown in a 540x1000 view: width ratio 0.5, height ratio 0.52 -> 1/0.5208
      expect(CalibrationManager.viewToImageScale(540, 1000, 1080, 1920), closeTo(1.92, 1e-9));
      expect(CalibrationManager.viewToImageScale(540, 960, 1080, 1920), closeTo(2.0, 1e-9));
    });
  });

  group('processor', () {
    test('rejects invalid depth and low confidence', () {
      final p = MeasurementProcessor();
      expect(p.add(raw(null)).quality, QualityStatus.unavailable);
      expect(p.add(raw(0)).measurement, isNull);
      expect(p.add(raw(2, c: 0.2)).measurement, isNull);
      expect(p.add(raw(2, reason: 'not_tracking')).hintKey, 'dist_hint_tracking');
    });

    test('stable high-confidence samples become good', () {
      final p = MeasurementProcessor();
      ProcessedMeasurement? r;
      for (final d in [2.00, 2.01, 1.99, 2.00, 2.01, 2.00]) {
        r = p.add(raw(d));
      }
      expect(r!.quality, QualityStatus.good);
      expect(r.measurement!.distanceMeters, closeTo(2.0, 0.03));
      expect(r.measurement!.level, ConfidenceLevel.high);
    });

    test('a single outlier does not move the result', () {
      final p = MeasurementProcessor();
      for (final d in [2.0, 2.0, 2.0, 2.0]) {
        p.add(raw(d));
      }
      final r = p.add(raw(2.6)); // +30% would reset; use +15% outlier instead below
      expect(r.measurement, isNotNull);
      final p2 = MeasurementProcessor();
      for (final d in [2.0, 2.0, 2.0, 2.0, 2.0]) {
        p2.add(raw(d));
      }
      final r2 = p2.add(raw(2.4));
      expect(r2.measurement!.distanceMeters, lessThan(2.2));
    });

    test('large jump restarts the window', () {
      final p = MeasurementProcessor();
      for (final d in [1.0, 1.0, 1.0, 1.0, 1.0]) {
        p.add(raw(d));
      }
      final r = p.add(raw(3.0));
      expect(r.measurement!.distanceMeters, closeTo(3.0, 1e-9));
    });

    test('out of range is poor with a hint', () {
      final p = MeasurementProcessor();
      expect(p.add(raw(8.0)).hintKey, 'dist_hint_too_far');
      final q = MeasurementProcessor();
      expect(q.add(raw(0.1)).hintKey, 'dist_hint_too_close');
      // geometry allows longer range
      final g = MeasurementProcessor();
      expect(g.add(raw(8.0, t: MeasurementTechnology.geometry)).hintKey, isNull);
    });
  });

  group('formatter', () {
    test('depth precision is centimetres, geometry is coarse', () {
      expect(MeasurementFormatter.format(1.2349, DistanceUnit.meters, MeasurementTechnology.arcoreDepth), '1.23');
      expect(MeasurementFormatter.format(1.26, DistanceUnit.meters, MeasurementTechnology.geometry), '1.3');
      expect(MeasurementFormatter.format(1.234, DistanceUnit.centimeters, MeasurementTechnology.geometry), '120');
      expect(MeasurementFormatter.format(1.0, DistanceUnit.feet, MeasurementTechnology.arcoreDepth), '3.3');
      expect(MeasurementFormatter.format(1.0, DistanceUnit.inches, MeasurementTechnology.arkitDepth), '39');
    });
    test('unit round trip', () {
      for (final u in DistanceUnit.values) {
        expect(MeasurementFormatter.toMeters(MeasurementFormatter.convert(3.7, u), u), closeTo(3.7, 1e-9));
      }
    });
  });

  group('known object', () {
    test('pinhole distance and confidence by calibration source', () {
      final r = KnownObjectMeasurement.compute(
          focalLengthPx: 1000, actualDimensionMeters: 0.2, pixelDimension: 100, source: CalibrationSource.nativeIntrinsics);
      expect(r.distanceMeters, closeTo(2.0, 1e-9));
      expect(r.confidence, closeTo(0.6, 1e-9));
      final approx = KnownObjectMeasurement.compute(
          focalLengthPx: 1000, actualDimensionMeters: 0.2, pixelDimension: 100, source: CalibrationSource.deviceInfo);
      expect(approx.confidence, lessThan(r.confidence));
    });

    test('depth cross-check agrees or warns', () {
      final ok = KnownObjectMeasurement.compute(
          focalLengthPx: 1000, actualDimensionMeters: 0.2, pixelDimension: 100,
          source: CalibrationSource.nativeIntrinsics, depthMeters: 2.1, depthConfidence: 0.9);
      expect(ok.depthAgrees, true);
      expect(ok.warnings, isEmpty);
      final bad = KnownObjectMeasurement.compute(
          focalLengthPx: 1000, actualDimensionMeters: 0.2, pixelDimension: 100,
          source: CalibrationSource.nativeIntrinsics, depthMeters: 3.0, depthConfidence: 0.9);
      expect(bad.warnings, contains('dist_warn_mismatch'));
      final lowConf = KnownObjectMeasurement.compute(
          focalLengthPx: 1000, actualDimensionMeters: 0.2, pixelDimension: 100,
          source: CalibrationSource.nativeIntrinsics, depthMeters: 3.0, depthConfidence: 0.2);
      expect(lowConf.depthMeters, 3.0);
      expect(lowConf.warnings, isEmpty); // low-confidence depth is ignored
    });

    test('tiny pixel size warns', () {
      final r = KnownObjectMeasurement.compute(
          focalLengthPx: 1000, actualDimensionMeters: 0.2, pixelDimension: 10, source: CalibrationSource.nativeIntrinsics);
      expect(r.warnings, contains('dist_warn_small_pixels'));
    });
  });

  group('planner', () {
    test('ARCore with depth -> point + known object', () {
      final p = MeasurementPlanner.plan(const DeviceCapabilities(arcoreSupported: true, arcoreDepthSupported: true));
      expect(p.viewKind, ViewKind.nativeAr);
      expect(p.technology, MeasurementTechnology.arcoreDepth);
      expect(p.modes, [MeasurementMode.point, MeasurementMode.knownObject]);
    });
    test('ARKit with LiDAR depth', () {
      final p = MeasurementPlanner.plan(const DeviceCapabilities(arkitSupported: true, iosSceneDepthSupported: true, lidarAvailable: true));
      expect(p.technology, MeasurementTechnology.arkitDepth);
    });
    test('AR without depth -> geometry only, no point mode', () {
      final p = MeasurementPlanner.plan(const DeviceCapabilities(arcoreSupported: true));
      expect(p.depth, false);
      expect(p.technology, MeasurementTechnology.geometry);
      expect(p.modes, [MeasurementMode.knownObject]);
    });
    test('no AR -> camera fallback, or none', () {
      expect(MeasurementPlanner.plan(const DeviceCapabilities(fallbackAvailable: true)).viewKind, ViewKind.fallbackCamera);
      expect(MeasurementPlanner.plan(const DeviceCapabilities()).viewKind, ViewKind.none);
    });
    test('multi-object needs depth AND a detector', () {
      expect(MeasurementPlanner.plan(const DeviceCapabilities(arcoreSupported: true, arcoreDepthSupported: true)).modes,
          isNot(contains(MeasurementMode.multiObject)));
      expect(
          MeasurementPlanner.plan(const DeviceCapabilities(arcoreSupported: true, arcoreDepthSupported: true, objectDetectionAvailable: true)).modes,
          contains(MeasurementMode.multiObject));
    });
    test('install required is flagged', () {
      expect(MeasurementPlanner.plan(const DeviceCapabilities(arcoreSupported: true, arInstallRequired: true)).needsInstall, true);
    });
  });
}
