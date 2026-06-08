import BackgroundTasks
import Flutter

@objc class BackgroundTaskHandler: NSObject {

    static let taskIdentifier = "com.pulsetrack.habitSync"

    @objc static func registerTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: taskIdentifier,
            using: nil
        ) { task in
            guard let refreshTask = task as? BGAppRefreshTask else { return }
            BackgroundTaskHandler.handleAppRefresh(task: refreshTask)
        }
    }

    @objc static func scheduleAppRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)

        do {
            try BGTaskScheduler.shared.submit(request)
            print("PulseTrack: BGAppRefreshTask scheduled ✓")
        } catch {
            print("PulseTrack: Could not schedule app refresh — \(error)")
        }
    }

    private static func handleAppRefresh(task: BGAppRefreshTask) {
        scheduleAppRefresh()
        task.expirationHandler = {
            print("PulseTrack: BGAppRefreshTask expired before completion")
        }

        triggerDartSync { success in
            task.setTaskCompleted(success: success)
        }
    }


    private static func triggerDartSync(completion: @escaping (Bool) -> Void) {
        let engine = FlutterEngine(name: "PulseTrackBackgroundEngine")
        engine.run()   

        let channel = FlutterMethodChannel(
            name: "com.pulsetrack/sync",
            binaryMessenger: engine.binaryMessenger
        )

        channel.setMethodCallHandler { (call, result) in
            if call.method == "backgroundReady" {
                channel.invokeMethod("syncHabits", arguments: nil) { res in
                    if let error = res as? FlutterError {
                        print("PulseTrack: Dart sync error — \(error.code): \(error.message ?? "")")
                        completion(false)
                    } else {
                        let success = res as? Bool ?? false
                        print("PulseTrack: Dart sync completed — \(success)")
                        completion(success)
                    }
                }
                result(nil)
            } else {
                result(FlutterMethodNotImplemented)
            }
        }
    }
}