import UIKit
import Flutter

@UIApplicationMain
class AppDelegate: FlutterAppDelegate {

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    let controller = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(
      name: "app_group",
      binaryMessenger: controller.binaryMessenger
    )

    channel.setMethodCallHandler { call, result in
      let suite = UserDefaults(suiteName: "group.id.bee.appshare")

      switch call.method {

      // -----------------------------
      // SET SINGLE STRING
      // -----------------------------
      case "set":
        guard let args = call.arguments as? [String: Any],
              let key = args["key"] as? String,
              let value = args["value"] else {
          result(FlutterError(code: "BAD_ARGS", message: nil, details: nil))
          return
        }

        suite?.set(value, forKey: key)
        suite?.synchronize()
        result(nil)

      // -----------------------------
      // GET SINGLE STRING
      // -----------------------------
      case "get":
        guard let args = call.arguments as? [String: Any],
              let key = args["key"] as? String else {
          result(nil)
          return
        }
        result(suite?.string(forKey: key))

      // -----------------------------
      // SET LIST<String>
      // -----------------------------
      case "setList":
        guard let args = call.arguments as? [String: Any],
              let key = args["key"] as? String,
              let values = args["values"] as? [String] else {
          result(FlutterError(code: "BAD_ARGS", message: nil, details: nil))
          return
        }

        suite?.set(values, forKey: key)
        suite?.synchronize()
        result(nil)

      // -----------------------------
      // GET LIST<String>
      // -----------------------------
      case "getList":
        guard let args = call.arguments as? [String: Any],
              let key = args["key"] as? String else {
          result(nil)
          return
        }

        let list = suite?.stringArray(forKey: key)
        result(list)
    
          // -----------------------------
          // CLEAR KEY
          // -----------------------------
          case "clear":
              guard let args = call.arguments as? [String: Any],
                    let key = args["key"] as? String else {
                  result(FlutterError(code: "BAD_ARGS", message: nil, details: nil))
                  return
              }
              suite?.removeObject(forKey: key)
              suite?.synchronize()
              result(nil)
          
          // -----------------------------
          // CLEAR ALL DATA
          // -----------------------------
          case "clearAll":
              if let domain = suite?.dictionaryRepresentation() {
                  for key in domain.keys {
                      suite?.removeObject(forKey: key)
                  }
              }
              suite?.synchronize()
              result(nil)


      default:
        result(FlutterMethodNotImplemented)
      }
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
