package com.mizan.mizan

import android.app.Activity
import android.content.Context
import android.opengl.GLES20
import android.opengl.GLSurfaceView
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.View
import android.view.WindowManager
import com.google.ar.core.ArCoreApk
import com.google.ar.core.Config
import com.google.ar.core.Frame
import com.google.ar.core.Session
import com.google.ar.core.TrackingState
import com.google.ar.core.exceptions.CameraNotAvailableException
import com.google.ar.core.exceptions.UnavailableUserDeclinedInstallationException
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.util.concurrent.ConcurrentLinkedQueue
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.opengles.GL10

class ArMeasureViewFactory(private val plugin: MeasurementPlugin) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        ArMeasureView(context, plugin).also { plugin.view = it }
}

/** ARCore session + camera background in a GLSurfaceView. The session is closed on stop(). */
class ArMeasureView(private val context: Context, private val plugin: MeasurementPlugin) :
    PlatformView, GLSurfaceView.Renderer {

    private val glView = GLSurfaceView(context)
    private val background = BackgroundRenderer()
    private val main = Handler(Looper.getMainLooper())
    private val requests = ConcurrentLinkedQueue<(Frame) -> Unit>()

    private var session: Session? = null
    private var installRequested = false
    @Volatile private var depthEnabled = false
    @Volatile private var targetX = 0.5f
    @Volatile private var targetY = 0.5f
    @Volatile private var viewW = 1
    @Volatile private var viewH = 1
    @Volatile private var geometryDirty = true
    private var lastEmit = 0L

    init {
        glView.preserveEGLContextOnPause = true
        glView.setEGLContextClientVersion(2)
        glView.setEGLConfigChooser(8, 8, 8, 8, 16, 0)
        glView.setRenderer(this)
        glView.renderMode = GLSurfaceView.RENDERMODE_CONTINUOUSLY
        glView.setWillNotDraw(false)
    }

    override fun getView(): View = glView
    override fun dispose() = stop()

    fun setTarget(x: Float, y: Float) { targetX = x.coerceIn(0f, 1f); targetY = y.coerceIn(0f, 1f) }

    fun start(activity: Activity?, result: MethodChannel.Result) {
        if (activity == null) { result.error("no_activity", "No activity", null); return }
        try {
            if (session == null) {
                when (ArCoreApk.getInstance().requestInstall(activity, !installRequested)) {
                    ArCoreApk.InstallStatus.INSTALL_REQUESTED -> {
                        installRequested = true
                        result.success("install_requested")
                        return
                    }
                    ArCoreApk.InstallStatus.INSTALLED -> {}
                }
                val s = Session(activity)
                depthEnabled = s.isDepthModeSupported(Config.DepthMode.AUTOMATIC)
                val config = Config(s)
                config.depthMode = if (depthEnabled) Config.DepthMode.AUTOMATIC else Config.DepthMode.DISABLED
                config.updateMode = Config.UpdateMode.LATEST_CAMERA_IMAGE
                config.focusMode = Config.FocusMode.AUTO
                s.configure(config)
                session = s
            }
            session!!.resume()
            glView.onResume()
            geometryDirty = true
            result.success("started")
        } catch (e: UnavailableUserDeclinedInstallationException) {
            result.error("install_declined", e.message, null)
        } catch (e: CameraNotAvailableException) {
            session?.close(); session = null
            result.error("camera_unavailable", e.message, null)
        } catch (e: Exception) {
            session?.close(); session = null
            result.error("start_failed", e.message, null)
        }
    }

    /** Releases the camera and AR session (also called when the app leaves the foreground). */
    fun stop() {
        glView.onPause() // blocks until the GL thread has paused, so closing the session is safe
        requests.clear()
        session?.let { it.pause(); it.close() }
        session = null
    }

    fun pixelSpan(x1: Float, y1: Float, x2: Float, y2: Float, result: MethodChannel.Result) {
        if (session == null) { result.error("not_started", "Session not running", null); return }
        requests.add { frame ->
            val reply: Map<String, Any?>? = try {
                ObjectMeasurement.pixelSpan(frame, x1 * viewW, y1 * viewH, x2 * viewW, y2 * viewH)
            } catch (_: Exception) { null }
            main.post { if (reply == null) result.error("measure_failed", null, null) else result.success(reply) }
        }
    }

    // --- GLSurfaceView.Renderer (GL thread) ---
    override fun onSurfaceCreated(gl: GL10?, config: EGLConfig?) {
        GLES20.glClearColor(0f, 0f, 0f, 1f)
        background.createOnGlThread()
    }

    override fun onSurfaceChanged(gl: GL10?, width: Int, height: Int) {
        GLES20.glViewport(0, 0, width, height)
        viewW = width
        viewH = height
        geometryDirty = true
    }

    override fun onDrawFrame(gl: GL10?) {
        GLES20.glClear(GLES20.GL_COLOR_BUFFER_BIT or GLES20.GL_DEPTH_BUFFER_BIT)
        val s = session ?: return
        if (geometryDirty) {
            @Suppress("DEPRECATION")
            val rotation = (context.getSystemService(Context.WINDOW_SERVICE) as WindowManager).defaultDisplay.rotation
            s.setDisplayGeometry(rotation, viewW, viewH)
            geometryDirty = false
        }
        s.setCameraTextureName(background.textureId)
        val frame = try { s.update() } catch (_: Exception) { return }
        background.draw(frame)

        while (true) { (requests.poll() ?: break).invoke(frame) }

        val now = SystemClock.elapsedRealtime()
        if (now - lastEmit >= 100) { // throttle to ~10 Hz, never every frame
            lastEmit = now
            emit(frame)
        }
    }

    private fun emit(frame: Frame) {
        val tech = if (depthEnabled) "arcoreDepth" else "geometry"
        val m: Map<String, Any?> = when {
            frame.camera.trackingState != TrackingState.TRACKING ->
                mapOf("distanceMeters" to null, "confidence" to 0.0, "technology" to tech, "validSamples" to 0, "reason" to "not_tracking")
            !depthEnabled ->
                mapOf("distanceMeters" to null, "confidence" to 0.0, "technology" to tech, "validSamples" to 0, "reason" to "no_depth")
            else -> {
                val smp = DepthProcessor.sample(frame, targetX * viewW, targetY * viewH)
                mapOf(
                    "distanceMeters" to smp?.distance,
                    "confidence" to (smp?.confidence ?: 0.0),
                    "technology" to tech,
                    "validSamples" to (smp?.valid ?: 0),
                    "reason" to if (smp == null) "no_valid_depth" else null,
                )
            }
        } + mapOf("timestampMs" to System.currentTimeMillis())
        main.post { plugin.eventSink?.success(m) }
    }
}
