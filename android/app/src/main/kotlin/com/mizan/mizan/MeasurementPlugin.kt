package com.mizan.mizan

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.ar.core.ArCoreApk
import com.google.ar.core.Config
import com.google.ar.core.Session
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/** Bridges Flutter <-> ARCore. Only compact measurement maps cross the channel. */
class MeasurementPlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler, PluginRegistry.RequestPermissionsResultListener {

    private var context: Context? = null
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var pendingPermission: MethodChannel.Result? = null

    @Volatile var eventSink: EventChannel.EventSink? = null
    var view: ArMeasureView? = null

    override fun onAttachedToEngine(b: FlutterPlugin.FlutterPluginBinding) {
        context = b.applicationContext
        methodChannel = MethodChannel(b.binaryMessenger, "mizan/measure").also { it.setMethodCallHandler(this) }
        eventChannel = EventChannel(b.binaryMessenger, "mizan/measure/events").also { it.setStreamHandler(this) }
        b.platformViewRegistry.registerViewFactory("mizan/ar_view", ArMeasureViewFactory(this))
    }

    override fun onDetachedFromEngine(b: FlutterPlugin.FlutterPluginBinding) {
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        view?.stop()
        context = null
    }

    override fun onAttachedToActivity(b: ActivityPluginBinding) {
        activity = b.activity
        activityBinding = b
        b.addRequestPermissionsResultListener(this)
    }
    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()
    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) = onAttachedToActivity(b)
    override fun onDetachedFromActivity() {
        activityBinding?.removeRequestPermissionsResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { eventSink = events }
    override fun onCancel(arguments: Any?) { eventSink = null }

    private fun hasCameraPermission(): Boolean =
        context?.let { ContextCompat.checkSelfPermission(it, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED } ?: false

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getCapabilities" -> getCapabilities(result)
            "requestCameraPermission" -> requestCameraPermission(result)
            "start" -> view?.start(activity, result) ?: result.error("no_view", "AR view not created yet", null)
            "stop" -> { view?.stop(); result.success(null) }
            "setTarget" -> {
                view?.setTarget((call.argument<Double>("x") ?: 0.5).toFloat(), (call.argument<Double>("y") ?: 0.5).toFloat())
                result.success(null)
            }
            "pixelSpan" -> {
                val v = view
                if (v == null) result.error("no_view", "AR view not created yet", null)
                else v.pixelSpan(
                    (call.argument<Double>("x1") ?: 0.0).toFloat(), (call.argument<Double>("y1") ?: 0.0).toFloat(),
                    (call.argument<Double>("x2") ?: 0.0).toFloat(), (call.argument<Double>("y2") ?: 0.0).toFloat(), result
                )
            }
            "getFallbackCameraInfo" -> result.success(fallbackCameraInfo())
            else -> result.notImplemented()
        }
    }

    // ARCore availability can be transient while it queries Google Play services.
    private fun checkAvailability(attempt: Int = 0, cb: (ArCoreApk.Availability) -> Unit) {
        val a = ArCoreApk.getInstance().checkAvailability(context!!)
        if (a.isTransient && attempt < 5) {
            Handler(Looper.getMainLooper()).postDelayed({ checkAvailability(attempt + 1, cb) }, 200)
        } else cb(a)
    }

    private fun getCapabilities(result: MethodChannel.Result) {
        checkAvailability { a ->
            var depth = false
            if (a == ArCoreApk.Availability.SUPPORTED_INSTALLED && hasCameraPermission()) {
                try {
                    val s = Session(context!!)
                    depth = s.isDepthModeSupported(Config.DepthMode.AUTOMATIC)
                    s.close()
                } catch (_: Exception) { /* leave depth = false */ }
            }
            val installRequired = a == ArCoreApk.Availability.SUPPORTED_NOT_INSTALLED ||
                a == ArCoreApk.Availability.SUPPORTED_APK_TOO_OLD
            result.success(mapOf(
                "arcoreSupported" to a.isSupported,
                "arcoreDepthSupported" to depth,
                "arInstallRequired" to installRequired,
                "intrinsicsAvailable" to a.isSupported,
                "fallbackAvailable" to (fallbackCameraInfo() != null),
                "objectDetectionAvailable" to false,
                "arkitSupported" to false,
                "iosSceneDepthSupported" to false,
                "lidarAvailable" to false,
            ))
        }
    }

    private fun requestCameraPermission(result: MethodChannel.Result) {
        if (hasCameraPermission()) { result.success(true); return }
        val act = activity
        if (act == null) { result.success(false); return }
        pendingPermission = result
        ActivityCompat.requestPermissions(act, arrayOf(Manifest.permission.CAMERA), 9001)
    }

    override fun onRequestPermissionsResult(code: Int, perms: Array<out String>, results: IntArray): Boolean {
        if (code != 9001) return false
        pendingPermission?.success(results.isNotEmpty() && results[0] == PackageManager.PERMISSION_GRANTED)
        pendingPermission = null
        return true
    }

    /** Camera2 characteristics for devices without ARCore (approximate calibration). */
    private fun fallbackCameraInfo(): Map<String, Any>? {
        return try {
            val mgr = context!!.getSystemService(Context.CAMERA_SERVICE) as CameraManager
            for (id in mgr.cameraIdList) {
                val c = mgr.getCameraCharacteristics(id)
                if (c.get(CameraCharacteristics.LENS_FACING) != CameraCharacteristics.LENS_FACING_BACK) continue
                val f = c.get(CameraCharacteristics.LENS_INFO_AVAILABLE_FOCAL_LENGTHS)?.firstOrNull() ?: continue
                val size = c.get(CameraCharacteristics.SENSOR_INFO_PHYSICAL_SIZE) ?: continue
                val px = c.get(CameraCharacteristics.SENSOR_INFO_PIXEL_ARRAY_SIZE) ?: continue
                return mapOf(
                    "focalLengthMm" to f.toDouble(),
                    "sensorWidthMm" to size.width.toDouble(),
                    "sensorHeightMm" to size.height.toDouble(),
                    "pixelArrayWidth" to px.width,
                    "pixelArrayHeight" to px.height,
                )
            }
            null
        } catch (_: Exception) { null }
    }
}
