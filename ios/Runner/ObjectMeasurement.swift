import ARKit

/// Pixel span between two tapped points (known-object mode); Dart applies the pinhole formula.
enum ObjectMeasurement {
    static func pixelSpan(frame: ARFrame, a: CGPoint, b: CGPoint, mid: DepthSample?) -> [String: Any] {
        let res = frame.camera.imageResolution
        let dx = Double(b.x - a.x) * Double(res.width)
        let dy = Double(b.y - a.y) * Double(res.height)
        return [
            "pixelLength": (dx * dx + dy * dy).squareRoot(),
            "focalPx": Intrinsics(frame: frame).meanFocal,
            "depthMeters": mid.map { $0.distance as Any } ?? NSNull(),
            "depthConfidence": mid?.confidence ?? 0.0,
        ]
    }
}
