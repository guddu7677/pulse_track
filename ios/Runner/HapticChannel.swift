import UIKit
import Flutter

@objc class HapticChannel: NSObject {

    static let channelName = "com.pulsetrack/haptic"

    @objc static func register(with engine: FlutterEngine) {
        let channel = FlutterMethodChannel(
            name: channelName,
            binaryMessenger: engine.binaryMessenger
        )

        channel.setMethodCallHandler { (call, result) in
            switch call.method {

            case "lightImpact":
                let gen = UIImpactFeedbackGenerator(style: .light)
                gen.prepare()
                gen.impactOccurred()
                result(nil)

            case "successImpact":
                let gen1 = UIImpactFeedbackGenerator(style: .medium)
                gen1.prepare()
                gen1.impactOccurred()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                    let gen2 = UIImpactFeedbackGenerator(style: .heavy)
                    gen2.prepare()
                    gen2.impactOccurred()
                }
                result(nil)

            case "errorImpact":
                let gen = UINotificationFeedbackGenerator()
                gen.prepare()
                gen.notificationOccurred(.error)
                result(nil)

            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }
}