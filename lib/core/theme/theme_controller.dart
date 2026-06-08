import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

enum FontScale { normal, large, extraLarge }

class ThemeController extends GetxController {
  static const _fontScaleChannel = EventChannel('com.pulsetrack/font_scale');

  final themeMode = ThemeMode.dark.obs;
  final fontScale = FontScale.normal.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to system theme changes
    ever(themeMode, (_) => Get.changeThemeMode(themeMode.value));

    // Listen to native font scale EventChannel (Task 7)
    _fontScaleChannel.receiveBroadcastStream().listen(
      (dynamic scale) {
        final s = (scale as num).toDouble();
        if (s >= 1.3) {
          fontScale.value = FontScale.extraLarge;
        } else if (s >= 1.1) {
          fontScale.value = FontScale.large;
        } else {
          fontScale.value = FontScale.normal;
        }
      },
      onError: (e) => Get.log('FontScale error: $e'),
    );
  }

  void toggleTheme() {
    themeMode.value = themeMode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  bool get isLargeText => fontScale.value != FontScale.normal;

  static ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0D0D1A),
    colorScheme: const ColorScheme.dark(primary: Color(0xFF6C63FF)),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
  );

  static ThemeData get lightTheme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF5F5FF),
    colorScheme: const ColorScheme.light(primary: Color(0xFF6C63FF)),
    appBarTheme: const AppBarTheme(elevation: 0),
  );
}