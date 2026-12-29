// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Foundation
import CarPlay
import Speech
import AVFoundation

/// Controller responsible for managing hands-free voice command capture and execution
/// in CarPlay using Apple's CPVoiceControlTemplate and the Speech framework.
///
/// **Inputs**:
/// - CPInterfaceController for presenting modal CarPlay templates.
/// - Spoken user audio from the in-car or connected iOS microphone.
///
/// **Outputs**:
/// - Transcribed search queries dispatched to CarPlayChannelHandler / Flutter.
/// - Dynamic visual feedback on CarPlay display (listening, processing, not found, error).
/// - Spoken audio responses synthesized through car speakers via AVSpeechSynthesizer.
///
/// **Side Effects**:
/// - Configures AVAudioSession with .playAndRecord or .voicePrompt with audio ducking.
/// - Modally presents and dismisses CPVoiceControlTemplate.
@available(iOS 14.0, *)
class CarPlayVoiceController: NSObject, AVSpeechSynthesizerDelegate {
  static let shared = CarPlayVoiceController()

  private weak var interfaceController: CPInterfaceController?
  private var voiceTemplate: CPVoiceControlTemplate?
  private var speechRecognizer: SFSpeechRecognizer?
  private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
  private var recognitionTask: SFSpeechRecognitionTask?
  private let audioEngine = AVAudioEngine()

  private var silenceTimer: Timer?
  private var timeoutTimer: Timer?
  private var isListening: Bool = false
  private var recognizedText: String = ""
  private var localizedStrings: [String: String] = [:]
  private let speechSynthesizer = AVSpeechSynthesizer()
  private var speechCompletion: (() -> Void)?
  private var cachedPulsingListeningImage: UIImage?

  private override init() {
    super.init()
    speechRecognizer = SFSpeechRecognizer(locale: Locale.current) ?? SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    speechSynthesizer.delegate = self
  }

  /// Invalidates the cached pulsing listening animation image to allow theme or scale refresh.
  func invalidateImageCache() {
    cachedPulsingListeningImage = nil
  }

  /// Updates localized string table used for voice control prompts.
  func updateLocalizedStrings(_ strings: [String: String]) {
    self.localizedStrings = strings
  }

  private func localizedString(_ key: String, fallback: String) -> String {
    return localizedStrings[key] ?? fallback
  }

  /// Initiates the voice command interaction in CarPlay.
  func startVoiceControl(interfaceController: CPInterfaceController) {
    NativeLogger.log("[CarPlayVoice] startVoiceControl requested")
    // Immediately pause music playback when voice mic is initiated
    CarPlayChannelHandler.shared.pausePlayback()

    if speechSynthesizer.isSpeaking {
      speechSynthesizer.stopSpeaking(at: .immediate)
    }
    speechCompletion = nil

    guard !isListening else { return }
    self.interfaceController = interfaceController
    self.recognizedText = ""

    // Verify speech recognition authorization
    checkPermissions { [weak self] authorized in
      DispatchQueue.main.async {
        guard let self = self else { return }
        if authorized {
          self.presentVoiceTemplateAndListen()
        } else {
          self.presentPermissionDeniedTemplate()
        }
      }
    }
  }

  /// Checks both Speech Recognition and Microphone permissions.
  private func checkPermissions(completion: @escaping (Bool) -> Void) {
    let speechStatus = SFSpeechRecognizer.authorizationStatus()
    let audioStatus = AVAudioSession.sharedInstance().recordPermission

    if speechStatus == .authorized && audioStatus == .granted {
      completion(true)
      return
    }

    if speechStatus == .notDetermined {
      SFSpeechRecognizer.requestAuthorization { status in
        if status == .authorized {
          AVAudioSession.sharedInstance().requestRecordPermission { granted in
            completion(granted)
          }
        } else {
          completion(false)
        }
      }
      return
    }

    if audioStatus == .undetermined {
      AVAudioSession.sharedInstance().requestRecordPermission { granted in
        completion(granted && speechStatus == .authorized)
      }
      return
    }

    completion(false)
  }

