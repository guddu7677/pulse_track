import 'package:get/get.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/models/task.dart';

class TaskController extends GetxController {
  final _haptic = Get.find<HapticService>();
  final _storage = Get.find<StorageService>();

  final tasks = RxList<Task>([]);
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTasks();

    // Worker: auto-save whenever tasks list changes, debounced 500ms
    debounce(tasks, (_) => _persistTasks(), time: const Duration(milliseconds: 500));
  }

  Future<void> _loadTasks() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 300)); // simulate Hive read

    final box = _storage.tasks;
    final loaded = box.values.map((v) {
      try {
        return Task.fromMap(Map<String, dynamic>.from(v as Map));
      } catch (_) {
        return null;
      }
    }).whereType<Task>().toList();

    loaded.sort((a, b) => a.order.compareTo(b.order));
    tasks.assignAll(loaded);
    isLoading.value = false;
  }

  Future<void> _persistTasks() async {
    final box = _storage.tasks;
    await box.clear();
    for (final task in tasks) {
      await box.put(task.id, task.toMap());
    }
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

  void completeTask(String id) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    tasks[index] = tasks[index].copyWith(isCompleted: !tasks[index].isCompleted);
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
    // Update order field for all tasks
    for (int i = 0; i < tasks.length; i++) {
      tasks[i] = tasks[i].copyWith(order: i);
    }
    tasks.refresh();
    _haptic.lightImpact(); // haptic tick on reorder
  }
}