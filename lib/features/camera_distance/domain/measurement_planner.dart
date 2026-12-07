import 'entities.dart';

enum ViewKind { nativeAr, fallbackCamera, none }

class MeasurementPlan {
  final ViewKind viewKind;
  final bool depth;
  final bool needsInstall;
  final MeasurementTechnology technology;
  final List<MeasurementMode> modes;
  const MeasurementPlan({
    required this.viewKind,
    required this.depth,
    required this.technology,
    required this.modes,
    this.needsInstall = false,
  });
}

/// Chooses the best available method automatically (SRS 6.3.8).
/// Relative AI depth is never substituted for metric measurement.
class MeasurementPlanner {
  static MeasurementPlan plan(DeviceCapabilities c) {
    if (c.arSupported) {
      final depth = c.depthSupported;
      return MeasurementPlan(
        viewKind: ViewKind.nativeAr,
        depth: depth,
        needsInstall: c.arInstallRequired,
        technology: depth
            ? (c.arcoreSupported ? MeasurementTechnology.arcoreDepth : MeasurementTechnology.arkitDepth)
            : MeasurementTechnology.geometry,
        modes: [
          if (depth) MeasurementMode.point,
          MeasurementMode.knownObject,
          if (depth && c.objectDetectionAvailable) MeasurementMode.multiObject,
        ],
      );
    }
    if (c.fallbackAvailable) {
      return const MeasurementPlan(
        viewKind: ViewKind.fallbackCamera,
        depth: false,
        technology: MeasurementTechnology.geometry,
        modes: [MeasurementMode.knownObject],
      );
    }
    return const MeasurementPlan(
      viewKind: ViewKind.none,
      depth: false,
      technology: MeasurementTechnology.geometry,
      modes: [],
    );
  }
}
