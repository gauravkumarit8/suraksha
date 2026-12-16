package com.surakshaapp.suraksha

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Narrow, explicit channels (PRD 7.4): local siren + shake sensor.
        SirenChannel.register(flutterEngine, applicationContext)
        SensorMethodChannel.register(flutterEngine, applicationContext)
    }
}