  /// Builds and presents the CPVoiceControlTemplate modally, then activates audio capture.
  private func presentVoiceTemplateAndListen() {
    let listeningPrompts = [
      localizedString("voiceListeningPrompt", fallback: "Listening... Say a track, album, artist, or playlist"),
      localizedString("voiceListening", fallback: "Listening..."),
      "Listening..."
    ]
    let listeningImage = getPulsingListeningImage()
    let listeningState = CPVoiceControlState(
      identifier: "listening",
      titleVariants: listeningPrompts,
      image: listeningImage,
      repeats: true
    )

    let processingPrompts = [
      localizedString("voiceProcessing", fallback: "Searching..."),
      "Searching..."
    ]
    let processingImage = UIImage(systemName: "magnifyingglass") ?? UIImage()
    let processingState = CPVoiceControlState(
      identifier: "processing",
      titleVariants: processingPrompts,
      image: processingImage,
      repeats: true
    )

    let notFoundPrompts = [
      localizedString("voiceNoMatches", fallback: "No matches found"),
      "No matches found"
    ]
    let notFoundImage = UIImage(systemName: "exclamationmark.circle") ?? UIImage()
    let notFoundState = CPVoiceControlState(
      identifier: "notFound",
      titleVariants: notFoundPrompts,
      image: notFoundImage,
      repeats: false
    )

    let errorPrompts = [
      localizedString("voiceError", fallback: "Voice command failed"),
      "Voice command failed"
    ]
    let errorImage = UIImage(systemName: "xmark.circle") ?? UIImage()
    let errorState = CPVoiceControlState(
      identifier: "error",
      titleVariants: errorPrompts,
      image: errorImage,
      repeats: false
    )

    let template = CPVoiceControlTemplate(voiceControlStates: [
      listeningState,
      processingState,
      notFoundState,
      errorState
    ])

    self.voiceTemplate = template

    guard let controller = interfaceController else { return }
    controller.presentTemplate(template, animated: true) { [weak self] success, _ in
      guard let self = self, success else { return }
      self.startAudioRecording()
    }
  }

  /// Displays permission denied feedback before auto-dismissing.
  private func presentPermissionDeniedTemplate() {
    let deniedPrompts = [
      localizedString("voicePermissionDenied", fallback: "Microphone or Speech Recognition permission required"),
      "Permission required"
    ]
    let deniedState = CPVoiceControlState(
      identifier: "error",
      titleVariants: deniedPrompts,
      image: UIImage(systemName: "mic.slash.fill"),
      repeats: false
    )

    let template = CPVoiceControlTemplate(voiceControlStates: [deniedState])
    self.voiceTemplate = template

    guard let controller = interfaceController else { return }
    controller.presentTemplate(template, animated: true) { [weak self] success, _ in
      guard let self = self, success else { return }
      self.speak(self.localizedString("voicePermissionDenied", fallback: "Microphone or Speech Recognition permission required")) { [weak self] in
        self?.dismissTemplate()
      }
    }
  }

