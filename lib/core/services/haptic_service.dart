import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// HapticService wraps a native MethodChannel to custom Kotlin/Swift haptic code.
/// Flutter's built-in HapticFeedback class is NOT used anywhere in this project.
class HapticService extends GetxService {
  static const _channel = MethodChannel('com.pulsetrack/haptic');

  /// Light tap — e.g. UI button press
  Future<void> lightImpact() async {
    try {
      await _channel.invokeMethod('lightImpact');
    } on PlatformException catch (e) {
      // Graceful degradation — haptic failure must never crash the app
      Get.log('HapticService lightImpact error: ${e.message}');
    }
  }

  /// Success pattern — e.g. task completed, habit checked
  Future<void> successImpact() async {
    try {
      await _channel.invokeMethod('successImpact');
    } on PlatformException catch (e) {
      Get.log('HapticService successImpact error: ${e.message}');
    }
  }

  /// Error pattern — e.g. wrong PIN, biometric failed
  Future<void> errorImpact() async {
    try {
      await _channel.invokeMethod('errorImpact');
    } on PlatformException catch (e) {
      Get.log('HapticService errorImpact error: ${e.message}');
    }
  }
}