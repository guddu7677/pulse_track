import BackgroundTasks
import Flutter

// MARK: - BackgroundTaskHandler
//
// IMPORTANT SETUP STEPS (physical device + Xcode required):
//   1. In Xcode → Target → Signing & Capabilities → "+ Capability" → Background Modes
//   2. Enable "Background fetch" AND "Background processing"
//   3. Add "com.pulsetrack.habitSync" to BGTaskSchedulerPermittedIdentifiers in Info.plist
//   4. BGTaskScheduler does NOT fire on the iOS Simulator — physical device required
//
// Architecture:
//   AppDelegate calls BackgroundTaskHandler.registerTasks() before
//   applicationDidFinishLaunching completes (mandatory requirement by Apple).
//   The handler launches a headless FlutterEngine, calls SyncService.syncHabits()
//   on the Dart side, then marks the task complete.

@objc class BackgroundTaskHandler: NSObject {

    // Must match BGTaskSchedulerPermittedIdentifiers entry in Info.plist
    static let taskIdentifier = "com.pulsetrack.habitSync"

    // MARK: - Register (call from AppDelegate before app finishes launching)
    @objc static func registerTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: taskIdentifier,
            using: nil
        ) { task in
            guard let refreshTask = task as? BGAppRefreshTask else { return }
            BackgroundTaskHandler.handleAppRefresh(task: refreshTask)
        }
    }

    // MARK: - Schedule next refresh
    @objc static func scheduleAppRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        // Earliest start: 15 minutes from now (system may delay further)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)

        do {
            try BGTaskScheduler.shared.submit(request)
            print("PulseTrack: BGAppRefreshTask scheduled ✓")
        } catch {
            print("PulseTrack: Could not schedule app refresh — \(error)")
        }
    }

    // MARK: - Handle refresh
    private static func handleAppRefresh(task: BGAppRefreshTask) {
        // Immediately reschedule before doing work so future refreshes aren't blocked
        scheduleAppRefresh()

        // Expiration handler — clean up if the system kills us early
        task.expirationHandler = {
            print("PulseTrack: BGAppRefreshTask expired before completion")
        }

        // Launch headless FlutterEngine and trigger Dart-side sync
        triggerDartSync { success in
            task.setTaskCompleted(success: success)
        }
    }

    // MARK: - Headless Flutter sync
    // Spins up a background FlutterEngine, calls SyncService via MethodChannel,
    // then tears the engine down. Results are written to Hive by the Dart layer.
    private static func triggerDartSync(completion: @escaping (Bool) -> Void) {
        let engine = FlutterEngine(name: "PulseTrackBackgroundEngine")
        engine.run()   // Executes main() entrypoint in background

        let channel = FlutterMethodChannel(
            name: "com.pulsetrack/sync",
            binaryMessenger: engine.binaryMessenger
        )

        channel.invokeMethod("syncHabits", arguments: nil) { result in
            if let error = result as? FlutterError {
                print("PulseTrack: Dart sync error — \(error.code): \(error.message ?? "")")
                completion(false)
            } else {
                print("PulseTrack: Dart sync completed — \(String(describing: result))")
                completion(true)
            }
            // Engine will be deallocated when this scope exits
        }
    }
}