import 'package:get/get.dart';
import '../../presentation/auth/auth_binding.dart';
import '../../presentation/auth/auth_view.dart';
import '../../presentation/dashboard/dashboard_binding.dart';
import '../../presentation/dashboard/dashboard_view.dart';
import '../../presentation/tasks/task_binding.dart';
import '../../presentation/tasks/task_board_view.dart';
import '../middleware/auth_middleware.dart';
import '../middleware/deep_link_middleware.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.tasks,
      page: () => const TaskBoardView(),
      binding: TaskBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.habitDetail,
      page: () => const DashboardView(), // replace with HabitDetailView
      middlewares: [AuthMiddleware(), DeepLinkMiddleware()],
    ),
    GetPage(
      name: AppRoutes.focusSession,
      page: () => const DashboardView(), // replace with FocusSessionView
      middlewares: [AuthMiddleware(), DeepLinkMiddleware()],
    ),
  ];
}