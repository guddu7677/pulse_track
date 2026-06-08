package com.example.pulse_tracker

import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    private lateinit var hapticChannel: HapticChannel
    private lateinit var fontScaleChannel: FontScaleChannel

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        hapticChannel = HapticChannel(this)
        hapticChannel.register(flutterEngine)

        fontScaleChannel = FontScaleChannel(this)
        fontScaleChannel.register(flutterEngine)

        SyncWorker.schedule(this)
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        if (::fontScaleChannel.isInitialized) {
            fontScaleChannel.onConfigurationChanged(newConfig)
        }
    }
}