package com.mizan.mizan

import com.google.ar.core.Frame
import kotlin.math.hypot

/** Pixel span between two tapped points (known-object mode); Dart applies the pinhole formula. */
object ObjectMeasurement {
    fun pixelSpan(frame: Frame, x1: Float, y1: Float, x2: Float, y2: Float): Map<String, Any?> {
        val (ax, ay) = CameraCalibration.viewToImagePixels(frame, x1, y1)
        val (bx, by) = CameraCalibration.viewToImagePixels(frame, x2, y2)
        val k = CameraCalibration.fromFrame(frame)
        val mid = DepthProcessor.sample(frame, (x1 + x2) / 2f, (y1 + y2) / 2f)
        return mapOf(
            "pixelLength" to hypot((bx - ax).toDouble(), (by - ay).toDouble()),
            "focalPx" to k.meanFocal.toDouble(),
            "depthMeters" to mid?.distance,
            "depthConfidence" to (mid?.confidence ?: 0.0),
        )
    }
}
