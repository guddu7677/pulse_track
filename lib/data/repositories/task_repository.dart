import '../../data/models/task.dart';
import '../../core/services/storage_service.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();
  Future<void> saveTasks(List<Task> tasks);
}

class TaskRepositoryImpl implements TaskRepository {
  final StorageService _storageService;

  TaskRepositoryImpl(this._storageService);

  @override
  Future<List<Task>> getTasks() async {
    final box = _storageService.tasks;
    final list = box.values.toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final box = _storageService.tasks;
    await box.clear();
    for (final task in tasks) {
      await box.put(task.id, task);
    }
  }
}
