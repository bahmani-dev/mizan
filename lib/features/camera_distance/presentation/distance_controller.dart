import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/known_object_measurement.dart';
import '../core/measurement_processor.dart';
import '../data/fallback_camera_engine.dart';
import '../data/native_measurement_engine.dart';
import '../domain/entities.dart';
import '../domain/measurement_engine.dart';
import '../domain/measurement_planner.dart';

enum DistancePhase { initializing, permissionDenied, unsupported, installRequired, ready, error }

typedef TapPoint = ({double x, double y});

const _keep = Object();

class DistanceState {
  final DistancePhase phase;
  final MeasurementPlan? plan;
  final DeviceCapabilities? capabilities;
  final MeasurementMode mode;
  final DistanceUnit unit;
  final Measurement? measurement;
  final QualityStatus quality;
  final String? hintKey;
  final double? objectSizeMeters;
  final List<TapPoint> taps;
  final KnownObjectResult? known;
  final CalibrationSource calibration;
  final TapPoint target;
  final String? messageKey;

  const DistanceState({
    this.phase = DistancePhase.initializing,
    this.plan,
    this.capabilities,
    this.mode = MeasurementMode.point,
    this.unit = DistanceUnit.meters,
    this.measurement,
    this.quality = QualityStatus.unavailable,
    this.hintKey,
    this.objectSizeMeters,
    this.taps = const [],
    this.known,
    this.calibration = CalibrationSource.none,
    this.target = (x: 0.5, y: 0.5),
    this.messageKey,
  });

  DistanceState copyWith({
    DistancePhase? phase,
    MeasurementPlan? plan,
    DeviceCapabilities? capabilities,
    MeasurementMode? mode,
    DistanceUnit? unit,
    Object? measurement = _keep,
    QualityStatus? quality,
    Object? hintKey = _keep,
    Object? objectSizeMeters = _keep,
    List<TapPoint>? taps,
    Object? known = _keep,
    CalibrationSource? calibration,
    TapPoint? target,
    Object? messageKey = _keep,
  }) =>
      DistanceState(
        phase: phase ?? this.phase,
        plan: plan ?? this.plan,
        capabilities: capabilities ?? this.capabilities,
        mode: mode ?? this.mode,
        unit: unit ?? this.unit,
        measurement: identical(measurement, _keep) ? this.measurement : measurement as Measurement?,
        quality: quality ?? this.quality,
        hintKey: identical(hintKey, _keep) ? this.hintKey : hintKey as String?,
        objectSizeMeters: identical(objectSizeMeters, _keep) ? this.objectSizeMeters : objectSizeMeters as double?,
        taps: taps ?? this.taps,
        known: identical(known, _keep) ? this.known : known as KnownObjectResult?,
        calibration: calibration ?? this.calibration,
        target: target ?? this.target,
        messageKey: identical(messageKey, _keep) ? this.messageKey : messageKey as String?,
      );
}

final nativeEngineProvider = Provider<MeasurementEngine>((ref) => NativeMeasurementEngine());
final fallbackEngineFactoryProvider =
    Provider<MeasurementEngine Function()>((ref) => () => FallbackCameraEngine());

final distanceControllerProvider =
    NotifierProvider.autoDispose<DistanceController, DistanceState>(DistanceController.new);

class DistanceController extends AutoDisposeNotifier<DistanceState> {
  MeasurementEngine? _engine;
  StreamSubscription<RawMeasurement>? _sub;
  MeasurementProcessor _processor = MeasurementProcessor();
  double? _lastDepth;
  double _lastDepthConf = 0;
  bool _disposed = false;

  @override
  DistanceState build() {
    ref.onDispose(() {
      _disposed = true;
      _sub?.cancel();
      _engine?.stop();
    });
    return const DistanceState();
  }

  /// Permission -> capability profile -> best method (SRS 6.3.8).
  Future<void> initialize() async {
    state = const DistanceState();
    final native = ref.read(nativeEngineProvider);
    if (!await native.requestCameraPermission()) {
      _set(state.copyWith(phase: DistancePhase.permissionDenied));
      return;
    }
    final caps = await native.getCapabilities();
    final plan = MeasurementPlanner.plan(caps);
    if (plan.viewKind == ViewKind.none) {
      _set(state.copyWith(phase: DistancePhase.unsupported, capabilities: caps, plan: plan));
      return;
    }
    _engine = plan.viewKind == ViewKind.nativeAr ? native : ref.read(fallbackEngineFactoryProvider)();
    _processor = MeasurementProcessor(capabilities: caps);
    _set(state.copyWith(
      phase: DistancePhase.ready,
      capabilities: caps,
      plan: plan,
      mode: plan.modes.first,
    ));
  }

