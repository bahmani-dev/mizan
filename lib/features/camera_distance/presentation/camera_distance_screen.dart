import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utilities/number_parser.dart';
import '../core/measurement_processor.dart';
import '../domain/entities.dart';
import '../domain/measurement_planner.dart';
import 'distance_controller.dart';
import 'widgets/ar_platform_view.dart';
import 'widgets/fallback_camera_view.dart';

class CameraDistanceScreen extends ConsumerStatefulWidget {
  const CameraDistanceScreen({super.key});
  @override
  ConsumerState<CameraDistanceScreen> createState() =>
      _CameraDistanceScreenState();
}

class _CameraDistanceScreenState extends ConsumerState<CameraDistanceScreen>
    with WidgetsBindingObserver {
  final _size = TextEditingController();
  Size _viewSize = Size.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(distanceControllerProvider.notifier).initialize());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final c = ref.read(distanceControllerProvider.notifier);
    if (s == AppLifecycleState.paused || s == AppLifecycleState.inactive) {
      c.pauseEngine(); // release camera / AR session whenever we are not visible
    } else if (s == AppLifecycleState.resumed) {
      final plan = ref.read(distanceControllerProvider).plan;
      if (plan?.viewKind == ViewKind.nativeAr) c.startEngine();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _size.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(distanceControllerProvider);
    final c = ref.read(distanceControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text('distance'.tr())),
      body: switch (s.phase) {
        DistancePhase.initializing =>
          Center(child: Text('dist_initializing'.tr())),
        DistancePhase.permissionDenied => _Message('dist_perm_denied'.tr(),
            action: ('retry'.tr(), c.initialize)),
        DistancePhase.unsupported => _Message('dist_unsupported'.tr()),
        DistancePhase.error =>
          _Message('dist_error'.tr(), action: ('retry'.tr(), c.initialize)),
        DistancePhase.installRequired => _Message('dist_install_required'.tr(),
            action: ('dist_install'.tr(), c.startEngine)),
        DistancePhase.ready => _buildReady(context, s, c),
      },
    );
  }

  Widget _buildReady(
      BuildContext context, DistanceState s, DistanceController c) {
    final plan = s.plan!;
    return LayoutBuilder(builder: (context, box) {
      _viewSize = Size(box.maxWidth, box.maxHeight);
      return Stack(children: [
        Positioned.fill(
          child: plan.viewKind == ViewKind.nativeAr
              ? ArPlatformView(onCreated: c.startEngine)
              : FallbackCameraView(
                  onReady: (p) {
                    c.configureFallbackView(
                        viewW: _viewSize.width,
                        viewH: _viewSize.height,
                        previewW: p.width,
                        previewH: p.height);
                    c.startEngine();
                  },
                  onError: () => c.initialize(),
                ),
        ),
        // Taps are handled in Flutter so both camera paths behave the same.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (d) => c.onTap(
              (d.localPosition.dx / _viewSize.width).clamp(0.0, 1.0),
              (d.localPosition.dy / _viewSize.height).clamp(0.0, 1.0),
            ),
          ),
        ),
        if (s.mode == MeasurementMode.point)
          IgnorePointer(
            child: Align(
              alignment: Alignment(s.target.x * 2 - 1, s.target.y * 2 - 1),
              child: const Icon(Icons.gps_not_fixed,
                  size: 44,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 4)]),
            ),
          ),
        if (s.mode == MeasurementMode.knownObject)
          for (final p in s.taps)
            IgnorePointer(
              child: Align(
                alignment: Alignment(p.x * 2 - 1, p.y * 2 - 1),
                child: const Icon(Icons.add_circle_outline,
                    size: 32,
                    color: Colors.amberAccent,
                    shadows: [Shadow(blurRadius: 4)]),
              ),
            ),
        Positioned(top: 8, left: 8, right: 8, child: _StatusChips(s)),
        Positioned(left: 0, right: 0, bottom: 0, child: _Panel(s, c, _size)),
      ]);
    });
  }
}

class _Message extends StatelessWidget {
  final String text;
  final (String, VoidCallback)? action;
  const _Message(this.text, {this.action});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: action!.$2, child: Text(action!.$1)),
            ],
          ]),
        ),
      );
}

class _StatusChips extends StatelessWidget {
  final DistanceState s;
  const _StatusChips(this.s);
  @override
  Widget build(BuildContext context) {
    final depth = s.plan?.depth ?? false;
    final calib = switch (s.calibration) {
      CalibrationSource.nativeIntrinsics => 'dist_calib_native',
      CalibrationSource.deviceInfo => 'dist_calib_device',
      CalibrationSource.knownObject => 'dist_calib_known',
      CalibrationSource.none => 'dist_calib_none',
    };
    Widget chip(IconData i, String t) => Chip(
          avatar: Icon(i, size: 16),
          label: Text(t, style: Theme.of(context).textTheme.labelSmall),
          visualDensity: VisualDensity.compact,
        );
    return Wrap(spacing: 6, runSpacing: 4, children: [
      chip(depth ? Icons.sensors : Icons.photo_camera,
          (depth ? 'dist_cap_depth' : 'dist_cap_geometry').tr()),
      chip(Icons.tune, calib.tr()),
    ]);
  }
}

class _Panel extends StatelessWidget {
  final DistanceState s;
  final DistanceController c;
  final TextEditingController sizeCtrl;
  const _Panel(this.s, this.c, this.sizeCtrl);

