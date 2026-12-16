package com.surakshaapp.suraksha

import android.content.Context
import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Local audible alert for an active SOS (PRD 5.5 step 6).
 *
 * Best effort: loops the phone's default alarm sound on the alarm stream and
 * vibrates until the app asks it to stop or the process ends. No foreground
 * service is used in this version, so Android may stop it if the app is killed.
 * Works without any extra permission except android.permission.VIBRATE.
 */
object SirenChannel {
    private const val CHANNEL = "com.surakshaapp.suraksha/siren"
    private const val TAG = "SurakshaSiren"

    private var ringtone: Ringtone? = null
    private var vibrator: Vibrator? = null

    fun register(flutterEngine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> result.success(start(appContext))
                    "stop" -> {
                        stop()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun start(context: Context): Boolean {
        if (ringtone != null) return true
        return try {
            val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            val tone = RingtoneManager.getRingtone(context, uri)
            if (tone != null) {
                tone.audioAttributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
                tone.isLooping = true
                tone.play()
                ringtone = tone
            }
            val vibrated = vibrate(context)
            tone != null || vibrated
        } catch (e: Exception) {
            Log.w(TAG, "siren could not start", e)
            false
        }
    }

    private fun stop() {
        try {
            ringtone?.stop()
        } catch (e: Exception) {
            Log.w(TAG, "siren could not stop", e)
        }
        ringtone = null
        try {
            vibrator?.cancel()
        } catch (e: Exception) {
            Log.w(TAG, "vibrator could not stop", e)
        }
        vibrator = null
    }

    @Suppress("DEPRECATION")
    private fun legacyVibrator(context: Context): Vibrator? =
        context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator

    private fun vibrate(context: Context): Boolean {
        try {
            val v: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val manager =
                    context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
                manager?.defaultVibrator
            } else {
                legacyVibrator(context)
            }
            if (v != null && v.hasVibrator()) {
                // Wait 0 ms, vibrate 700 ms, pause 300 ms, then repeat from index 0.
                v.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 700, 300), 0))
                vibrator = v
                return true
            }
        } catch (e: Exception) {
            Log.w(TAG, "vibration failed", e)
        }
        return false
    }
}
