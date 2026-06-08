import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

class CompleteTaskUseCase {
  final TaskRepository repository;

  CompleteTaskUseCase(this.repository);

  Future<List<Task>> call(List<Task> tasks, String id) async {
    final list = List<Task>.from(tasks);
    final index = list.indexWhere((t) => t.id == id);
    if (index != -1) {
      list[index] = list[index].copyWith(isCompleted: !list[index].isCompleted);
      await repository.saveTasks(list);
    }
    return list;
  }
}
