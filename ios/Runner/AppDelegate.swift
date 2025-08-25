import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {

  private let channelName = "demo.battery/channel"
  private let eventsName = "demo.battery/events"
  private var eventSink: FlutterEventSink?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    let controller = window?.rootViewController as! FlutterViewController

    // TODO 3.0 Flutter -> iOS: Se configuran validaciones del método que se manda a llamar
    let methodChannel = FlutterMethodChannel(name: channelName, binaryMessenger: controller.binaryMessenger)
    methodChannel.setMethodCallHandler { [weak self] call, result in
      // TODO 3.1 Validación del método getBatteryLevel desde Flutter
      if call.method == "getBatteryLevel" {
        result(self?.getBatteryLevel() ?? -1)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    // TODO 3.2 iOS -> Flutter (eventos en vivo): se configura streaming con EventChannel
    let eventChannel = FlutterEventChannel(name: eventsName, binaryMessenger: controller.binaryMessenger)
    eventChannel.setStreamHandler(self)

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  // TODO 3.3 Función nativa de iOS para obtener nivel de batería usando UIDevice
  private func getBatteryLevel() -> Int {
    UIDevice.current.isBatteryMonitoringEnabled = true
    return Int(UIDevice.current.batteryLevel * 100)
  }
}

// TODO 3.4 Extensión para implementar FlutterStreamHandler y manejar eventos de batería
extension AppDelegate: FlutterStreamHandler {
  // TODO 3.5 onListen: Registrar listener para eventos en tiempo real de iOS
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.eventSink = events
    UIDevice.current.isBatteryMonitoringEnabled = true
    // TODO 3.6 eventSink para disparar evento inicial con nivel actual de batería
    events(Int(UIDevice.current.batteryLevel * 100))
    return nil
  }

  // TODO 3.7 onCancel: Limpiar recursos cuando se cancela el stream
  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }
}