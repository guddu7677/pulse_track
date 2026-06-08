import 'package:get/get.dart';
import 'package:pulse_tracker/core/services/storage_service.dart';
import 'package:pulse_tracker/data/repositories/task_repository.dart';
import 'package:pulse_tracker/domain/use_cases/complete_task.dart';
import 'package:pulse_tracker/domain/use_cases/get_tasks.dart';
import 'task_controller.dart';

class TaskBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TaskRepository>(() => TaskRepositoryImpl(Get.find<StorageService>()));
    Get.lazyPut<GetTasksUseCase>(() => GetTasksUseCase(Get.find<TaskRepository>()));
    Get.lazyPut<CompleteTaskUseCase>(() => CompleteTaskUseCase(Get.find<TaskRepository>()));
    Get.lazyPut<TaskController>(() => TaskController(
      Get.find<GetTasksUseCase>(),
      Get.find<CompleteTaskUseCase>(),
      Get.find<TaskRepository>(),
    ));
  }
}