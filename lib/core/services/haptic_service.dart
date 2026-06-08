import 'package:flutter/services.dart';
import 'package:get/get.dart';

class HapticService extends GetxService {
  static const _channel = MethodChannel('com.pulsetrack/haptic');

  Future<void> lightImpact() async {
    try {
      await _channel.invokeMethod('lightImpact');
    } on PlatformException catch (e) {
      Get.log('HapticService lightImpact error: ${e.message}');
    }
  }
  Future<void> successImpact() async {
    try {
      await _channel.invokeMethod('successImpact');
    } on PlatformException catch (e) {
      Get.log('HapticService successImpact error: ${e.message}');
    }
  }
  Future<void> errorImpact() async {
    try {
      await _channel.invokeMethod('errorImpact');
    } on PlatformException catch (e) {
      Get.log('HapticService errorImpact error: ${e.message}');
    }
  }
}