package com.example.piliplus

import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.view.Display
import android.view.Surface
import android.view.SurfaceHolder
import android.view.SurfaceView
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private data class DisplayRequest(val modeId: Int, val refreshRate: Float)

    companion object {
        private const val CHANNEL = "atlas/display_mode"
        private const val PREFS = "atlas_display_mode"
        private const val KEY_CONFIGURED = "configured"
        private const val KEY_FOLLOW_SYSTEM = "followSystem"
        private const val KEY_MODE_ID = "modeId"
        private const val KEY_REFRESH_RATE = "refreshRate"
    }

    private var flutterSurfaceView: SurfaceView? = null
    private var surfaceCallbackAdded = false
    private var surfaceFrameRate: Float? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "applyDisplayMode") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                val followSystem = call.argument<Boolean>("followSystem") ?: false
                val modeId = call.argument<Int>("modeId") ?: 0
                val refreshRate = (call.argument<Number>("refreshRate") ?: 0).toFloat()
                getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    .edit()
                    .putBoolean(KEY_CONFIGURED, true)
                    .putBoolean(KEY_FOLLOW_SYSTEM, followSystem)
                    .putInt(KEY_MODE_ID, modeId)
                    .putFloat(KEY_REFRESH_RATE, refreshRate)
                    .apply()
                applyPreferredMode(
                    followSystem = followSystem,
                    request = if (followSystem) null else DisplayRequest(modeId, refreshRate),
                )
                result.success(
                    mapOf(
                        "refreshRate" to currentRefreshRate(),
                        "followSystem" to followSystem,
                    ),
                )
            } catch (error: Exception) {
                result.error("display_mode_failed", error.message, null)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes.layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
        if (savedInstanceState == null) {
            applyStoredDisplayMode()
        }
    }

    override fun onResume() {
        super.onResume()
        applyStoredDisplayMode()
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        if (AndroidHelper.isFoldable) {
            AndroidHelper.ToDart.onConfigurationChanged?.run()
        }
        applyStoredDisplayMode()
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        AndroidHelper.ToDart.onUserLeaveHint?.run()
    }

    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration?,
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        AndroidHelper.isPipMode = isInPictureInPictureMode
    }

    private fun applyStoredDisplayMode() {
        if (window == null) return
        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(KEY_CONFIGURED, false)) {
            // First launch before Dart has applied its preference: request high refresh.
            applyPreferredMode(false, null)
        } else if (prefs.getBoolean(KEY_FOLLOW_SYSTEM, false)) {
            applyPreferredMode(true, null)
        } else {
            applyPreferredMode(
                false,
                DisplayRequest(
                    prefs.getInt(KEY_MODE_ID, 0),
                    prefs.getFloat(KEY_REFRESH_RATE, 0f),
                ),
            )
        }
    }

    private fun applyPreferredMode(
        followSystem: Boolean,
        request: DisplayRequest?,
    ) {
        val attrs = window.attributes
        if (followSystem) {
            attrs.preferredDisplayModeId = 0
            attrs.preferredRefreshRate = 0f
            window.attributes = attrs
            surfaceFrameRate = 0f
        } else {
            val mode = resolveMode(request) ?: return
            attrs.preferredDisplayModeId = mode.modeId
            attrs.preferredRefreshRate = mode.refreshRate
            window.attributes = attrs
            surfaceFrameRate = mode.refreshRate
        }
        scheduleSurfaceFrameRate()
    }

    private fun resolveMode(request: DisplayRequest?): Display.Mode? {
        val display = getDisplaySafe() ?: return null
        val modes = display.supportedModes.toList()
        if (modes.isEmpty()) return null
        if (request != null && request.modeId != 0) {
            modes.firstOrNull { it.modeId == request.modeId }?.let { return it }
        }
        val active = display.mode
        val sameResolution = modes.filter {
            it.physicalWidth == active.physicalWidth &&
                it.physicalHeight == active.physicalHeight
        }
        val pool = sameResolution.ifEmpty { modes }
        val requestedRate = request?.refreshRate ?: 0f
        if (requestedRate > 0f) {
            val notAbove = pool.filter { it.refreshRate <= requestedRate + 0.5f }
            return (notAbove.ifEmpty { pool }).maxByOrNull { it.refreshRate }
        }
        return pool.maxWithOrNull(
            compareBy<Display.Mode> { it.refreshRate }
                .thenBy { it.physicalWidth.toLong() * it.physicalHeight },
        )
    }

    private fun currentRefreshRate(): Float {
        val display = getDisplaySafe() ?: return 0f
        return display.mode.refreshRate
    }

    @Suppress("DEPRECATION")
    private fun getDisplaySafe(): Display? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            windowManager.defaultDisplay
        }
    }

    private fun scheduleSurfaceFrameRate() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        window.decorView.post { applySurfaceFrameRate() }
        window.decorView.postDelayed({ applySurfaceFrameRate() }, 300)
    }

    private fun applySurfaceFrameRate() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        val surfaceView = flutterSurfaceView ?: findSurfaceView(window.decorView)
        if (surfaceView == null) return
        if (flutterSurfaceView !== surfaceView) {
            flutterSurfaceView = surfaceView
            surfaceCallbackAdded = false
        }
        if (!surfaceCallbackAdded) {
            surfaceCallbackAdded = true
            surfaceView.holder.addCallback(object : SurfaceHolder.Callback {
                override fun surfaceCreated(holder: SurfaceHolder) {
                    applyRateToSurface(holder.surface)
                }

                override fun surfaceChanged(
                    holder: SurfaceHolder,
                    format: Int,
                    width: Int,
                    height: Int,
                ) {
                    applyRateToSurface(holder.surface)
                }

                override fun surfaceDestroyed(holder: SurfaceHolder) = Unit
            })
        }
        applyRateToSurface(surfaceView.holder.surface)
    }

    private fun applyRateToSurface(surface: Surface?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R || surface == null) return
        if (!surface.isValid) return
        try {
            surface.setFrameRate(
                surfaceFrameRate ?: 0f,
                Surface.FRAME_RATE_COMPATIBILITY_DEFAULT,
            )
        } catch (_: Exception) {
            // Some OEM surfaces reject frame-rate hints; the window mode remains set.
        }
    }

    private fun findSurfaceView(view: View): SurfaceView? {
        if (view is SurfaceView) return view
        if (view is ViewGroup) {
            for (index in 0 until view.childCount) {
                val found = findSurfaceView(view.getChildAt(index))
                if (found != null) return found
            }
        }
        return null
    }
}
