import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

enum FontScale { normal, large, extraLarge }

class ThemeController extends GetxController with WidgetsBindingObserver {
  static const _fontScaleChannel = EventChannel('com.pulsetrack/font_scale');

  final themeMode = ThemeMode.system.obs;
  final fontScale = FontScale.normal.obs;
  final platformBrightnessTrigger = false.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  
    ever(themeMode, (_) => _updateTheme());
    
    _updateTheme();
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

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    platformBrightnessTrigger.value = !platformBrightnessTrigger.value;
    _updateTheme();
  }

  void _updateTheme() {
    if (themeMode.value == ThemeMode.system) {
      final isPlatformDark = Get.isPlatformDarkMode;
      Get.changeThemeMode(isPlatformDark ? ThemeMode.dark : ThemeMode.light);
    } else {
      Get.changeThemeMode(themeMode.value);
    }
  }

  void toggleTheme() {
    final isDark = themeMode.value == ThemeMode.system
        ? Get.isPlatformDarkMode
        : themeMode.value == ThemeMode.dark;
    themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;
  }

  bool get isDarkTheme {
    if (themeMode.value == ThemeMode.system) {
      final _ = platformBrightnessTrigger.value;
      return Get.isPlatformDarkMode;
    }
    return themeMode.value == ThemeMode.dark;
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