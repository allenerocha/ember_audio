// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Foundation
import FirebaseCore
import FirebaseCrashlytics

/// Native logging and diagnostic utility for Ember Audio.
///
/// Dispatches breadcrumb logs, custom attributes, and non-fatal errors to Firebase Crashlytics
/// so that native events and crash sequences are properly captured in Firebase Console.
///
/// In DEBUG mode, messages are also mirrored to system console via `NSLog`.
enum NativeLogger {

  /// Checks if Firebase has been initialized natively before invoking Crashlytics methods.
  private static var isFirebaseConfigured: Bool {
    return FirebaseApp.app() != nil
  }

  /// Records a breadcrumb log message in Firebase Crashlytics.
  ///
  /// - Purpose: Captures chronological trail of native events leading up to any fatal or non-fatal crash.
  /// - Parameters:
  ///   - message: Human-readable diagnostic message.
  /// - Side Effects:
  ///   - Writes to Crashlytics internal breadcrumb ring buffer.
  ///   - Prints to Xcode/Console in DEBUG builds.
  static func log(_ message: String) {
    #if DEBUG
    NSLog("%@", message)
    #endif

    guard isFirebaseConfigured else { return }
    Crashlytics.crashlytics().log(message)
  }

  /// Records a non-fatal native Error in Firebase Crashlytics with optional userInfo context.
  ///
  /// - Purpose: Reports non-fatal native errors and exceptions for remote monitoring.
  /// - Parameters:
  ///   - error: Swift `Error` or `NSError` to record.
  ///   - userInfo: Optional dictionary of string key-value pairs providing context.
  /// - Side Effects:
  ///   - Submits error report to Firebase Crashlytics.
  static func record(error: Error, userInfo: [String: Any]? = nil) {
    #if DEBUG
    NSLog("[NativeLogger ERROR] %@: %@", error.localizedDescription, String(describing: userInfo))
    #endif

    guard isFirebaseConfigured else { return }

    if let userInfo = userInfo {
      for (key, value) in userInfo {
        Crashlytics.crashlytics().setCustomValue(value, forKey: key)
      }
    }
    Crashlytics.crashlytics().record(error: error)
  }

  /// Sets a custom key-value pair in Firebase Crashlytics to associate with future crash reports.
  ///
  /// - Purpose: Attaches state properties (such as playback state or screen name) to crash sessions.
  /// - Parameters:
  ///   - value: Any supported value (String, Int, Float, Bool).
  ///   - key: Identification key for Crashlytics.
  /// - Side Effects: Updates Crashlytics session metadata.
  static func setCustomValue(_ value: Any, forKey key: String) {
    guard isFirebaseConfigured else { return }
    Crashlytics.crashlytics().setCustomValue(value, forKey: key)
  }

  /// Sets the user identifier in Firebase Crashlytics.
  ///
  /// - Parameters:
  ///   - userID: Unique user or device identifier.
  /// - Side Effects: Updates Crashlytics session user ID.
  static func setUserID(_ userID: String) {
    guard isFirebaseConfigured else { return }
    Crashlytics.crashlytics().setUserID(userID)
  }
}
