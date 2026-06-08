import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

class StorageService extends GetxService {
  static const _tasksBox = 'tasks';
  static const _habitsBox = 'habits';
  static const _settingsBox = 'settings';

  Future<StorageService> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_tasksBox);
    await Hive.openBox(_habitsBox);
    await Hive.openBox(_settingsBox);
    return this;
  }

  Box get tasks => Hive.box(_tasksBox);
  Box get habits => Hive.box(_habitsBox);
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