  /// Starts AVAudioEngine and SFSpeechAudioBufferRecognitionRequest.
  private func startAudioRecording() {
    guard !isListening else { return }
    isListening = true
    recognizedText = ""

    // Configure AVAudioSession for speech recording (music is already paused)
    let audioSession = AVAudioSession.sharedInstance()
    do {
      try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetoothHFP])
      try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    } catch {
      NativeLogger.record(error: error, userInfo: ["context": "CarPlayVoiceController.startAudioRecording.audioSession"])
      handleError("Failed to configure audio session")
      return
    }

    recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
    guard let recognitionRequest = recognitionRequest else {
      handleError("Unable to create recognition request")
      return
    }
    recognitionRequest.shouldReportPartialResults = true

    let inputNode = audioEngine.inputNode
    let recordingFormat = inputNode.outputFormat(forBus: 0)

    guard recordingFormat.sampleRate > 0 && recordingFormat.channelCount > 0 else {
      handleError("Invalid audio hardware format")
      return
    }

    inputNode.removeTap(onBus: 0)
    inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
      recognitionRequest.append(buffer)
    }

    audioEngine.prepare()
    do {
      try audioEngine.start()
    } catch {
      NativeLogger.record(error: error, userInfo: ["context": "CarPlayVoiceController.startAudioRecording.audioEngine"])
      handleError("Failed to start audio engine")
      return
    }

    // Set maximum timeout timer (6 seconds of listening without final speech)
    timeoutTimer?.invalidate()
    timeoutTimer = Timer.scheduledTimer(withTimeInterval: 6.0, repeats: false) { [weak self] _ in
      self?.finishListening()
    }

    let recognizer = speechRecognizer ?? SFSpeechRecognizer(locale: Locale.current)
    recognitionTask = recognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
      guard let self = self else { return }

      if let result = result {
        self.recognizedText = result.bestTranscription.formattedString

        // Reset silence timer on every new transcription chunk (1.5 seconds of silence concludes command)
        self.silenceTimer?.invalidate()
        self.silenceTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
          self?.finishListening()
        }

        if result.isFinal {
          self.finishListening()
        }
      }

      if error != nil && self.isListening {
        self.finishListening()
      }
    }
  }

  /// Stops audio capture and executes media search if text was transcribed.
  private func finishListening() {
    guard isListening else { return }
    isListening = false

    silenceTimer?.invalidate()
    silenceTimer = nil
    timeoutTimer?.invalidate()
    timeoutTimer = nil

    // Tear down recording
    audioEngine.inputNode.removeTap(onBus: 0)
    audioEngine.stop()
    recognitionRequest?.endAudio()
    recognitionRequest = nil
    recognitionTask?.cancel()
    recognitionTask = nil

    // Switch the session away from .playAndRecord, but do NOT deactivate it here.
    // Calling setActive(false, notifyOthersOnDeactivation) at this point would fire an
    // interruption-ended event to other audio clients (including the Flutter player),
    // causing music to resume and cut off any upcoming TTS utterance.
    // speak() will reconfigure the session to .voicePrompt immediately after this.
    let audioSession = AVAudioSession.sharedInstance()
    try? audioSession.setCategory(.playback, mode: .default, options: [])

    let query = recognizedText.trimmingCharacters(in: .whitespacesAndNewlines)

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      if query.isEmpty {
        self.voiceTemplate?.activateVoiceControlState(withIdentifier: "notFound")
        self.speak(self.localizedString("voiceNoMatches", fallback: "No matches found")) { [weak self] in
          self?.dismissTemplate()
        }
        return
      }

      // Switch to processing state
      self.voiceTemplate?.activateVoiceControlState(withIdentifier: "processing")

      // Dispatch to Flutter
      CarPlayChannelHandler.shared.playFromVoiceSearch(query: query) { [weak self] success in
        DispatchQueue.main.async {
          guard let self = self else { return }
          if success {
            let playPrefix = self.localizedString("voicePlayingResult", fallback: "Playing")
            let cleanPrefix = playPrefix.replacingOccurrences(of: "...", with: "").trimmingCharacters(in: .whitespaces)
            self.speak("\(cleanPrefix) \(query)")
            // Dismiss the voice control template immediately and navigate straight to Now Playing
            self.dismissTemplate {
              CarPlaySceneDelegate.shared?.pushNowPlayingTemplate(animated: true)
            }
          } else {
            self.voiceTemplate?.activateVoiceControlState(withIdentifier: "notFound")
            self.speak(self.localizedString("voiceNoMatches", fallback: "No matches found")) { [weak self] in
              self?.dismissTemplate()
            }
          }
        }
      }
    }
  }

  /// Handles errors during audio setup or transcription.
  private func handleError(_ message: String) {
    NativeLogger.log("[CarPlayVoice] handleError: \(message)")
    isListening = false
    silenceTimer?.invalidate()
    timeoutTimer?.invalidate()
    if audioEngine.isRunning {
      audioEngine.inputNode.removeTap(onBus: 0)
      audioEngine.stop()
    }
    recognitionRequest?.endAudio()
    recognitionRequest = nil
    recognitionTask?.cancel()
    recognitionTask = nil
    // Same as finishListening(): avoid notifyOthersOnDeactivation before speak() runs.
    let audioSession = AVAudioSession.sharedInstance()
    try? audioSession.setCategory(.playback, mode: .default, options: [])

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.voiceTemplate?.activateVoiceControlState(withIdentifier: "error")
      self.speak(self.localizedString("voiceError", fallback: "Voice command failed")) { [weak self] in
        self?.dismissTemplate()
      }
    }
  }

  /// Cancels voice control immediately if dismissed by the user.
  func cancelVoiceControl() {
    NativeLogger.log("[CarPlayVoice] cancelVoiceControl invoked")
    if speechSynthesizer.isSpeaking {
      speechSynthesizer.stopSpeaking(at: .immediate)
    }
    speechCompletion = nil

    guard isListening else { return }
    isListening = false
    silenceTimer?.invalidate()
    timeoutTimer?.invalidate()
    if audioEngine.isRunning {
      audioEngine.inputNode.removeTap(onBus: 0)
      audioEngine.stop()
    }
    recognitionRequest?.endAudio()
    recognitionRequest = nil
    recognitionTask?.cancel()
    recognitionTask = nil
    let audioSession = AVAudioSession.sharedInstance()
    try? audioSession.setCategory(.playback, mode: .default, options: [])
    try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
    voiceTemplate = nil
  }

  /// Helper to dismiss the presented CPVoiceControlTemplate.
  ///
  /// **Inputs**:
  /// - `completion`: Optional closure executed when template dismissal finishes.
  ///
  /// **Outputs**: None.
  ///
  /// **Side Effects**:
  /// - Clears voiceTemplate and interfaceController references upon dismissal.
  private func dismissTemplate(completion: (() -> Void)? = nil) {
    guard let controller = interfaceController else {
      self.voiceTemplate = nil
      completion?()
      return
    }
    controller.dismissTemplate(animated: true) { [weak self] _, _ in
      self?.voiceTemplate = nil
      self?.interfaceController = nil
      completion?()
    }
  }

  // MARK: - Text-to-Speech Synthesis

  /// Speaks a given text string through the car audio system with audio ducking.
  ///
  /// **Inputs**:
  /// - `text`: Spoken feedback string to synthesize.
  /// - `completion`: Optional closure executed when speech playback concludes.
  ///
  /// **Outputs**: None.
  ///
  /// **Side Effects**:
  /// - Configures AVAudioSession with .voicePrompt and .duckOthers.
  /// - Emits spoken audio via vehicle output route.
  private func speak(_ text: String, completion: (() -> Void)? = nil) {
    if speechSynthesizer.isSpeaking {
      speechSynthesizer.stopSpeaking(at: .immediate)
    }
    self.speechCompletion = completion

    let audioSession = AVAudioSession.sharedInstance()
    try? audioSession.setCategory(.playback, mode: .voicePrompt, options: [.duckOthers])
    try? audioSession.setActive(true)

    let utterance = AVSpeechUtterance(string: text)
    let lang = Locale.preferredLanguages.first ?? "en-US"
    utterance.voice = AVSpeechSynthesisVoice(language: lang)
    utterance.rate = AVSpeechUtteranceDefaultSpeechRate

    speechSynthesizer.speak(utterance)

    // Safety timeout in case synthesizer delegate does not trigger
    let safetyTimeout = max(2.5, Double(text.count) * 0.1)
    DispatchQueue.main.asyncAfter(deadline: .now() + safetyTimeout) { [weak self] in
      guard let self = self, self.speechCompletion != nil else { return }
      let comp = self.speechCompletion
      self.speechCompletion = nil
      self.restoreAudioSessionAfterSpeech()
      comp?()
    }
  }

  /// Restores AVAudioSession category back to standard media playback after speech synthesis.
  private func restoreAudioSessionAfterSpeech() {
    let audioSession = AVAudioSession.sharedInstance()
    try? audioSession.setCategory(.playback, mode: .default, options: [])
    try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)
  }

  // MARK: - AVSpeechSynthesizerDelegate

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      let completion = self.speechCompletion
      self.speechCompletion = nil
      self.restoreAudioSessionAfterSpeech()
      completion?()
    }
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      let completion = self.speechCompletion
      self.speechCompletion = nil
      self.restoreAudioSessionAfterSpeech()
      completion?()
    }
  }

  // MARK: - Pulse Animation Generator

  /// Retrieves or lazily creates the animated pulsing listening image for voice capture feedback.
  ///
  /// **Inputs**: None.
  ///
  /// **Outputs**:
  /// - An animated `UIImage` configured to loop over pulse animation frames.
  ///
  /// **Side Effects**:
  /// - Populates `cachedPulsingListeningImage`.
  private func getPulsingListeningImage() -> UIImage {
    if let cached = cachedPulsingListeningImage {
      return cached
    }
    let image = createPulsingListeningImage()
    cachedPulsingListeningImage = image
    return image
  }

  /// Generates a multi-frame animated UIImage showing expanding pulse rings around the microphone.
  ///
  /// **Inputs**: None.
  ///
  /// **Outputs**:
  /// - An animated `UIImage` cycling through 16 pulse frames over 1.2 seconds, or fallback static icon.
  ///
  /// **Side Effects**: None.
  private func createPulsingListeningImage() -> UIImage {
    let frameCount = 16
    let size = CGSize(width: 100, height: 100)
    let center = CGPoint(x: 50, y: 50)
    let accentColor = CarPlaySceneDelegate.shared?.themeColor ?? UIColor(red: 1.0, green: 0.43, blue: 0.22, alpha: 1.0)
    let format = UIGraphicsImageRendererFormat.default()
    format.scale = 2.0
    let renderer = UIGraphicsImageRenderer(size: size, format: format)

    var frames: [UIImage] = []
    let micConfig = UIImage.SymbolConfiguration(pointSize: 26, weight: .semibold)
    let micImage = UIImage(systemName: "mic.fill", withConfiguration: micConfig)?
      .withTintColor(.white, renderingMode: .alwaysOriginal)

    for i in 0..<frameCount {
      let progress = CGFloat(i) / CGFloat(frameCount)
      let frame = renderer.image { ctx in
        let cgContext = ctx.cgContext

        // 1. First expanding pulse ring
        let phase1 = progress
        let radius1 = 22.0 + phase1 * 23.0
        let alpha1 = (1.0 - phase1) * 0.7
        cgContext.setStrokeColor(accentColor.withAlphaComponent(alpha1).cgColor)
        cgContext.setLineWidth(max(1.0, 2.5 - phase1 * 1.5))
        cgContext.strokeEllipse(in: CGRect(x: center.x - radius1, y: center.y - radius1, width: radius1 * 2, height: radius1 * 2))

        // 2. Second offset expanding pulse ring (half-cycle offset for continuous wave)
        let phase2 = (progress + 0.5).truncatingRemainder(dividingBy: 1.0)
        let radius2 = 22.0 + phase2 * 23.0
        let alpha2 = (1.0 - phase2) * 0.7
        cgContext.setStrokeColor(accentColor.withAlphaComponent(alpha2).cgColor)
        cgContext.setLineWidth(max(1.0, 2.5 - phase2 * 1.5))
        cgContext.strokeEllipse(in: CGRect(x: center.x - radius2, y: center.y - radius2, width: radius2 * 2, height: radius2 * 2))

        // 3. Central glowing circular background disc that breathes
        let breath = (sin(progress * 2.0 * .pi) + 1.0) / 2.0
        let coreRadius: CGFloat = 20.0 + breath * 2.5
        cgContext.setFillColor(accentColor.withAlphaComponent(0.35 + breath * 0.25).cgColor)
        cgContext.fillEllipse(in: CGRect(x: center.x - coreRadius, y: center.y - coreRadius, width: coreRadius * 2, height: coreRadius * 2))

        // 4. Subtle inner ring border around core disc
        cgContext.setStrokeColor(accentColor.withAlphaComponent(0.85).cgColor)
        cgContext.setLineWidth(1.5)
        cgContext.strokeEllipse(in: CGRect(x: center.x - coreRadius, y: center.y - coreRadius, width: coreRadius * 2, height: coreRadius * 2))

        // 5. Centered microphone symbol
        if let mic = micImage {
          let micRect = CGRect(
            x: center.x - mic.size.width / 2.0,
            y: center.y - mic.size.height / 2.0,
            width: mic.size.width,
            height: mic.size.height
          )
          mic.draw(in: micRect)
        }
      }
      frames.append(frame)
    }

    return UIImage.animatedImage(with: frames, duration: 1.2) ?? UIImage(systemName: "mic.fill") ?? UIImage()
  }
}
