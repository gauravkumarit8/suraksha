package com.surakshaapp.suraksha

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

/**
 * Accelerometer stream for the "shake 3 times" SOS trigger (PRD 5.5 P1).
 *
 * Streams only while Dart is listening, i.e. only while Suraksha is on screen
 * and the person has switched the setting on. Sends acceleration with gravity
 * removed (uses TYPE_LINEAR_ACCELERATION, or filters gravity out of
 * TYPE_ACCELEROMETER on phones that lack it). No background sensing.
 */
object SensorMethodChannel : EventChannel.StreamHandler, SensorEventListener {
    private const val CHANNEL = "com.surakshaapp.suraksha/shake"

    private var events: EventChannel.EventSink? = null
    private var manager: SensorManager? = null
    private var usesLinear = true
    private val gravity = FloatArray(3)
    private val mainHandler = Handler(Looper.getMainLooper())

    fun register(flutterEngine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        manager = appContext.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
        val sm = manager
        if (sm == null) {
            sink?.error("no_sensor_service", "Sensor service unavailable", null)
            return
        }
        val linear = sm.getDefaultSensor(Sensor.TYPE_LINEAR_ACCELERATION)
        val sensor = linear ?: sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        if (sensor == null) {
            sink?.error("no_sensor", "No accelerometer on this device", null)
            return
        }
        usesLinear = linear != null
        gravity[0] = 0f
        gravity[1] = 0f
        gravity[2] = 0f
        events = sink
        sm.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME, mainHandler)
    }

    override fun onCancel(arguments: Any?) {
        try {
            manager?.unregisterListener(this)
        } catch (e: Exception) {
            // Already unregistered; nothing to do.
        }
        events = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        val x: Float
        val y: Float
        val z: Float
        if (usesLinear) {
            x = event.values[0]
            y = event.values[1]
            z = event.values[2]
        } else {
            val alpha = 0.8f
            gravity[0] = alpha * gravity[0] + (1 - alpha) * event.values[0]
            gravity[1] = alpha * gravity[1] + (1 - alpha) * event.values[1]
            gravity[2] = alpha * gravity[2] + (1 - alpha) * event.values[2]
            x = event.values[0] - gravity[0]
            y = event.values[1] - gravity[1]
            z = event.values[2] - gravity[2]
        }
        events?.success(
            mapOf("x" to x.toDouble(), "y" to y.toDouble(), "z" to z.toDouble())
        )
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // Not used.
    }
}
