enum MeasurementMode { point, knownObject, multiObject }

enum MeasurementTechnology { arcoreDepth, arkitDepth, geometry }

enum QualityStatus { good, fair, poor, unavailable }

enum ConfidenceLevel { high, medium, low }

enum DistanceUnit { meters, centimeters, feet, inches }

enum CalibrationSource { nativeIntrinsics, deviceInfo, knownObject, none }

MeasurementTechnology technologyFromString(String? s) => switch (s) {
      'arcoreDepth' => MeasurementTechnology.arcoreDepth,
      'arkitDepth' => MeasurementTechnology.arkitDepth,
      _ => MeasurementTechnology.geometry,
    };

ConfidenceLevel levelOf(double confidence) =>
    confidence >= 0.75 ? ConfidenceLevel.high : (confidence >= 0.5 ? ConfidenceLevel.medium : ConfidenceLevel.low);

/// What this device can do, detected before any measurement feature starts.
class DeviceCapabilities {
  final bool arcoreSupported,
      arcoreDepthSupported,
      arkitSupported,
      iosSceneDepthSupported,
      lidarAvailable,
      intrinsicsAvailable,
      fallbackAvailable,
      objectDetectionAvailable,
      arInstallRequired;

  const DeviceCapabilities({
    this.arcoreSupported = false,
    this.arcoreDepthSupported = false,
    this.arkitSupported = false,
    this.iosSceneDepthSupported = false,
    this.lidarAvailable = false,
    this.intrinsicsAvailable = false,
    this.fallbackAvailable = false,
    this.objectDetectionAvailable = false,
    this.arInstallRequired = false,
  });

  factory DeviceCapabilities.fromMap(Map<dynamic, dynamic> m) {
    bool b(String k) => m[k] == true;
    return DeviceCapabilities(
      arcoreSupported: b('arcoreSupported'),
      arcoreDepthSupported: b('arcoreDepthSupported'),
      arkitSupported: b('arkitSupported'),
      iosSceneDepthSupported: b('iosSceneDepthSupported'),
      lidarAvailable: b('lidarAvailable'),
      intrinsicsAvailable: b('intrinsicsAvailable'),
      fallbackAvailable: b('fallbackAvailable'),
      objectDetectionAvailable: b('objectDetectionAvailable'),
      arInstallRequired: b('arInstallRequired'),
    );
  }

  bool get arSupported => arcoreSupported || arkitSupported;
  bool get depthSupported =>
      (arcoreSupported && arcoreDepthSupported) || (arkitSupported && iosSceneDepthSupported);
}

/// One compact sample from the native layer (never a depth map).
class RawMeasurement {
  final double? distanceMeters;
  final double confidence; // 0..1
  final MeasurementTechnology technology;
  final DateTime timestamp;
  final int validSamples;
  final String? reason; // e.g. not_tracking, no_depth
  const RawMeasurement({
    required this.distanceMeters,
    required this.confidence,
    required this.technology,
    required this.timestamp,
    this.validSamples = 0,
    this.reason,
  });

  factory RawMeasurement.fromMap(Map<dynamic, dynamic> m) => RawMeasurement(
        distanceMeters: (m['distanceMeters'] as num?)?.toDouble(),
        confidence: (m['confidence'] as num?)?.toDouble() ?? 0,
        technology: technologyFromString(m['technology'] as String?),
        timestamp: DateTime.fromMillisecondsSinceEpoch(
            (m['timestampMs'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch),
        validSamples: (m['validSamples'] as num?)?.toInt() ?? 0,
        reason: m['reason'] as String?,
      );
}

/// Distance between two screen points in camera-image pixels, plus depth at their midpoint.
class PixelSpan {
  final double pixelLength, focalPx;
  final double? depthMeters;
  final double depthConfidence;
  const PixelSpan({required this.pixelLength, required this.focalPx, this.depthMeters, this.depthConfidence = 0});

  factory PixelSpan.fromMap(Map<dynamic, dynamic> m) => PixelSpan(
        pixelLength: (m['pixelLength'] as num).toDouble(),
        focalPx: (m['focalPx'] as num).toDouble(),
        depthMeters: (m['depthMeters'] as num?)?.toDouble(),
        depthConfidence: (m['depthConfidence'] as num?)?.toDouble() ?? 0,
      );
}

/// Everything the UI needs to show for one measurement (SRS 6.3.6).
class Measurement {
  final double distanceMeters;
  final MeasurementTechnology technology;
  final double confidence;
  final ConfidenceLevel level;
  final DateTime timestamp;
  final QualityStatus quality;
  final DeviceCapabilities? capabilities;
  final CalibrationSource calibration;
  const Measurement({
    required this.distanceMeters,
    required this.technology,
    required this.confidence,
    required this.level,
    required this.timestamp,
    required this.quality,
    this.capabilities,
    this.calibration = CalibrationSource.none,
  });
}
