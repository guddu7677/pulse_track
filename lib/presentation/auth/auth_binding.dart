import 'package:get/get.dart';
import 'auth_controller.dart';

// All Get.put() calls live in Binding classes — never in widget files
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
  }
}