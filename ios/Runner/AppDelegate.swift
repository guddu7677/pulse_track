import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {

    private let fontScaleChannel = FontScaleChannel()

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

        guard let engine = (window?.rootViewController as? FlutterViewController)?.engine else {
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        }
        HapticChannel.register(with: engine)
        fontScaleChannel.register(with: engine)
        BackgroundTaskHandler.registerTasks()
        BackgroundTaskHandler.scheduleAppRefresh()

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    override func applicationDidBecomeActive(_ application: UIApplication) {
        BackgroundTaskHandler.scheduleAppRefresh()
    }
}