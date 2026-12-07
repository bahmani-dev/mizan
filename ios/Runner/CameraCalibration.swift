import ARKit

struct Intrinsics {
    let fx: Double, fy: Double, cx: Double, cy: Double
    let width: Double, height: Double

    init(frame: ARFrame) {
        let k = frame.camera.intrinsics
        fx = Double(k[0][0]); fy = Double(k[1][1])
        cx = Double(k[2][0]); cy = Double(k[2][1])
        width = Double(frame.camera.imageResolution.width)
        height = Double(frame.camera.imageResolution.height)
    }

    /// Same camera at another resolution (the depth map is smaller than the colour image).
    func scaled(toWidth w: Double, height h: Double) -> (fx: Double, fy: Double, cx: Double, cy: Double) {
        (fx * w / width, fy * h / height, cx * w / width, cy * h / height)
    }

    var meanFocal: Double { (fx + fy) / 2 }
}
