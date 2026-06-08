import UIKit
import Flutter

// MARK: - FontScaleChannel
//
// Wraps an EventChannel that emits the current iOS Dynamic Type scale factor
// as a Double (1.0 = default, >1.0 = larger text, <1.0 = smaller text).
//
// NOTE: iOS does not expose a raw numeric scale the way Android does.
// We map UIContentSizeCategory to a relative Double so Flutter can use
// the same logic on both platforms.
//
// Setup: Call FontScaleChannel.register(with:) from AppDelegate /
// FlutterViewController after the engine is started. Also call
// emitCurrentScale() whenever UIContentSizeCategoryDidChange fires.

@objc class FontScaleChannel: NSObject, FlutterStreamHandler {

    static let channelName = "com.pulsetrack/font_scale"

    private var eventSink: FlutterEventSink?
    private var observer: NSObjectProtocol?

    // MARK: - Registration
    @objc func register(with engine: FlutterEngine) {
        let channel = FlutterEventChannel(
            name: FontScaleChannel.channelName,
            binaryMessenger: engine.binaryMessenger
        )
        channel.setStreamHandler(self)
    }

    // MARK: - FlutterStreamHandler
    func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = eventSink

        // Emit current value immediately so Flutter has a value on first frame
        eventSink(FontScaleChannel.scaleForCategory(
            UIApplication.shared.preferredContentSizeCategory
        ))

        // Observe future Dynamic Type changes
        observer = NotificationCenter.default.addObserver(
            forName: UIContentSizeCategory.didChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            if let category = notification.userInfo?[UIContentSizeCategory.newValueUserInfoKey]
                               as? UIContentSizeCategory {
                self?.eventSink?(FontScaleChannel.scaleForCategory(category))
            }
        }

        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        if let obs = observer {
            NotificationCenter.default.removeObserver(obs)
            observer = nil
        }
        eventSink = nil
        return nil
    }

    // MARK: - Scale mapping
    // Maps UIContentSizeCategory → approximate numeric scale relative to "large" (default).
    // Mirrors the Android fontScale convention: 1.0 = normal, 1.3 = large, etc.
    static func scaleForCategory(_ category: UIContentSizeCategory) -> Double {
        switch category {
        case .extraSmall:                    return 0.82
        case .small:                         return 0.88
        case .medium:                        return 0.94
        case .large:                         return 1.00   // system default
        case .extraLarge:                    return 1.12
        case .extraExtraLarge:               return 1.23
        case .extraExtraExtraLarge:          return 1.35
        case .accessibilityMedium:           return 1.50
        case .accessibilityLarge:            return 1.65
        case .accessibilityExtraLarge:       return 1.80
        case .accessibilityExtraExtraLarge:  return 1.95
        case .accessibilityExtraExtraExtraLarge: return 2.10
        default:                             return 1.00
        }
    }
}