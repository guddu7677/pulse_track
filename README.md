# PulseTrack — Smart Habit & Focus Tracker

PulseTrack is a gesture-driven habit and focus tracking app designed for iOS and Android. This repository showcases production-quality Flutter architecture using GetX state management, custom animation mechanics, native platform channel code (Swift & Kotlin), and a Clean Architecture structure.

---

## 1. Project Setup Steps

1. **Prerequisites**: Ensure Flutter 3.x (Stable) and Dart 3.0+ are installed.
2. **Install Dependencies**: Run `flutter pub get` from the project root.
3. **Generate Code**: Run `flutter pub run build_runner build --delete-conflicting-outputs` to generate Hive adapters for data serialization (`task.g.dart` and `habit.g.dart`).
4. **Run the App**:
   - For Android: `flutter run -d <android-device-id>`
   - For iOS: Run `pod install` in `ios/` directory, then `flutter run -d <ios-device-id>`
5. **Run Tests**: Execute `flutter test` in the terminal to verify the unit test suite.

---

## 2. Xcode Capabilities & Background Configuration

### Background Modes Configuration
To successfully run background sync on iOS devices:
1. Open the project in Xcode (`ios/Runner.xcworkspace`).
2. Go to **Runner Target** → **Signing & Capabilities**.
3. Click **+ Capability** and select **Background Modes**.
4. Enable **Background fetch** and **Background processing**.
5. The corresponding permissions and the background task identifier `com.pulsetrack.habitSync` have already been registered in the `Info.plist` file.

### URL Scheme for Deep Linking
The custom URL scheme `pulsetrack://` is registered in `Info.plist` under `CFBundleURLTypes` to allow incoming deep link routing directly to `pulsetrack://habit/:id` and `pulsetrack://focus/:sessionId`.

---

## 3. Known iOS Simulator & Emulator Limitations

- **Biometric Authentication**: The iOS Simulator does not support real Face ID / Touch ID hardware authentication without manual enrollment settings. Biometric check will gracefully fall back to the Custom Animated PIN Pad.
- **Haptic Engine**: The iOS Simulator does not vibrate on haptic method channel calls. Haptic generator triggers succeed silently. A physical device is required to feel waveforms.
- **Background Tasks**: Apple's `BGTaskScheduler` does not fire on a scheduled interval on simulator builds. Tests must be executed on a provisioned physical device.

---

## 4. Architecture Decision Log (ADL)

### Clean Architecture with GetX
We opted for a **Clean Architecture** layout partitioned into `Data`, `Domain`, and `Presentation` layers:
- **Data Layer**: Houses the `Task` and `Habit` models alongside the `TaskRepositoryImpl`. The repository implements persistence via Hive, providing a clear abstraction over raw storage services.
- **Domain Layer**: Contains use cases (`GetTasksUseCase` and `CompleteTaskUseCase`) that represent isolated business rules. Presenters depend only on these use cases, separating business logic from platform frameworks.
- **Presentation Layer**: Follows GetX state management rules. Every view is bound to its controller via unique `Binding` classes, decoupling view instantiation from controller creation.

### Key GetX Decisions
1. **Binding Separation**: Avoided `Get.put()` inside widget files. All controller allocations are managed lazily in bindings.
2. **GetxService for Services**: Extended `HapticService`, `StorageService`, and `SyncService` as `GetxService` instead of `GetxController`. This marks them as permanent, long-lived resources that survive page transitions.
3. **Workers over Subscriptions**: Used debounced GetX `workers` inside controllers to auto-persist changes after a brief delay, avoiding direct stream listener memory leaks.
4. **Contextless Navigation & Routing**: Registered named routes in `AppPages` and guarded navigation with `AuthMiddleware` and `DeepLinkMiddleware`. This ensures route transitions and deep link redirection flows are centrally organized.

---

## 5. Automated Unit Tests

All 14 tests covering controllers, use cases, and method channel services pass successfully.

```bash
00:00 +0: loading D:/app/pulse_tracker/test/auth_controller_test.dart
00:00 +0: D:/app/pulse_tracker/test/auth_controller_test.dart: Initial Auth State is idle and unauthenticated
00:00 +1: D:/app/pulse_tracker/test/auth_controller_test.dart: Entering digits updates enteredPin
00:00 +2: D:/app/pulse_tracker/test/auth_controller_test.dart: Deleting digits updates enteredPin
00:00 +3: D:/app/pulse_tracker/test/auth_controller_test.dart: Entering correct PIN authenticates user
00:00 +4: D:/app/pulse_tracker/test/auth_controller_test.dart: Entering wrong PIN increments attempts and resets PIN
00:00 +5: D:/app/pulse_tracker/test/haptic_service_test.dart: lightImpact invokes lightImpact method on channel
00:00 +6: D:/app/pulse_tracker/test/haptic_service_test.dart: successImpact invokes successImpact method on channel
00:00 +7: D:/app/pulse_tracker/test/haptic_service_test.dart: errorImpact invokes errorImpact method on channel
00:01 +8: D:/app/pulse_tracker/test/task_controller_test.dart: Tasks list is initially empty and isLoading is true, then false after load
00:01 +9: D:/app/pulse_tracker/test/task_controller_test.dart: Adding task adds it to list and saves
00:02 +10: D:/app/pulse_tracker/test/task_controller_test.dart: Adding task adds it to list and saves
00:02 +11: D:/app/pulse_tracker/test/task_controller_test.dart: Completing task toggles completion and triggers haptics
00:03 +12: D:/app/pulse_tracker/test/task_controller_test.dart: Deleting task removes it and triggers error haptics
00:03 +13: D:/app/pulse_tracker/test/task_controller_test.dart: Reordering tasks changes their order and triggers haptics
00:03 +14: All tests passed!
```
