import Flutter
import Foundation
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let fileIntentChannelName = "sekai_text/file_intents"
  private var pendingIncomingFiles: [String] = []
  private let pendingIncomingFilesLock = NSLock()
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
      let files = self?.takePendingIncomingFiles() ?? []
      result(files)
    }
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    enqueueIncomingFile(url)
    return true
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
      enqueuePendingIncomingFile(target.path)
    } catch {
      // An unreadable external file must not prevent the app from opening.
      try? FileManager.default.removeItem(at: targetDirectory)
    }
  }

  private func enqueuePendingIncomingFile(_ path: String) {
    pendingIncomingFilesLock.lock()
    pendingIncomingFiles.append(path)
    pendingIncomingFilesLock.unlock()

    let notify = { [weak self] in
      self?.fileIntentChannel?.invokeMethod("fileOpened", arguments: path)
    }
    if Thread.isMainThread {
      notify()
    } else {
      DispatchQueue.main.async(execute: notify)
    }
  }

  private func takePendingIncomingFiles() -> [String] {
    pendingIncomingFilesLock.lock()
    defer { pendingIncomingFilesLock.unlock() }
    let files = pendingIncomingFiles
    pendingIncomingFiles.removeAll()
    return files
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
