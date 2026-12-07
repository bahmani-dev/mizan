import Flutter
import ARKit
import SceneKit

class ARKitViewFactory: NSObject, FlutterPlatformViewFactory {
    private let plugin: MeasurementPlugin
    init(plugin: MeasurementPlugin) { self.plugin = plugin }

    func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
        let v = ARKitManager(frame: frame, plugin: plugin)
        plugin.arView = v
        return v
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
}

/// ARKit session in an ARSCNView (renders the camera feed itself).
class ARKitManager: NSObject, FlutterPlatformView, ARSessionDelegate {
    private let sceneView: ARSCNView
    private weak var plugin: MeasurementPlugin?
    private var depthEnabled = false
    private var lastEmit: TimeInterval = 0
    var target = CGPoint(x: 0.5, y: 0.5)

    init(frame: CGRect, plugin: MeasurementPlugin) {
        sceneView = ARSCNView(frame: frame)
        self.plugin = plugin
        super.init()
    }

    deinit { stop() }

    func view() -> UIView { sceneView }

    func start(result: FlutterResult) {
        guard ARWorldTrackingConfiguration.isSupported else {
            result(FlutterError(code: "unsupported", message: "ARKit not supported", details: nil))
            return
        }
        let config = ARWorldTrackingConfiguration()
        var semantics: ARConfiguration.FrameSemantics = []
        // Prefer smoothed depth for stable continuous readings; keep per-frame depth for confidence.
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.smoothedSceneDepth) { semantics.insert(.smoothedSceneDepth) }
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.sceneDepth) { semantics.insert(.sceneDepth) }
        config.frameSemantics = semantics
        depthEnabled = !semantics.isEmpty
        sceneView.session.delegate = self
        sceneView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
        result("started")
    }

    func stop() {
        sceneView.session.pause()
        sceneView.session.delegate = nil
    }

    /// View-normalised -> image-normalised (handles rotation and aspect-fill crop).
    private func imageNormalized(_ p: CGPoint, frame: ARFrame) -> CGPoint {
        let orientation = sceneView.window?.windowScene?.interfaceOrientation ?? .portrait
        let t = frame.displayTransform(for: orientation, viewportSize: sceneView.bounds.size).inverted()
        return p.applying(t)
    }

    func pixelSpan(_ a: CGPoint, _ b: CGPoint, result: FlutterResult) {
        guard let frame = sceneView.session.currentFrame else {
            result(FlutterError(code: "not_started", message: "Session not running", details: nil))
            return
        }
        let ia = imageNormalized(a, frame: frame), ib = imageNormalized(b, frame: frame)
        let midView = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        let mid = depthEnabled ? DepthProcessor.sample(frame: frame, imageNormalized: imageNormalized(midView, frame: frame)) : nil
        result(ObjectMeasurement.pixelSpan(frame: frame, a: ia, b: ib, mid: mid))
    }

    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        let now = frame.timestamp
        if now - lastEmit < 0.1 { return } // ~10 Hz, never every frame
        lastEmit = now
        let tech = depthEnabled ? "arkitDepth" : "geometry"
        var m: [String: Any] = [
            "technology": tech,
            "timestampMs": Int(Date().timeIntervalSince1970 * 1000),
        ]
        if case .normal = frame.camera.trackingState {
            if depthEnabled,
               let s = DepthProcessor.sample(frame: frame, imageNormalized: imageNormalized(target, frame: frame)) {
                m["distanceMeters"] = s.distance
                m["confidence"] = s.confidence
                m["validSamples"] = s.valid
            } else {
                m["distanceMeters"] = NSNull()
                m["confidence"] = 0.0
                m["validSamples"] = 0
                m["reason"] = depthEnabled ? "no_valid_depth" : "no_depth"
            }
        } else {
            m["distanceMeters"] = NSNull()
            m["confidence"] = 0.0
            m["validSamples"] = 0
            m["reason"] = "not_tracking"
        }
        DispatchQueue.main.async { [weak self] in self?.plugin?.eventSink?(m) }
    }
}
