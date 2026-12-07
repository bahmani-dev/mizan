package com.mizan.mizan

import com.google.ar.core.Coordinates2d
import com.google.ar.core.Frame

/** Camera intrinsics and view/image coordinate transforms (ARCore does the rotation maths). */
object CameraCalibration {
    data class Intrinsics(val fx: Float, val fy: Float, val cx: Float, val cy: Float, val width: Int, val height: Int) {
        /** Same camera at another resolution (the depth map is smaller than the colour image). */
        fun scaled(w: Int, h: Int) = Intrinsics(fx * w / width, fy * h / height, cx * w / width, cy * h / height, w, h)
        val meanFocal: Float get() = (fx + fy) / 2f
    }

    fun fromFrame(frame: Frame): Intrinsics {
        val i = frame.camera.imageIntrinsics
        val f = i.focalLength
        val p = i.principalPoint
        val d = i.imageDimensions
        return Intrinsics(f[0], f[1], p[0], p[1], d[0], d[1])
    }

    /** View pixels -> normalised CPU-image coordinates (handles rotation / crop). */
    fun viewToImageNormalized(frame: Frame, vx: Float, vy: Float): Pair<Float, Float> {
        val out = FloatArray(2)
        frame.transformCoordinates2d(Coordinates2d.VIEW, floatArrayOf(vx, vy), Coordinates2d.IMAGE_NORMALIZED, out)
        return out[0] to out[1]
    }

    fun viewToImagePixels(frame: Frame, vx: Float, vy: Float): Pair<Float, Float> {
        val out = FloatArray(2)
        frame.transformCoordinates2d(Coordinates2d.VIEW, floatArrayOf(vx, vy), Coordinates2d.IMAGE_PIXELS, out)
        return out[0] to out[1]
    }
}