  /// Call when the camera view exists (or the app resumes).
  Future<void> startEngine() async {
    final e = _engine;
    if (e == null || _disposed) return;
    try {
      final r = await e.start();
      if (r == StartResult.installRequired) {
        _set(state.copyWith(phase: DistancePhase.installRequired));
        return;
      }
      _processor.calibration = e.calibrationSource;
      _set(state.copyWith(phase: DistancePhase.ready, calibration: e.calibrationSource, messageKey: null));
      _sub ??= e.measurements.listen(_onRaw, onError: (_) => _set(state.copyWith(messageKey: 'dist_error')));
    } catch (_) {
      _set(state.copyWith(phase: DistancePhase.error, messageKey: 'dist_error'));
    }
  }

  Future<void> pauseEngine() async {
    await _engine?.stop();
  }

  /// Fallback camera only: tell the engine about the view/preview geometry.
  void configureFallbackView({required double viewW, required double viewH, required double previewW, required double previewH}) {
    final e = _engine;
    if (e is FallbackCameraEngine) {
      e.configure(viewW: viewW, viewH: viewH, previewW: previewW, previewH: previewH);
      _set(state.copyWith(calibration: e.calibrationSource));
    }
  }

  void _onRaw(RawMeasurement raw) {
    if (_disposed) return;
    if (raw.distanceMeters != null && raw.confidence >= 0.5) {
      _lastDepth = raw.distanceMeters;
      _lastDepthConf = raw.confidence;
    }
    if (state.mode != MeasurementMode.point) return;
    final p = _processor.add(raw);
    _set(state.copyWith(measurement: p.measurement, quality: p.quality, hintKey: p.hintKey));
  }

  void setMode(MeasurementMode m) {
    final plan = state.plan;
    if (plan == null || !plan.modes.contains(m)) return;
    _processor.reset();
    _set(state.copyWith(mode: m, measurement: null, known: null, taps: const [], hintKey: null, quality: QualityStatus.unavailable));
    if (m == MeasurementMode.point) {
      _engine?.setTarget(0.5, 0.5);
      _set(state.copyWith(target: (x: 0.5, y: 0.5)));
    }
  }

  void setUnit(DistanceUnit u) => _set(state.copyWith(unit: u));

  void setObjectSize(double? meters) =>
      _set(state.copyWith(objectSizeMeters: meters, known: null, measurement: null, taps: const []));

  void reset() {
    _processor.reset();
    _lastDepth = null;
    _set(state.copyWith(measurement: null, known: null, taps: const [], hintKey: null, quality: QualityStatus.unavailable, messageKey: null));
    if (state.mode == MeasurementMode.point) {
      _engine?.setTarget(0.5, 0.5);
      _set(state.copyWith(target: (x: 0.5, y: 0.5)));
    }
  }

  /// Normalised view coordinates (0..1).
  Future<void> onTap(double nx, double ny) async {
    final e = _engine;
    if (e == null || state.phase != DistancePhase.ready) return;
    if (state.mode == MeasurementMode.point) {
      _processor.reset();
      _set(state.copyWith(target: (x: nx, y: ny), measurement: null, hintKey: null));
      await e.setTarget(nx, ny);
      return;
    }
    if (state.mode == MeasurementMode.knownObject) {
      if (state.objectSizeMeters == null) {
        _set(state.copyWith(messageKey: 'dist_enter_size'));
        return;
      }
      final taps = state.taps.length >= 2 ? <TapPoint>[] : [...state.taps];
      taps.add((x: nx, y: ny));
      _set(state.copyWith(taps: taps, messageKey: null, known: taps.length < 2 ? null : state.known));
      if (taps.length == 2) await _computeKnown(taps[0], taps[1]);
    }
  }

  Future<void> _computeKnown(TapPoint a, TapPoint b) async {
    final e = _engine!;
    final size = state.objectSizeMeters!;
    try {
      final span = await e.pixelSpan(a.x, a.y, b.x, b.y);
      if (span == null) {
        _set(state.copyWith(messageKey: 'dist_no_calibration', measurement: null, known: null));
        return;
      }
      final r = KnownObjectMeasurement.compute(
        focalLengthPx: span.focalPx,
        actualDimensionMeters: size,
        pixelDimension: span.pixelLength,
        source: e.calibrationSource,
        depthMeters: span.depthMeters,
        depthConfidence: span.depthConfidence,
      );
      final quality = r.warnings.isNotEmpty
          ? QualityStatus.poor
          : (r.depthAgrees ? QualityStatus.good : QualityStatus.fair);
      _set(state.copyWith(
        known: r,
        quality: quality,
        measurement: Measurement(
          distanceMeters: r.distanceMeters,
          technology: MeasurementTechnology.geometry,
          confidence: r.confidence,
          level: levelOf(r.confidence),
          timestamp: DateTime.now(),
          quality: quality,
          capabilities: state.capabilities,
          calibration: e.calibrationSource,
        ),
      ));
    } catch (_) {
      _set(state.copyWith(messageKey: 'dist_error'));
    }
  }

  void _set(DistanceState s) {
    if (!_disposed) state = s;
  }
}
