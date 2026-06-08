import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pulse_tracker/presentation/auth/auth_controller.dart';
import 'package:pulse_tracker/core/services/storage_service.dart';
import 'package:pulse_tracker/core/services/haptic_service.dart';

class FakeStorageService extends GetxService implements StorageService {
  final Map<String, Map<String, dynamic>> _data = {};

  @override
  dynamic get(String box, String key, {dynamic defaultValue}) {
    return _data[box]?[key] ?? defaultValue;
  }

  @override
  Future<void> put(String box, String key, dynamic value) async {
    _data.putIfAbsent(box, () => {})[key] = value;
  }

  @override
  Future<void> delete(String box, String key) async {
    _data[box]?.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

void main() {
  late AuthController controller;
  late FakeStorageService fakeStorage;
  late FakeHapticService fakeHaptic;

  setUp(() {
    Get.reset(); // Reset GetX dependency graph first
    Get.testMode = true; // Set testMode AFTER reset so it is not cleared
    
    fakeStorage = FakeStorageService();
    fakeHaptic = FakeHapticService();
    
    Get.put<StorageService>(fakeStorage);
    Get.put<HapticService>(fakeHaptic);
    controller = Get.put<AuthController>(AuthController());
  });

  tearDown(() {
    Get.reset();
  });

  test('Initial Auth State is idle and unauthenticated', () {
    expect(controller.authState.value, AuthState.idle);
    expect(controller.isAuthenticated.value, false);
    expect(controller.enteredPin.value, '');
  });

  test('Entering digits updates enteredPin', () {
    controller.onPinDigitEntered('1');
    controller.onPinDigitEntered('2');
    expect(controller.enteredPin.value, '12');
    expect(fakeHaptic.lightCount, 2);
  });

  test('Deleting digits updates enteredPin', () {
    controller.onPinDigitEntered('1');
    controller.onPinDigitEntered('2');
    controller.onPinDeleted();
    expect(controller.enteredPin.value, '1');
    expect(fakeHaptic.lightCount, 3); // 2 inputs + 1 delete
  });

  test('Entering correct PIN authenticates user', () async {
    await fakeStorage.put('settings', 'user_pin', '1234');
    controller.onPinDigitEntered('1');
    controller.onPinDigitEntered('2');
    controller.onPinDigitEntered('3');
    controller.onPinDigitEntered('4'); // triggers validation

    expect(controller.isAuthenticated.value, true);
    expect(controller.authState.value, AuthState.authenticated);
    expect(fakeHaptic.successCount, 1);
  });

  test('Entering wrong PIN increments attempts and resets PIN', () async {
    await fakeStorage.put('settings', 'user_pin', '1234');
    controller.onPinDigitEntered('1');
    controller.onPinDigitEntered('1');
    controller.onPinDigitEntered('1');
    controller.onPinDigitEntered('1'); // triggers validation

    expect(controller.isAuthenticated.value, false);
    expect(controller.enteredPin.value, '');
    expect(controller.pinAttempts.value, 1);
    expect(controller.authError.value, AuthError.pinIncorrect);
    expect(fakeHaptic.errorCount, 1);
  });
}
