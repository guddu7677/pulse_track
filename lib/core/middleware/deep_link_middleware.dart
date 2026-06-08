import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../presentation/auth/auth_controller.dart';
import '../routes/app_routes.dart';

class DeepLinkMiddleware extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    if (!authController.isAuthenticated.value) {
      // Save deep link, redirect to auth, restore after login
      authController.pendingRoute.value = route ?? AppRoutes.dashboard;
      return const RouteSettings(name: AppRoutes.auth);
    }
    return null;
  }
}