  String _modeLabel(MeasurementMode m) => switch (m) {
        MeasurementMode.point => 'dist_mode_point'.tr(),
        MeasurementMode.knownObject => 'dist_mode_object'.tr(),
        MeasurementMode.multiObject => 'dist_mode_multi'.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final plan = s.plan!;
    final m = s.measurement;
    final unitLabel = MeasurementFormatter.unitLabel(s.unit);
    final known = s.mode == MeasurementMode.knownObject;

    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<MeasurementMode>(
                  showSelectedIcon: false,
                  segments: [
                    for (final mode in MeasurementMode.values)
                      ButtonSegment(
                        value: mode,
                        enabled: plan.modes.contains(mode),
                        label: Text(_modeLabel(mode),
                            style: const TextStyle(fontSize: 12)),
                      ),
                  ],
                  selected: {s.mode},
                  onSelectionChanged: (v) => c.setMode(v.first),
                ),
                const SizedBox(height: 8),
                if (known)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: sizeCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                          labelText: 'dist_object_size'.tr(args: [unitLabel]),
                          isDense: true),
                      onChanged: (v) {
                        final n = parseLocalizedNumber(v);
                        c.setObjectSize(n != null && n > 0
                            ? MeasurementFormatter.toMeters(n, s.unit)
                            : null);
                      },
                    ),
                  ),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        m == null
                            ? '—'
                            : '${MeasurementFormatter.format(m.distanceMeters, s.unit, m.technology)} $unitLabel',
                        style: text.displaySmall,
                      ),
                    ),
                  ),
                  PopupMenuButton<DistanceUnit>(
                    tooltip: 'dist_unit'.tr(),
                    initialValue: s.unit,
                    onSelected: c.setUnit,
                    itemBuilder: (_) => [
                      for (final u in DistanceUnit.values)
                        PopupMenuItem(
                            value: u,
                            child: Text(MeasurementFormatter.unitLabel(u))),
                    ],
                    child: Chip(
                        label: Text(unitLabel),
                        avatar: const Icon(Icons.straighten, size: 16)),
                  ),
                  IconButton(
                      tooltip: 'dist_reset'.tr(),
                      icon: const Icon(Icons.restart_alt),
                      onPressed: c.reset),
                ]),
                if (m != null) ...[
                  Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('${'dist_tech'.tr()}: ${_tech(m.technology)}',
                            style: text.bodySmall),
                        Text('${'dist_quality'.tr()}: ${_quality(m.quality)}',
                            style: text.bodySmall),
                      ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text('${'dist_conf'.tr()}: ${_level(m.level)}',
                        style: text.bodySmall),
                    const SizedBox(width: 8),
                    Expanded(
                        child: LinearProgressIndicator(
                            value: m.confidence.clamp(0.0, 1.0))),
                  ]),
                ],
                if (s.known?.depthMeters != null &&
                    s.known!.discrepancy != null)
                  Text(
                      'dist_depth_check'.tr(args: [
                        '${MeasurementFormatter.format(s.known!.depthMeters!, s.unit, MeasurementTechnology.arcoreDepth)} $unitLabel'
                      ]),
                      style: text.bodySmall),
                for (final w in s.known?.warnings ?? const <String>[])
                  Text(w.tr(),
                      style: text.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 4),
                Text(_instruction(s), style: text.bodySmall),
                if (known)
                  Text('dist_assume_parallel'.tr(), style: text.bodySmall),
                if (m?.technology == MeasurementTechnology.geometry)
                  Text('dist_approx_note'.tr(), style: text.bodySmall),
                Text('dist_not_survey'.tr(),
                    style:
                        text.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                if (!plan.modes.contains(MeasurementMode.multiObject))
                  Text('dist_multi_unavailable'.tr(), style: text.bodySmall),
              ]),
        ),
      ),
    );
  }

  String _instruction(DistanceState s) {
    if (s.messageKey != null) return s.messageKey!.tr();
    if (s.hintKey != null) return s.hintKey!.tr();
    if (s.mode == MeasurementMode.knownObject) {
      return s.taps.isEmpty
          ? 'dist_obj_hint'.tr()
          : (s.taps.length == 1
              ? 'dist_tap_second'.tr()
              : 'dist_tap_first'.tr());
    }
    return 'dist_tap_hint'.tr();
  }

  String _tech(MeasurementTechnology t) => switch (t) {
        MeasurementTechnology.arcoreDepth => 'dist_tech_arcore'.tr(),
        MeasurementTechnology.arkitDepth => 'dist_tech_arkit'.tr(),
        MeasurementTechnology.geometry => 'dist_tech_geometry'.tr(),
      };
  String _quality(QualityStatus q) => switch (q) {
        QualityStatus.good => 'dist_q_good'.tr(),
        QualityStatus.fair => 'dist_q_fair'.tr(),
        QualityStatus.poor => 'dist_q_poor'.tr(),
        QualityStatus.unavailable => 'dist_q_unavailable'.tr(),
      };
  String _level(ConfidenceLevel l) => switch (l) {
        ConfidenceLevel.high => 'dist_conf_high'.tr(),
        ConfidenceLevel.medium => 'dist_conf_medium'.tr(),
        ConfidenceLevel.low => 'dist_conf_low'.tr(),
      };
}
