package com.example.pulse_tracker

import android.content.Context
import android.content.res.Configuration
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class FontScaleChannel(private val context: Context) : EventChannel.StreamHandler {

    companion object {
        const val CHANNEL = "com.pulsetrack/font_scale"
        private const val TAG = "FontScaleChannel"
    }

    private var eventSink: EventChannel.EventSink? = null

    fun register(flutterEngine: FlutterEngine) {
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
        eventSink = sink
        val scale = context.resources.configuration.fontScale
        Log.d(TAG, "FontScale initial emit: $scale")
        sink?.success(scale.toDouble())
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    fun onConfigurationChanged(newConfig: Configuration) {
        val scale = newConfig.fontScale
        Log.d(TAG, "FontScale changed: $scale")
        eventSink?.success(scale.toDouble())
    }
}