import 'package:get/get.dart';
import 'package:pulse_tracker/core/services/haptic_service.dart';
import 'package:pulse_tracker/data/models/task.dart';
import 'package:pulse_tracker/data/repositories/task_repository.dart';
import 'package:pulse_tracker/domain/use_cases/complete_task.dart';
import 'package:pulse_tracker/domain/use_cases/get_tasks.dart';

class TaskController extends GetxController {
  final GetTasksUseCase _getTasksUseCase;
  final CompleteTaskUseCase _completeTaskUseCase;
  final TaskRepository _repository;
  final _haptic = Get.find<HapticService>();

  final tasks = RxList<Task>([]);
  final isLoading = true.obs;

  TaskController(this._getTasksUseCase, this._completeTaskUseCase, this._repository);

  @override
  void onInit() {
    super.onInit();
    _loadTasks();

    debounce(tasks, (_) => _persistTasks(), time: const Duration(milliseconds: 500));
  }

  Future<void> _loadTasks() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 300)); 
    final loaded = await _getTasksUseCase();
    tasks.assignAll(loaded);
    isLoading.value = false;
  }

  Future<void> _persistTasks() async {
    await _repository.saveTasks(tasks);
  }

  void addTask(String title, {String category = 'general'}) {
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      createdAt: DateTime.now(),
      order: tasks.length,
      category: category,
    );
    tasks.add(task);
    _haptic.lightImpact();
  }

  void completeTask(String id) async {
    final updatedList = await _completeTaskUseCase(tasks, id);
    tasks.assignAll(updatedList);
    tasks.refresh();
    _haptic.successImpact();
  }

  void deleteTask(String id) {
    tasks.removeWhere((t) => t.id == id);
    _haptic.errorImpact();
  }

  void reorderTasks(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex -= 1;
    final task = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, task);
    for (int i = 0; i < tasks.length; i++) {
      tasks[i] = tasks[i].copyWith(order: i);
    }
    tasks.refresh();
    _haptic.lightImpact(); 
  }
}