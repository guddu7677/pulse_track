package com.example.pulse_tracker

import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    private lateinit var hapticChannel: HapticChannel
    private lateinit var fontScaleChannel: FontScaleChannel

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Register HapticChannel (Task 2 — mandatory gate)
        hapticChannel = HapticChannel(this)
        hapticChannel.register(flutterEngine)

        // Register FontScale EventChannel (Task 7)
        fontScaleChannel = FontScaleChannel(this)
        fontScaleChannel.register(flutterEngine)

        // Schedule background sync on app start (Task 4 — mandatory gate)
        SyncWorker.schedule(this)
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        // Notify Flutter side of font scale changes (Task 7)
        if (::fontScaleChannel.isInitialized) {
            fontScaleChannel.onConfigurationChanged(newConfig)
        }
    }
}