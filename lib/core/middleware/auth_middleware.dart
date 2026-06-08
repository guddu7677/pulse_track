import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../presentation/auth/auth_controller.dart';
import '../routes/app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    if (!authController.isAuthenticated.value) {
      // Save intended route for post-login redirect
      authController.pendingRoute.value = route ?? AppRoutes.dashboard;
      return const RouteSettings(name: AppRoutes.auth);
    }
    return null;
  }
}