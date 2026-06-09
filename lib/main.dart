import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/services/haptic_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/sync_service.dart';
import 'core/theme/theme_controller.dart';
import 'presentation/auth/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storageService = await Get.putAsync<StorageService>(
    () async => await StorageService().init(),
  );
  Get.put<HapticService>(HapticService(), permanent: true);
  Get.put<SyncService>(SyncService(), permanent: true);
  Get.put<ThemeController>(ThemeController(), permanent: true);

  Get.put<AuthController>(AuthController(), permanent: true);

  runApp(const PulseTrackApp());
}

class PulseTrackApp extends StatelessWidget {
  const PulseTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return Obx(() => GetMaterialApp(
      title: 'PulseTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeController.lightTheme,
      darkTheme: ThemeController.darkTheme,
      themeMode: themeController.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
      initialRoute: AppRoutes.auth,
      getPages: AppPages.pages,
      routingCallback: (routing) {
      },
    ));
  }
}