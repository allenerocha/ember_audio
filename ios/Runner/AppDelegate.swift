// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Flutter
import UIKit
import Intents
import AVKit
import MediaPlayer
import workmanager_apple
import FirebaseCore
import FirebaseCrashlytics
#if canImport(ActivityKit)
import ActivityKit
#endif
#if canImport(background_downloader)
import background_downloader
#endif

#if canImport(ActivityKit)
@available(iOS 16.1, *)
struct DownloadActivityAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var title: String
    var progress: Double
    var status: String
  }

  var downloadId: String
}
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  let flutterEngine = FlutterEngine(name: "SharedEngine", project: nil, allowHeadlessExecution: true)
  private var assistantChannel: FlutterMethodChannel?
  private var audioRoutingChannel: FlutterMethodChannel?
  private var keepAliveChannel: FlutterMethodChannel?
  private var backgroundTaskIdentifier: UIBackgroundTaskIdentifier = .invalid

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Configure Firebase natively before any scene, background isolate, or delegate runs
    FirebaseApp.configure()
    NativeLogger.log("[AppDelegate] FirebaseApp configured successfully natively")

    // Register plugins for background isolates.
    SwiftFlutterForegroundTaskPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: "dev.morninglight.ember_audio.rssCheck")
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: "com.emberaudio.ember.rssCheck")
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: "workmanager.background.task")
    WorkmanagerPlugin.registerLaunchHandlers()
    cleanOrphanedAppGroupDefaults()

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }

    flutterEngine.run()
    GeneratedPluginRegistrant.register(with: flutterEngine)

    CarPlayChannelHandler.shared.register(with: flutterEngine.binaryMessenger)
    WatchChannelHandler.shared.register(with: flutterEngine.binaryMessenger)
    assistantChannel = FlutterMethodChannel(
      name: "com.emberaudio.ember/assistant",
      binaryMessenger: flutterEngine.binaryMessenger
    )
    setupNotificationChannel(messenger: flutterEngine.binaryMessenger)
    setupAudioRoutingChannel(messenger: flutterEngine.binaryMessenger)
    setupDownloadActivityChannel(messenger: flutterEngine.binaryMessenger)
    setupKeepAliveChannel(messenger: flutterEngine.binaryMessenger)
    setupStorageChannel(messenger: flutterEngine.binaryMessenger)
    setupNativeBackgroundDownloaderHooks()

    NativeLogger.log("[AppDelegate] didFinishLaunchingWithOptions completed successfully")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func cleanOrphanedAppGroupDefaults() {
    let suiteName = "group.com.emberaudio.ember"
    if let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: suiteName) {
      let prefsDir = containerURL.appendingPathComponent("Library/Preferences", isDirectory: true)
      let plistURL = prefsDir.appendingPathComponent("\(suiteName).plist")

      if let attrs = try? FileManager.default.attributesOfItem(atPath: plistURL.path),
         let fileSize = attrs[.size] as? UInt64,
         fileSize > 50_000 {
        NativeLogger.log("[AppGroup] Detected bloated App Group plist (\(fileSize) bytes). Deleting physical file...")
        try? FileManager.default.removeItem(at: plistURL)
        if let defaults = UserDefaults(suiteName: suiteName) {
          defaults.removePersistentDomain(forName: suiteName)
          defaults.synchronize()
        }
        NativeLogger.log("[AppGroup] Bloated plist deleted successfully.")
      }
    }
  }

  private func setupNotificationChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.emberaudio.ember/notifications",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { (call, result) in
      if call.method == "showNotification" {
        guard let args = call.arguments as? [String: Any] else {
          result(false)
          return
        }
        let title = (args["title"] as? String) ?? ""
        let body = (args["body"] as? String) ?? ""
        let imagePath = args["imagePath"] as? String

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        if let imagePath = imagePath, FileManager.default.fileExists(atPath: imagePath) {
          let fileUrl = URL(fileURLWithPath: imagePath)
          if let attachment = try? UNNotificationAttachment(
            identifier: "rss_ep_\(UUID().uuidString)",
            url: fileUrl,
            options: nil
          ) {
            content.attachments = [attachment]
          }
        }

        let request = UNNotificationRequest(
          identifier: UUID().uuidString,
          content: content,
          trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
          result(error == nil)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func setupDownloadActivityChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.emberaudio.ember/download_activity",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { (call, result) in
      #if canImport(ActivityKit)
      if #available(iOS 16.1, *) {
        switch call.method {
        case "start", "update":
          guard let args = call.arguments as? [String: Any],
                let id = args["id"] as? String,
                let title = args["title"] as? String,
                let progress = args["progress"] as? Double else {
            result(false)
            return
          }
          let status = (args["status"] as? String) ?? "Downloading"

          if let existing = Activity<DownloadActivityAttributes>.activities.first(where: {
            $0.attributes.downloadId == id ||
            id.hasPrefix($0.attributes.downloadId) ||
            $0.attributes.downloadId.hasPrefix(id)
          }) {
            let contentState = DownloadActivityAttributes.ContentState(
              title: title,
              progress: progress,
              status: status
            )
            _Concurrency.Task {
              if #available(iOS 16.2, *) {
                await existing.update(ActivityContent(state: contentState, staleDate: nil))
              } else {
                await existing.update(using: contentState)
              }
              result(true)
            }
            return
          }

          guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            result(false)
            return
          }

          let attributes = DownloadActivityAttributes(downloadId: id)
          let contentState = DownloadActivityAttributes.ContentState(
            title: title,
            progress: progress,
            status: status
          )

          do {
            if #available(iOS 16.2, *) {
              _ = try Activity<DownloadActivityAttributes>.request(
                attributes: attributes,
                content: ActivityContent(state: contentState, staleDate: nil)
              )
            } else {
              _ = try Activity<DownloadActivityAttributes>.request(
                attributes: attributes,
                contentState: contentState
              )
            }
            result(true)
          } catch {
            NativeLogger.log("[DownloadActivity] Failed to start Live Activity: \(error)")
            result(false)
          }

        case "stop":
          let targetId = (call.arguments as? [String: Any])?["id"] as? String
          _Concurrency.Task {
            for activity in Activity<DownloadActivityAttributes>.activities {
              if targetId == nil ||
                 activity.attributes.downloadId == targetId ||
                 (targetId != nil && targetId!.hasPrefix(activity.attributes.downloadId)) ||
                 (targetId != nil && activity.attributes.downloadId.hasPrefix(targetId!)) {
                if #available(iOS 16.2, *) {
                  await activity.end(nil, dismissalPolicy: .immediate)
                } else {
                  await activity.end(using: nil, dismissalPolicy: .immediate)
                }
              }
            }
            result(true)
          }

        default:
          result(FlutterMethodNotImplemented)
        }
        return
      }
      #endif
      result(FlutterMethodNotImplemented)
    }
  }

  private func setupKeepAliveChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.emberaudio.ember/keep_alive",
      binaryMessenger: messenger
    )
    self.keepAliveChannel = channel
    channel.setMethodCallHandler { [weak self] (call, result) in
      guard let self = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "beginBackgroundTask":
        self.beginBackgroundDownloadTask()
        result(true)
      case "endBackgroundTask":
        self.endBackgroundDownloadTask()
        result(true)
      case "setKeepScreenOn":
        let enabled = (call.arguments as? Bool) ?? false
        DispatchQueue.main.async {
          UIApplication.shared.isIdleTimerDisabled = enabled
        }
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func setupStorageChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.emberaudio.ember/storage",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { (call, result) in
      guard call.method == "getAvailableSpaceBytes" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let pathArg = (call.arguments as? [String: Any])?["path"] as? String
      var targetURL = URL(
        fileURLWithPath: (pathArg?.isEmpty == false) ? pathArg! : NSHomeDirectory()
      )
      // Walk up to the nearest existing ancestor so volume resource queries succeed
      // even before download subdirectories are created.
      while !FileManager.default.fileExists(atPath: targetURL.path) {
        let parent = targetURL.deletingLastPathComponent()
        if parent.path == targetURL.path {
          targetURL = URL(fileURLWithPath: NSHomeDirectory())
          break
        }
        targetURL = parent
      }

      if let values = try? targetURL.resourceValues(forKeys: [
        .volumeAvailableCapacityForImportantUsageKey,
        .volumeAvailableCapacityKey
      ]) {
        if let importantCapacity = values.volumeAvailableCapacityForImportantUsage {
          result(NSNumber(value: importantCapacity))
          return
        }
        if let capacity = values.volumeAvailableCapacity {
          result(NSNumber(value: Int64(capacity)))
          return
        }
      }

      if let attrs = try? FileManager.default.attributesOfFileSystem(forPath: targetURL.path),
         let freeSize = attrs[.systemFreeSize] as? NSNumber {
        result(freeSize)
        return
      }
      result(nil)
    }
  }

  private func beginBackgroundDownloadTask() {
    guard backgroundTaskIdentifier == .invalid else { return }
    backgroundTaskIdentifier = UIApplication.shared.beginBackgroundTask(withName: "EmberDownloadQueue") { [weak self] in
      self?.endBackgroundDownloadTask()
    }
    NativeLogger.log("[AppDelegate] Started background download task: \(backgroundTaskIdentifier.rawValue)")
  }

  private func endBackgroundDownloadTask() {
    guard backgroundTaskIdentifier != .invalid else { return }
    NativeLogger.log("[AppDelegate] Ending background download task: \(backgroundTaskIdentifier.rawValue)")
    UIApplication.shared.endBackgroundTask(backgroundTaskIdentifier)
    backgroundTaskIdentifier = .invalid
  }

  private func setupNativeBackgroundDownloaderHooks() {
    #if canImport(background_downloader) && canImport(ActivityKit)
    if #available(iOS 16.1, *) {
      BDPlugin.onNativeTaskProgressChange = { [weak self] task, progress in
        self?.handleNativeDownloadProgress(task: task, progress: progress)
      }
      BDPlugin.onNativeTaskStatusChange = { [weak self] task, statusUpdate in
        self?.handleNativeDownloadStatus(task: task, statusUpdate: statusUpdate)
      }
    }
    #endif
  }

  #if canImport(background_downloader) && canImport(ActivityKit)
  @available(iOS 16.1, *)
  private func handleNativeDownloadProgress(task: background_downloader.Task, progress: Double) {
    let clampedProgress = max(0.0, min(1.0, progress))
    let percent = Int(clampedProgress * 100)
    let title = task.displayName.isEmpty ? "Downloading" : task.displayName
    let status = "\(percent)% · Downloading"

    for activity in Activity<DownloadActivityAttributes>.activities {
      if activity.attributes.downloadId == task.taskId ||
         task.taskId.hasPrefix(activity.attributes.downloadId) ||
         activity.attributes.downloadId.hasPrefix(task.taskId) ||
         Activity<DownloadActivityAttributes>.activities.count == 1 {
        let contentState = DownloadActivityAttributes.ContentState(
          title: title,
          progress: clampedProgress,
          status: status
        )
        _Concurrency.Task {
          if #available(iOS 16.2, *) {
            await activity.update(ActivityContent(state: contentState, staleDate: nil))
          } else {
            await activity.update(using: contentState)
          }
        }
        return
      }
    }
  }

  @available(iOS 16.1, *)
  private func handleNativeDownloadStatus(task: background_downloader.Task, statusUpdate: TaskStatusUpdate) {
    if statusUpdate.taskStatus == .complete ||
       statusUpdate.taskStatus == .failed ||
       statusUpdate.taskStatus == .canceled {
      _Concurrency.Task {
        for activity in Activity<DownloadActivityAttributes>.activities {
          if activity.attributes.downloadId == task.taskId ||
             task.taskId.hasPrefix(activity.attributes.downloadId) ||
             activity.attributes.downloadId.hasPrefix(task.taskId) ||
             Activity<DownloadActivityAttributes>.activities.count == 1 {
            if #available(iOS 16.2, *) {
              await activity.end(nil, dismissalPolicy: .immediate)
            } else {
              await activity.end(using: nil, dismissalPolicy: .immediate)
            }
          }
        }
      }
    }
  }
  #endif

  private func setupAudioRoutingChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.emberaudio.ember/audio_routing",
      binaryMessenger: messenger
    )
    self.audioRoutingChannel = channel

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAudioRouteChange(_:)),
      name: AVAudioSession.routeChangeNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAudioRouteChange(_:)),
      name: UIApplication.didBecomeActiveNotification,
      object: nil
    )

    channel.setMethodCallHandler { [weak self] (call, result) in
      guard let self = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "getCurrentRoute":
        result(self.getCurrentRouteDictionary())
      case "showRoutePicker":
        DispatchQueue.main.async {
          if #available(iOS 11.0, *) {
            let routePicker = AVRoutePickerView()
            for subview in routePicker.subviews {
              if let button = subview as? UIButton {
                button.sendActions(for: .touchUpInside)
                result(true)
                return
              }
            }
          }
          // Fallback to MPVolumeView wireless route button
          let volumeView = MPVolumeView()
          for subview in volumeView.subviews {
            if let button = subview as? UIButton {
              button.sendActions(for: .touchUpInside)
              result(true)
              return
            }
          }
          result(false)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  @objc private func handleAudioRouteChange(_ notification: Notification) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let channel = self.audioRoutingChannel else { return }
      var routeDict = self.getCurrentRouteDictionary()
      if let reasonValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
         let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) {
        if reason == .oldDeviceUnavailable {
          routeDict["oldDeviceUnavailable"] = true
        }
      }
      channel.invokeMethod("onRouteChanged", arguments: routeDict)
    }
  }

  private func getCurrentRouteDictionary() -> [String: Any] {
    let session = AVAudioSession.sharedInstance()
    let outputs = session.currentRoute.outputs

    // Prioritize wireless or automotive outputs if multiple outputs are reported during transition
    let selectedOutput = outputs.first(where: {
      $0.portType == .airPlay ||
      $0.portType == .bluetoothA2DP ||
      $0.portType == .bluetoothHFP ||
      $0.portType == .bluetoothLE ||
      $0.portType == .carAudio
    }) ?? outputs.first

    guard let output = selectedOutput else {
      return [
        "name": "Speaker",
        "type": "speaker",
        "isWireless": false
      ]
    }

    let portType = output.portType
    let name = output.portName
    let typeString: String
    let isWireless: Bool

    switch portType {
    case .airPlay:
      typeString = "airPlay"
      isWireless = true
    case .bluetoothA2DP, .bluetoothHFP, .bluetoothLE:
      typeString = "bluetooth"
      isWireless = true
    case .carAudio:
      typeString = "carPlay"
      isWireless = true
    case .headphones, .lineOut:
      typeString = "wired"
      isWireless = false
    case .builtInSpeaker, .builtInReceiver:
      typeString = "speaker"
      isWireless = false
    default:
      typeString = "other"
      isWireless = false
    }

    return [
      "name": name,
      "type": typeString,
      "isWireless": isWireless
    ]
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  override func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
  ) -> Bool {
    if #available(iOS 12.0, *), let intent = userActivity.interaction?.intent as? INPlayMediaIntent {
      let mediaSearch = intent.mediaSearch
      let query = mediaSearch?.mediaName ?? intent.mediaContainer?.title ?? ""
      let artist = mediaSearch?.artistName ?? ""
      let album = mediaSearch?.albumName ?? ""
      let playlist = (mediaSearch?.mediaType == .playlist ? mediaSearch?.mediaName : nil) ?? intent.mediaContainer?.title ?? ""
      let mediaType = mediaSearch?.mediaType != nil ? "\(mediaSearch!.mediaType.rawValue)" : ""

      let args: [String: String] = [
        "query": query,
        "mediaType": mediaType,
        "artist": artist,
        "album": album,
        "playlist": playlist,
        "title": query
      ]

      if assistantChannel == nil {
        assistantChannel = FlutterMethodChannel(
          name: "com.emberaudio.ember/assistant",
          binaryMessenger: flutterEngine.binaryMessenger
        )
      }

      assistantChannel?.invokeMethod("playFromSearch", arguments: args)
      return true
    }
    return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
  }

  @available(iOS 10.0, *)
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .list, .sound, .badge])
    } else {
      completionHandler([.alert, .sound, .badge])
    }
  }
}

