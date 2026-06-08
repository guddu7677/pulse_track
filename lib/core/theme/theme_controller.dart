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
    ever(themeMode, (_) => Get.changeThemeMode(themeMode.value));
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
    cardColor: const Color(0xFF1A1A2E),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF6C63FF),
      secondary: Color(0xFF4ECDC4),
      surface: Color(0xFF1A1A2E),
      onSurface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
    ),
  );

  static ThemeData get lightTheme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF5F5FF),
    cardColor: Colors.white,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF6C63FF),
      secondary: Color(0xFF4ECDC4),
      surface: Colors.white,
      onSurface: Color(0xFF1A1A2E),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF1A1A2E)),
      titleTextStyle: TextStyle(color: Color(0xFF1A1A2E), fontSize: 20, fontWeight: FontWeight.bold),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF1A1A2E)),
      bodyMedium: TextStyle(color: Color(0xFF2E2E4A)),
    ),
  );
}