import Flutter
import ARKit
import AVFoundation

/// Bridges Flutter <-> ARKit. Only compact measurement dictionaries cross the channel.
public class MeasurementPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    var eventSink: FlutterEventSink?
    weak var arView: ARKitManager?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = MeasurementPlugin()
        let channel = FlutterMethodChannel(name: "mizan/measure", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(instance, channel: channel)
        FlutterEventChannel(name: "mizan/measure/events", binaryMessenger: registrar.messenger())
            .setStreamHandler(instance)
        registrar.register(ARKitViewFactory(plugin: instance), withId: "mizan/ar_view")
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any]
        func d(_ k: String) -> CGFloat { CGFloat((args?[k] as? Double) ?? 0) }
        switch call.method {
        case "getCapabilities":
            let supported = ARWorldTrackingConfiguration.isSupported
            let depth = supported && (ARWorldTrackingConfiguration.supportsFrameSemantics(.smoothedSceneDepth)
                                      || ARWorldTrackingConfiguration.supportsFrameSemantics(.sceneDepth))
            result([
                "arkitSupported": supported,
                "iosSceneDepthSupported": depth,
                // LiDAR is not directly queryable; scene reconstruction is its practical marker.
                "lidarAvailable": supported && ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh),
                "intrinsicsAvailable": supported,
                "fallbackAvailable": false,
                "objectDetectionAvailable": false,
                "arcoreSupported": false,
                "arcoreDepthSupported": false,
                "arInstallRequired": false,
            ])
        case "requestCameraPermission":
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async { result(granted) }
            }
        case "start":
            if let v = arView { v.start(result: result) } else {
                result(FlutterError(code: "no_view", message: "AR view not created yet", details: nil))
            }
        case "stop":
            arView?.stop()
            result(nil)
        case "setTarget":
            arView?.target = CGPoint(x: d("x"), y: d("y"))
            result(nil)
        case "pixelSpan":
            if let v = arView {
                v.pixelSpan(CGPoint(x: d("x1"), y: d("y1")), CGPoint(x: d("x2"), y: d("y2")), result: result)
            } else {
                result(FlutterError(code: "no_view", message: "AR view not created yet", details: nil))
            }
        case "getFallbackCameraInfo":
            result(nil) // ARKit is available on every supported iPhone; no geometry-only path needed
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        eventSink = events
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}
