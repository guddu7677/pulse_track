import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'storage_service.dart';
class SyncService extends GetxService {
  static const _channel = MethodChannel('com.pulsetrack/sync');

  final isSyncing = false.obs;
  final lastSyncTime = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    _channel.setMethodCallHandler(_handleNativeCall);
    _channel.invokeMethod('backgroundReady').catchError((e) {
    });
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (call.method == 'syncHabits') {
      return await syncHabits();
    }
    return null;
  }

  Future<bool> syncHabits() async {
    if (isSyncing.value) return false;
    isSyncing.value = true;
    try {
      final storage = Get.find<StorageService>();
      final habits = storage.habits.values.toList();

      final now = DateTime.now();
      int overdueCount = 0;

      for (final habit in habits) {
        if (habit.dueDate.isBefore(now) && !habit.isCompleted && !habit.isOverdue) {
          overdueCount++;
          habit.isOverdue = true;
          await habit.save();
        }
      }

      lastSyncTime.value = DateTime.now();
      Get.log('SyncService: sync complete — $overdueCount overdue habits found');
      return true;
    } catch (e) {
      Get.log('SyncService error: $e');
      return false;
    } finally {
      isSyncing.value = false;
    }
  }
}