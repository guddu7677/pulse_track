import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse_tracker/core/services/haptic_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HapticService service;
  final log = <MethodCall>[];

  setUp(() {
    service = HapticService();
    // Intercept MethodChannel calls
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.pulsetrack/haptic'),
      (MethodCall methodCall) async {
        log.add(methodCall);
        return null;
      },
    );
  });

  tearDown(() {
    log.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.pulsetrack/haptic'),
      null,
    );
  });

  test('lightImpact invokes lightImpact method on channel', () async {
    await service.lightImpact();
    expect(log.length, 1);
    expect(log.first.method, 'lightImpact');
  });

  test('successImpact invokes successImpact method on channel', () async {
    await service.successImpact();
    expect(log.length, 1);
    expect(log.first.method, 'successImpact');
  });

  test('errorImpact invokes errorImpact method on channel', () async {
    await service.errorImpact();
    expect(log.length, 1);
    expect(log.first.method, 'errorImpact');
  });
}
