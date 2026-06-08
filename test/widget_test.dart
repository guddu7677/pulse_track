import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pulse_tracker/core/services/storage_service.dart';
import 'package:pulse_tracker/core/services/haptic_service.dart';

class FakeStorageService extends GetxService implements StorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeHapticService extends GetxService implements HapticService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('App initialization smoke test', () {
    // Verify that we can inject services correctly
    Get.put<StorageService>(FakeStorageService());
    Get.put<HapticService>(FakeHapticService());

    expect(Get.find<StorageService>(), isA<FakeStorageService>());
    expect(Get.find<HapticService>(), isA<FakeHapticService>());

    Get.delete<StorageService>();
    Get.delete<HapticService>();
  });
}
