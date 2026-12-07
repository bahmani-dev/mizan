package com.mizan.mizan

import android.media.Image
import com.google.ar.core.Frame
import com.google.ar.core.exceptions.NotYetAvailableException
import java.nio.ByteOrder
import kotlin.math.min
import kotlin.math.sqrt

/**
 * Raw depth + raw confidence sampling around a point. Depth is processed here; Flutter only
 * receives the resulting number. Z is the distance along the optical axis; the returned
 * distance is the straight-line (Euclidean) camera-to-point distance.
 */
object DepthProcessor {
    data class Sample(val distance: Double, val z: Double, val confidence: Double, val valid: Int)

    fun sample(frame: Frame, vx: Float, vy: Float, radius: Int = 3, minConfidence: Float = 0.5f): Sample? {
        val (nx, ny) = CameraCalibration.viewToImageNormalized(frame, vx, vy)
        if (nx.isNaN() || ny.isNaN()) return null
        var depthImage: Image? = null
        var confImage: Image? = null
        try {
            depthImage = frame.acquireRawDepthImage16Bits()
            confImage = frame.acquireRawDepthConfidenceImage()
            val dw = depthImage.width
            val dh = depthImage.height
            val dPlane = depthImage.planes[0]
            val cPlane = confImage.planes[0]
            val dBuf = dPlane.buffer.order(ByteOrder.nativeOrder())
            val cBuf = cPlane.buffer
            val u = (nx * dw).toDouble().coerceIn(0.0, dw - 1.0)
            val v = (ny * dh).toDouble().coerceIn(0.0, dh - 1.0)
            val cx0 = u.toInt()
            val cy0 = v.toInt()

            val zs = ArrayList<Double>()
            var confSum = 0.0
            var total = 0
            for (dy in -radius..radius) for (dx in -radius..radius) {
                val x = cx0 + dx
                val y = cy0 + dy
                if (x < 0 || y < 0 || x >= dw || y >= dh) continue
                total++
                val mm = dBuf.getShort(y * dPlane.rowStride + x * 2).toInt() and 0xFFFF
                if (mm == 0) continue // missing depth
                val conf = (cBuf.get(y * cPlane.rowStride + x).toInt() and 0xFF) / 255f
                if (conf < minConfidence) continue
                zs.add(mm / 1000.0)
                confSum += conf
            }
            if (zs.size < 5 || zs.size < total * 0.2) return null

            zs.sort()
            val z = if (zs.size % 2 == 1) zs[zs.size / 2] else (zs[zs.size / 2 - 1] + zs[zs.size / 2]) / 2

            // Depth map and colour image have different resolutions: scale the intrinsics.
            val k = CameraCalibration.fromFrame(frame).scaled(dw, dh)
            val x3 = (u - k.cx) * z / k.fx
            val y3 = (v - k.cy) * z / k.fy
            val dist = sqrt(x3 * x3 + y3 * y3 + z * z)
            val coverage = min(1.0, zs.size / (total * 0.6))
            return Sample(dist, z, confSum / zs.size * coverage, zs.size)
        } catch (_: NotYetAvailableException) {
            return null
        } catch (_: Exception) {
            return null
        } finally {
            depthImage?.close()
            confImage?.close()
        }
    }
}
