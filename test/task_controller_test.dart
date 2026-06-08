import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pulse_tracker/presentation/tasks/task_controller.dart';
import 'package:pulse_tracker/data/repositories/task_repository.dart';
import 'package:pulse_tracker/domain/use_cases/get_tasks.dart';
import 'package:pulse_tracker/domain/use_cases/complete_task.dart';
import 'package:pulse_tracker/data/models/task.dart';
import 'package:pulse_tracker/core/services/haptic_service.dart';

class FakeHapticService extends GetxService implements HapticService {
  int lightCount = 0;
  int successCount = 0;
  int errorCount = 0;

  @override
  Future<void> lightImpact() async { lightCount++; }
  @override
  Future<void> successImpact() async { successCount++; }
  @override
  Future<void> errorImpact() async { errorCount++; }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeTaskRepository implements TaskRepository {
  List<Task> storedTasks = [];

  @override
  Future<List<Task>> getTasks() async {
    return List.from(storedTasks);
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    storedTasks = List.from(tasks);
  }
}

void main() {
  late TaskController controller;
  late FakeTaskRepository repository;
  late FakeHapticService fakeHaptic;

  setUp(() {
    Get.reset(); // Reset GetX dependency graph first
    Get.testMode = true; // Set testMode AFTER reset so it is not cleared
    
    fakeHaptic = FakeHapticService();
    Get.put<HapticService>(fakeHaptic);

    repository = FakeTaskRepository();
    final getTasksUseCase = GetTasksUseCase(repository);
    final completeTaskUseCase = CompleteTaskUseCase(repository);

    controller = Get.put<TaskController>(
      TaskController(getTasksUseCase, completeTaskUseCase, repository)
    );
  });

  tearDown(() {
    Get.reset();
  });

  test('Tasks list is initially empty and isLoading is true, then false after load', () async {
    expect(controller.tasks.isEmpty, true);
    expect(controller.isLoading.value, true);

    await Future.delayed(const Duration(milliseconds: 350));
    expect(controller.isLoading.value, false);
  });

  test('Adding task adds it to list and saves', () async {
    await Future.delayed(const Duration(milliseconds: 350));
    controller.addTask('Workout');

    expect(controller.tasks.length, 1);
    expect(controller.tasks.first.title, 'Workout');
    expect(controller.tasks.first.isCompleted, false);
    expect(fakeHaptic.lightCount, 1);

    // Wait for debounce save (500ms)
    await Future.delayed(const Duration(milliseconds: 600));
    expect(repository.storedTasks.length, 1);
  });

  test('Completing task toggles completion and triggers haptics', () async {
    final task = Task(
      id: '1',
      title: 'Meditation',
      createdAt: DateTime.now(),
      order: 0,
    );
    repository.storedTasks = [task];
    
    Get.reset();
    Get.testMode = true;
    fakeHaptic = FakeHapticService();
    Get.put<HapticService>(fakeHaptic);
    final getTasksUseCase = GetTasksUseCase(repository);
    final completeTaskUseCase = CompleteTaskUseCase(repository);
    controller = Get.put<TaskController>(
      TaskController(getTasksUseCase, completeTaskUseCase, repository)
    );

    await Future.delayed(const Duration(milliseconds: 350));
    expect(controller.tasks.length, 1);

    controller.completeTask('1');
    await Future.delayed(const Duration(milliseconds: 50));

    expect(controller.tasks.first.isCompleted, true);
    expect(fakeHaptic.successCount, 1);
  });

  test('Deleting task removes it and triggers error haptics', () async {
    final task = Task(
      id: '1',
      title: 'Read Book',
      createdAt: DateTime.now(),
      order: 0,
    );
    repository.storedTasks = [task];

    Get.reset();
    Get.testMode = true;
    fakeHaptic = FakeHapticService();
    Get.put<HapticService>(fakeHaptic);
    final getTasksUseCase = GetTasksUseCase(repository);
    final completeTaskUseCase = CompleteTaskUseCase(repository);
    controller = Get.put<TaskController>(
      TaskController(getTasksUseCase, completeTaskUseCase, repository)
    );

    await Future.delayed(const Duration(milliseconds: 350));
    expect(controller.tasks.length, 1);

    controller.deleteTask('1');
    expect(controller.tasks.isEmpty, true);
    expect(fakeHaptic.errorCount, 1);
  });

  test('Reordering tasks changes their order and triggers haptics', () async {
    final t1 = Task(id: '1', title: 'Task 1', createdAt: DateTime.now(), order: 0);
    final t2 = Task(id: '2', title: 'Task 2', createdAt: DateTime.now(), order: 1);
    repository.storedTasks = [t1, t2];

    Get.reset();
    Get.testMode = true;
    fakeHaptic = FakeHapticService();
    Get.put<HapticService>(fakeHaptic);
    final getTasksUseCase = GetTasksUseCase(repository);
    final completeTaskUseCase = CompleteTaskUseCase(repository);
    controller = Get.put<TaskController>(
      TaskController(getTasksUseCase, completeTaskUseCase, repository)
    );

    await Future.delayed(const Duration(milliseconds: 350));
    expect(controller.tasks[0].id, '1');

    controller.reorderTasks(0, 2); // move t1 to index 1 (after t2)
    expect(controller.tasks[0].id, '2');
    expect(controller.tasks[1].id, '1');
    expect(controller.tasks[0].order, 0);
    expect(controller.tasks[1].order, 1);
    expect(fakeHaptic.lightCount, 1);
  });
}
