import Cocoa
import FlutterMacOS
#if canImport(FoundationModels)
import FoundationModels
#endif

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.contentMinSize = NSSize(width: 800, height: 700)

    RegisterGeneratedPlugins(registry: flutterViewController)
    AppleIntelligence.register(with: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Apple's on-device model, for drafting replies to reviews. Nothing leaves
/// the Mac. `availability` says whether it can run; `draft` answers a prompt.
enum AppleIntelligence {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "kestrel/apple_intelligence", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "availability":
        result(availability())
      case "draft":
        guard let args = call.arguments as? [String: String],
          let instructions = args["instructions"],
          let prompt = args["prompt"]
        else {
          result(FlutterError(code: "bad_arguments", message: "draft needs instructions and prompt", details: nil))
          return
        }
        draft(instructions: instructions, prompt: prompt, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  static func availability() -> String {
    #if canImport(FoundationModels)
    if #available(macOS 26.0, *) {
      switch SystemLanguageModel.default.availability {
      case .available:
        return "available"
      case .unavailable(let reason):
        switch reason {
        case .deviceNotEligible: return "deviceNotEligible"
        case .appleIntelligenceNotEnabled: return "appleIntelligenceNotEnabled"
        case .modelNotReady: return "modelNotReady"
        @unknown default: return "unavailable"
        }
      }
    }
    #endif
    return "systemTooOld"
  }

  static func draft(instructions: String, prompt: String, result: @escaping FlutterResult) {
    #if canImport(FoundationModels)
    if #available(macOS 26.0, *) {
      Task { @MainActor in
        do {
          let session = LanguageModelSession(instructions: instructions)
          let response = try await session.respond(to: prompt)
          result(response.content)
        } catch {
          result(FlutterError(code: "generation_failed", message: "\(error)", details: nil))
        }
      }
      return
    }
    #endif
    result(FlutterError(code: "unavailable", message: "Apple Intelligence needs macOS 26 or later.", details: nil))
  }
}
