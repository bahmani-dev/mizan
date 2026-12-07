import ARKit

struct DepthSample {
    let distance: Double, z: Double, confidence: Double
    let valid: Int
}

/// Smoothed scene depth (stable) + the per-frame confidence map. Depth is in metres along the
/// optical axis; the returned distance is the straight-line (Euclidean) distance.
enum DepthProcessor {
    static func sample(frame: ARFrame, imageNormalized p: CGPoint, radius: Int = 2,
                       minConfidence: Double = 0.5) -> DepthSample? {
        guard let depth = frame.smoothedSceneDepth ?? frame.sceneDepth else { return nil }
        let map = depth.depthMap
        // Smoothed depth may not carry confidence; use the raw frame's map (same grid) when present.
        let confMap = depth.confidenceMap ?? frame.sceneDepth?.confidenceMap

        CVPixelBufferLockBaseAddress(map, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(map, .readOnly) }
        if let c = confMap { CVPixelBufferLockBaseAddress(c, .readOnly) }
        defer { if let c = confMap { CVPixelBufferUnlockBaseAddress(c, .readOnly) } }

        let w = CVPixelBufferGetWidth(map), h = CVPixelBufferGetHeight(map)
        guard w > 0, h > 0, let base = CVPixelBufferGetBaseAddress(map) else { return nil }
        let rowBytes = CVPixelBufferGetBytesPerRow(map)
        let confBase = confMap.flatMap { CVPixelBufferGetBaseAddress($0) }
        let confRow = confMap.map { CVPixelBufferGetBytesPerRow($0) } ?? 0
        let confW = confMap.map { CVPixelBufferGetWidth($0) } ?? w

        let u = min(max(Double(p.x) * Double(w), 0), Double(w - 1))
        let v = min(max(Double(p.y) * Double(h), 0), Double(h - 1))
        let cx0 = Int(u), cy0 = Int(v)

        var zs: [Double] = []
        var confSum = 0.0
        var total = 0
        for dy in -radius...radius {
            for dx in -radius...radius {
                let x = cx0 + dx, y = cy0 + dy
                if x < 0 || y < 0 || x >= w || y >= h { continue }
                total += 1
                let z = base.advanced(by: y * rowBytes).assumingMemoryBound(to: Float32.self)[x]
                if !z.isFinite || z <= 0 { continue }
                var conf = 0.8 // assumed when no confidence map exists
                if let cb = confBase, x < confW {
                    // ARConfidenceLevel: 0 low, 1 medium, 2 high
                    conf = Double(cb.advanced(by: y * confRow).assumingMemoryBound(to: UInt8.self)[x]) / 2.0
                }
                if conf < minConfidence { continue }
                zs.append(Double(z))
                confSum += conf
            }
        }
        if zs.count < 4 || Double(zs.count) < Double(total) * 0.2 { return nil }
        zs.sort()
        let z = zs.count % 2 == 1 ? zs[zs.count / 2] : (zs[zs.count / 2 - 1] + zs[zs.count / 2]) / 2

        let k = Intrinsics(frame: frame).scaled(toWidth: Double(w), height: Double(h))
        let x3 = (u - k.cx) * z / k.fx
        let y3 = (v - k.cy) * z / k.fy
        let dist = (x3 * x3 + y3 * y3 + z * z).squareRoot()
        let coverage = min(1.0, Double(zs.count) / (Double(total) * 0.6))
        return DepthSample(distance: dist, z: z, confidence: confSum / Double(zs.count) * coverage, valid: zs.count)
    }
}
