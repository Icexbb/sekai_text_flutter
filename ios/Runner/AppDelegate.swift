import Flutter
import Foundation
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let fileIntentChannelName = "sekai_text/file_intents"
  private var pendingIncomingFiles: [String] = []
  private var fileIntentChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: Self.fileIntentChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    fileIntentChannel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "getPendingFiles" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let files = self?.pendingIncomingFiles ?? []
      self?.pendingIncomingFiles.removeAll()
      result(files)
    }
  }

  func enqueueIncomingFile(_ url: URL) {
    let accessed = url.startAccessingSecurityScopedResource()
    defer {
      if accessed { url.stopAccessingSecurityScopedResource() }
    }

    let cacheDirectory = FileManager.default.urls(
      for: .cachesDirectory,
      in: .userDomainMask
    )[0].appendingPathComponent("incoming", isDirectory: true)
    let targetDirectory = cacheDirectory.appendingPathComponent(
      UUID().uuidString,
      isDirectory: true
    )
    do {
      try FileManager.default.createDirectory(
        at: cacheDirectory,
        withIntermediateDirectories: true
      )
      let name = Self.sanitizeFileName(url.lastPathComponent)
      try FileManager.default.createDirectory(
        at: targetDirectory,
        withIntermediateDirectories: true
      )
      let target = targetDirectory.appendingPathComponent(name)
      try FileManager.default.copyItem(at: url, to: target)
      pendingIncomingFiles.append(target.path)
      DispatchQueue.main.async { [weak self] in
        self?.fileIntentChannel?.invokeMethod(
          "fileOpened",
          arguments: target.path
        )
      }
    } catch {
      // An unreadable external file must not prevent the app from opening.
      try? FileManager.default.removeItem(at: targetDirectory)
    }
  }

  private static func sanitizeFileName(_ value: String) -> String {
    let allowed = CharacterSet.alphanumerics.union(
      CharacterSet(charactersIn: ".-_"))
    let name = value.unicodeScalars.map { scalar in
      allowed.contains(scalar) ? String(scalar) : "_"
    }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
    return name.isEmpty || name == "." || name == ".." ? "incoming.txt" : name
  }
}
