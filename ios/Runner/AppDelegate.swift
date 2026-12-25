import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var privacyOverlay: UIVisualEffectView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "com.dailylifeos.app/security",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        if call.method == "setSecureScreen" {
          let enabled = (call.arguments as? [String: Any])?["enabled"] as? Bool ?? false
          self?.togglePrivacyOverlay(enabled: enabled)
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func togglePrivacyOverlay(enabled: Bool) {
    if !enabled {
      privacyOverlay?.removeFromSuperview()
      privacyOverlay = nil
      return
    }
    NotificationCenter.default.addObserver(
      forName: UIApplication.willResignActiveNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      guard let self = self, let win = self.window, self.privacyOverlay == nil else { return }
      let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
      blur.frame = win.bounds
      blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      win.addSubview(blur)
      self.privacyOverlay = blur
    }
    NotificationCenter.default.addObserver(
      forName: UIApplication.didBecomeActiveNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.privacyOverlay?.removeFromSuperview()
      self?.privacyOverlay = nil
    }
  }
}
