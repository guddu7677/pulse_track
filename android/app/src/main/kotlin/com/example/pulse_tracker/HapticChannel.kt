package com.example.pulse_tracker

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class HapticChannel(private val context: Context) {

    companion object {
        const val CHANNEL = "com.pulsetrack/haptic"

        // Light pattern: single short tap
        private val LIGHT_TIMINGS = longArrayOf(0, 30)
        private val LIGHT_AMPLITUDES = intArrayOf(0, 80)

        // Success pattern: two ascending taps
        private val SUCCESS_TIMINGS = longArrayOf(0, 40, 60, 60)
        private val SUCCESS_AMPLITUDES = intArrayOf(0, 100, 0, 180)

        // Error pattern: three sharp pulses
        private val ERROR_TIMINGS = longArrayOf(0, 50, 40, 50, 40, 50)
        private val ERROR_AMPLITUDES = intArrayOf(0, 255, 0, 255, 0, 255)
    }

    private val vibrator: Vibrator by lazy {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            manager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }
    }

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "lightImpact" -> {
                    vibratePattern(LIGHT_TIMINGS, LIGHT_AMPLITUDES)
                    result.success(null)
                }
                "successImpact" -> {
                    vibratePattern(SUCCESS_TIMINGS, SUCCESS_AMPLITUDES)
                    result.success(null)
                }
                "errorImpact" -> {
                    vibratePattern(ERROR_TIMINGS, ERROR_AMPLITUDES)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun vibratePattern(timings: LongArray, amplitudes: IntArray) {
        if (!vibrator.hasVibrator()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val effect = VibrationEffect.createWaveform(timings, amplitudes, -1)
            vibrator.vibrate(effect)
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(timings, -1)
        }
    }
}