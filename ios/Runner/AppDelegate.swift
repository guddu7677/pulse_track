import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {

    // Retain channel handlers for their lifetime
    private let fontScaleChannel = FontScaleChannel()

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

        guard let engine = (window?.rootViewController as? FlutterViewController)?.engine else {
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        }

        // Task 2 — Haptic MethodChannel
        HapticChannel.register(with: engine)

        // Task 7 — Font Scale EventChannel
        fontScaleChannel.register(with: engine)

        // Task 4 — Background task scheduling
        // MUST be registered before application finishes launching (Apple requirement)
        BackgroundTaskHandler.registerTasks()
        BackgroundTaskHandler.scheduleAppRefresh()

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // Called when the app is brought back to foreground — reschedule if needed
    override func applicationDidBecomeActive(_ application: UIApplication) {
        BackgroundTaskHandler.scheduleAppRefresh()
    }
}