import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/task.dart';
import '../../data/models/habit.dart';

class StorageService extends GetxService {
  static const _tasksBox = 'tasks';
  static const _habitsBox = 'habits';
  static const _settingsBox = 'settings';

  Future<StorageService> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(HabitAdapter());

    await Hive.openBox<Task>(_tasksBox);
    await Hive.openBox<Habit>(_habitsBox);
    await Hive.openBox(_settingsBox);
    return this;
  }

  Box<Task> get tasks => Hive.box<Task>(_tasksBox);
  Box<Habit> get habits => Hive.box<Habit>(_habitsBox);
  Box get settings => Hive.box(_settingsBox);

  Future<void> put(String boxName, String key, dynamic value) async {
    await Hive.box(boxName).put(key, value);
  }

  dynamic get(String boxName, String key, {dynamic defaultValue}) {
    return Hive.box(boxName).get(key, defaultValue: defaultValue);
  }

  Future<void> delete(String boxName, String key) async {
    await Hive.box(boxName).delete(key);
  }
}