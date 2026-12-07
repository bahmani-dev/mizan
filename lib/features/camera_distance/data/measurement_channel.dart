import 'package:flutter/services.dart';
import '../domain/entities.dart';

/// Thin wrapper over the platform channel shared by the AR and fallback engines.
class MeasurementChannel {
  static const method = MethodChannel('mizan/measure');
  static const events = EventChannel('mizan/measure/events');

  static Future<DeviceCapabilities> getCapabilities() async {
    try {
      final m = await method.invokeMapMethod<dynamic, dynamic>('getCapabilities');
      return m == null ? const DeviceCapabilities() : DeviceCapabilities.fromMap(m);
    } on MissingPluginException {
      return const DeviceCapabilities(); // desktop / tests: nothing supported
    } on PlatformException {
      return const DeviceCapabilities();
    }
  }

  static Future<bool> requestCameraPermission() async {
    try {
      return await method.invokeMethod<bool>('requestCameraPermission') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
