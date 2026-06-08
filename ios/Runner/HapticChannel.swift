import UIKit
import Flutter

// MARK: - HapticChannel
// Registers a Flutter MethodChannel and maps Dart method calls to
// UIImpactFeedbackGenerator / UINotificationFeedbackGenerator patterns.
//
// NOTE: UIImpactFeedbackGenerator only works on a physical device.
// On the iOS Simulator the calls succeed silently with no vibration —
// this is an Apple simulator limitation, not a code defect.

@objc class HapticChannel: NSObject {

    static let channelName = "com.pulsetrack/haptic"

    // MARK: Registration
    @objc static func register(with engine: FlutterEngine) {
        let channel = FlutterMethodChannel(
            name: channelName,
            binaryMessenger: engine.binaryMessenger
        )

        channel.setMethodCallHandler { (call, result) in
            switch call.method {

            // ── Light: single soft tap ──────────────────────────────────
            case "lightImpact":
                let gen = UIImpactFeedbackGenerator(style: .light)
                gen.prepare()
                gen.impactOccurred()
                result(nil)

            // ── Success: medium tap → 100ms gap → heavy tap ─────────────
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

            // ── Error: system notification error (three sharp pulses) ───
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