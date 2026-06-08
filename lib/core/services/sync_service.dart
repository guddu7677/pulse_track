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
    // Listen for sync requests from native WorkManager (headless engine calls this)
    _channel.setMethodCallHandler(_handleNativeCall);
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
      // Check overdue habits from Hive and update states
      final storage = Get.find<StorageService>();
      final habitsMap = storage.habits.toMap();

      final now = DateTime.now();
      int overdueCount = 0;

      for (final entry in habitsMap.entries) {
        final habit = entry.value as Map?;
        if (habit == null) continue;
        final dueDateStr = habit['dueDate'] as String?;
        if (dueDateStr != null) {
          final due = DateTime.tryParse(dueDateStr);
          if (due != null && due.isBefore(now) && habit['completed'] != true) {
            overdueCount++;
            // Mark as overdue in Hive
            await storage.put('habits', entry.key, {...habit, 'overdue': true});
          }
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