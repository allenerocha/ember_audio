# Ember Audio 🎵


> **Repository Archived & Moved**: This repository (`https://github.com/allenerocha/ember_audio`) has been archived and is no longer actively maintained here. Active development, issues, pull requests, and releases have moved to the official Morning Light Development LLC organization repository: **[https://github.com/Morning-Light-Development-LLC/ember_audio](https://github.com/Morning-Light-Development-LLC/ember_audio)**.

An offline-first, high-performance music and podcast player built with Flutter for iOS, Android, Apple Watch, and Wear OS. Ember combines local playback, remote server integrations (SFTP, Navidrome/Subsonic, Plex), podcast RSS feed subscriptions, Last.fm and ListenBrainz scrobbling, peer-to-peer collaborative playlists (Mixtape), mood-based playlists, a 10-band graphic equalizer, custom dynamic themes (Material 3 & Apple Liquid Glass), home screen widgets and iOS Live Activities, synchronized lyrics editing, native Apple CarPlay / Android Auto support, and ITU-R BS.1770 loudness normalization into a unified, privacy-focused experience.

---

## 🌟 Key Features & Capabilities

### 🎶 Audio Playback Engine & DSP
- **Broad Format Support**: Seamlessly plays audio files including **FLAC, ALAC, M4A (including AAC), MP3, WAV, and OGG**.
- **10-Band Graphic Equalizer**: ISO 10-band equalizer (32 Hz–16 kHz, ±12 dB) with bass/treble boost, built-in presets (Flat, Acoustic, Bass Booster/Reducer, Classical, Electronic, Hip-Hop, Pop, Rock, Vocal Boost), and custom profiles applied via MPV audio filters (`AudioEqualizerService`).
- **Real-Time Audio Visualizers**: Four responsive visualizer styles rendered during playback:
  1. Vertical frequency spectrum bars
  2. Dynamic waveform oscilloscope
  3. Circular radial frequency waves
  4. Album art frequency bars (`VisualizerStyle.albumArtBars`)
- **Fast FFT & PCM Decoding**: Hardware-accelerated decoding with WAV fast-paths, PCM analysis with `fftea`, and local cached stream analysis.
- **Playback Power-Saving Lifecycle**: Automatically pauses UI-only FFT calculation when the app is backgrounded to maximize battery life (`PlaybackPowerMode`).
- **Loudness Normalization & ReplayGain**: ITU-R BS.1770 / EBU R128 integrated loudness normalization with customizable target presets:
  - **Quiet** (-19 LUFS): Maximum dynamic range, ideal for classical or quiet environments.
  - **Normal** (-14 LUFS): Balanced standard loudness.
  - **Loud** (-11 LUFS): Higher perceived volume with peak limiting to prevent digital clipping.
  - Automatic fallback to embedded ID3 ReplayGain tags.
- **Sleep Timer**: Countdown duration and "End of Track" stop modes with optional 30-second smooth volume fade-out (`SleepTimerState`).
- **Audio Output Routing**: Live audio route monitoring, system wireless output selector dialogs, and external device disconnect handling (`AudioRoutingService`).
- **Playback Session Continuity**: Automatically preserves and restores active track, queue order, position, repeat mode (Off, All, One), and shuffle state across app terminations (`PlaybackSessionStore`).
- **Synchronized Lyrics & Waveform Editor**: Interactive waveform analyzer for editing embedded or external synced lyrics (`.lrc` files) with tap-to-timestamp tools and system share target support (`share_handler`).

### 📁 Offline-First Library, Playlists & Metadata
- **Drift SQLite Engine & FTS5 Search**: Single source of truth local database with SQLite FTS5 (`unicode61`) full-text search, instant filtering, and reactive UI streams (`LibraryFts`).
- **Mood Playlists**: On-device audio mood scoring and automatic mood playlist generation (`MoodPlaylistService`, `AudioMoodAnalyzer`).
- **Playlist Import & Export**: Parse and serialize playlists in **M3U**, **M3U8**, and **XSPF** formats (`PlaylistFormatService`), plus one-tap import from Subsonic or Plex servers.
- **MusicBrainz REST API & Metadata Autofill**: Automatic queries for release groups, artist biographies, album metadata, and track tags.
- **Subsonic / Navidrome Artist Intelligence**: Fetches artist biographies, photos, top songs, and similar artist recommendations via `getArtistInfo2.view` and `getArtistInfo.view`.
- **ID3 Tag Editor & Multi-Image Art**: Full metadata tag editing with support for 20+ ID3 picture types (`PictureType`) and composite artwork generators.
- **Smart Storage, Limits & Auto-Offload**: Configurable download storage caps (1 GB to 50 GB or unlimited, preserving a 500 MB free-space safety buffer), auto-offload policy (1 week, 1 month, 6 months, 1 year, or never), and timed Offline-Only mode (30 min to 24 hours or manual).
- **Trash & Soft Deletion**: Dedicated Trash management for safe recovery or permanent deletion of tracks and albums.

### 🌐 Remote Servers, Scrobbling & Background Downloads
- **Multi-Protocol Support**: Connect to SFTP hosts (`dartssh2`), Subsonic / OpenSubsonic / Navidrome servers, and Plex Media Server.
- **Audio Quality Transcoding**: Stream or download at customizable bitrates (Low 96 kbps, Medium 160 kbps, High 320 kbps, or Lossless original).
- **Resilient Background Downloads & Live Activities**: Managed downloads using `background_downloader`, `flutter_foreground_task`, and `workmanager` with standard notifications or iOS Dynamic Island / Live Activities (`DownloadActivityWidget`), retry logic, and foreground keep-alive service.
- **Last.fm & ListenBrainz Scrobbling**: Real-time "Now Playing" updates and scrobbles for Last.fm and MetaBrainz ListenBrainz with offline scrobble queue flushing, Wi-Fi-only delivery option, and optional podcast scrobbling (`ScrobbleService`).
- **Remote Playlist Import**: Browse and import playlists from Subsonic or Plex servers into local Ember playlists with one tap.
- **Native Secure Storage**: Passwords, API tokens, scrobble credentials, and SSH keys are stored strictly in Apple Keychain or Android EncryptedSharedPreferences via `flutter_secure_storage`.

### 🎙️ Podcasts & RSS Audio Feeds
- **Direct RSS Feed Subscriptions**: Subscribe to audio podcasts, view rich HTML show notes (`flutter_widget_from_html`), and stream or download episodes.
- **Chapter Markers & Playback Bookmarking**: Chapter navigation and automatic playback position persistence per episode.
- **Periodic Background Sync**: Automatic background feed updates with user-configurable intervals (15 min to 24 hours).

### 👥 Mixtape: Collaborative Playlists
- **Peer-to-Peer & Local Discovery**: Host or join collaborative listening rooms over local Wi-Fi via Network Service Discovery (`nsd`).
- **QR Code Pairing**: Instant room joining via generated QR codes (`qr_flutter`) and camera scanner (`mobile_scanner`).
- **Interactive Session Queue**: Live queue contribution, track upvoting/downvoting, and participant nickname management.
- **Ember Pro Cloud Relay**: Premium cross-network cloud relay enabling synchronized low-latency playback across the internet.

### 🚙 Automotive, Wearables & Ecosystem
- **Apple CarPlay**: Direct native iOS Swift CarPlay architecture (`CarPlaySceneDelegate`, `CarPlayChannelHandler`, `CarPlayVoiceController`) with `CPTabBarTemplate`, `CPListTemplate`, `CPNowPlayingTemplate`, and hands-free `CPVoiceControlTemplate` speech search communicating via Flutter `MethodChannel`.
- **Android Auto**: Native dashboard media controls and interactive queue browsing (`audio_service` + `MediaButtonReceiver`).
- **Apple Watch & Wear OS Companions**: Real-time watch synchronization bridge (`watch_bridge.dart` & `watch_sync_service.dart`) supporting both Apple Watch (watchOS app + complications) and Wear OS (Jetpack Compose app, Tiles, and Complications in `android/ember_audio_wear/`) for playback state, track info, and remote playback controls.
- **Home Screen Widgets & Live Activities**: Interactive iOS and Android home screen widgets (`home_widget`) displaying track metadata, playback buttons, and album artwork, plus iOS Dynamic Island / Lock Screen Live Activities for active downloads (`DownloadActivityWidget`).
- **Voice Assistant Integration**: `AssistantMediaSearchService` allowing Siri, CarPlay voice control, and Android voice commands to find and play tracks, albums, artists, or playlists.
- **System Share Handler**: Direct intake of shared audio files (imported and played) as well as `.lrc`/`.txt` lyrics files from external apps into Ember (`ShareIntentService`).

### 🎨 Themes, UI & Personalization
- **Adaptive Surface Styling**: Choose Adaptive (auto-matches platform), Google Material 3 (tonal elevation containers), or Apple Liquid Glass (translucent frosted glass with specular rim lighting via `liquid_glass_widgets`).
- **18 Curated Color Schemes + Dynamic**: Ember, Pulse, Dracula, Synthwave, Aqua, Monokai, Night Owl, Vim, Nord, Solarized Dark, Gruvbox, Tokyo Night, Catppuccin, Ruby, Amethyst, Sapphire, Emerald, and Coffee.
- **Dynamic Album Art Theme**: Celebi quantization and color extraction from current album art (`material_color_utilities`).
- **Layout Customization & Density**: List vs. Tile Grid views for albums/artists, and UI density controls (Spacious, Normal, Compact).
- **Responsive Layouts**: Adaptive navigation rail and split-screen Now Playing queue sheet for tablets and landscape orientation.
- **Multi-Language Localization (i18n)**: 16 ARB locale variants across 8 languages: English (`en`, `en_US`, `en_CA`), Spanish (`es`, `es_MX`, `es_US`), French (`fr`, `fr_CA`), German (`de`, `de_DE`), Japanese (`ja`, `ja_JP`), Korean (`ko`), Russian (`ru`), and Chinese (`zh`, `zh_CN`, `zh_TW`, `zh_HK`).
- **Guided Onboarding**: Visual feature tours powered by `showcaseview`.

### 💎 Ember Pro Subscription
- In-App Purchase integration (`in_app_purchase`) supporting Weekly, Monthly, and Annual tiers (`audio.ember.pro.*`).
- Unlocks cross-network cloud relay for Mixtape, ultra-low-latency synchronized playback, and cloud artwork streaming.

---

## 🛠️ Tech Stack Overview

| Layer | Technologies & Packages Used |
| :--- | :--- |
| **Framework & Core** | Flutter 3.x, Dart SDK (^3.11.1) |
| **Architecture & State** | BLoC Pattern (`flutter_bloc`, `bloc`), `equatable`, Clean Architecture |
| **Dependency Injection** | `get_it`, `injectable` (with `injectable_generator`) |
| **Navigation** | `go_router` |
| **Database & Persistence** | Drift SQLite (`drift`, `drift_dev`, `sqlite3`, FTS5), `path_provider`, `shared_preferences`, `flutter_secure_storage` |
| **Media Playback Engine** | `media_kit`, `media_kit_libs_audio`, `audio_service`, `audio_session`, `audio_decoder`, `audio_metadata_reader` |
| **Audio DSP & Normalization** | `fftea` (FFT spectrum analysis), `vector_math`, 10-band MPV equalizer, ITU-R BS.1770 LUFS normalizer, ReplayGain decoder, on-device mood analyzer |
| **Networking & Discovery** | `dartssh2` (SFTP), `http` (MusicBrainz, Subsonic, Plex, Last.fm, ListenBrainz), `xml` (RSS/Plex/XSPF parser), `nsd` (Network Service Discovery), `connectivity_plus` |
| **Background Processing** | `background_downloader`, `flutter_foreground_task`, `workmanager`, `flutter_local_notifications` |
| **Ecosystem & Wearables** | Native Swift CarPlay (`MethodChannel`), Android Auto (`audio_service`), Apple Watch (watchOS) & Wear OS (Jetpack Compose + `play-services-wearable`), `home_widget`, ActivityKit Live Activities, `share_handler`, `share_plus` |
| **Collaboration (Mixtape)** | `qr_flutter`, `mobile_scanner`, `nsd` |
| **UI & Styling** | `material_color_utilities`, `liquid_glass_widgets`, `lottie`, `flutter_svg`, `showcaseview`, `flutter_widget_from_html` |
| **In-App Purchases** | `in_app_purchase` (Ember Pro) |
| **Telemetry & Quality** | `firebase_core`, `firebase_crashlytics`, `bloc_test`, `mocktail`, `locale_sweep` |
| **Internationalization** | `flutter_localizations`, `intl` (16 ARB locale variants across 8 languages) |

---

## 📂 Folder Structure Explanation

```
ember_audio/
├── android/                      # Native Android project files, manifest, automotive descriptors
│   ├── app/                      # Main Android app target, home widget, artwork content provider
│   └── ember_audio_wear/         # Native Wear OS companion app (Jetpack Compose, Tiles, Complications)
├── ios/                          # Native iOS project files, Runner workspace, CarPlay, Widgets & watchOS targets
│   ├── Runner/                   # Main iOS target, CarPlay scene/channel/voice delegates, watch handler
│   ├── EmberWidget/              # Home screen widget & Download Live Activity extension
│   ├── EmberAudioWatch Watch App/# Native watchOS companion app
│   └── EmberAudioWatchWidget/    # watchOS complications & widget extension
├── assets/                       # Static app assets (PNG, SVG icons, Lottie animations, license texts)
├── lib/                          # Main Flutter application codebase
│   ├── main.dart                 # Application entry point
│   ├── app.dart                  # Root MaterialApp, router setup, theme & bloc providers
│   ├── firebase_options.dart     # Firebase client configuration
│   ├── l10n/                     # Multi-language ARB localization files and generated localizations
│   ├── watch/                    # Cross-platform Watch connectivity bridge (watchOS & Wear OS)
│   ├── core/                     # Core application infrastructure and shared logic
│   │   ├── config/               # Application flavor configurations (AppConfig)
│   │   ├── constants/            # App-wide constants (UI, key names, defaults)
│   │   ├── database/             # Drift SQLite database schema, FTS5 search, DAOs, and migrations
│   │   ├── di/                   # GetIt dependency injection container setup
│   │   ├── domain/               # Core domain models, entities, and enums
│   │   ├── error/                # Custom exception types and failure handling
│   │   ├── navigation/           # GoRouter route definitions and navigation helpers
│   │   ├── playback/             # Shared playback snapshot models (PlaybackInfo)
│   │   ├── presentation/         # Global shared widgets, app shell, previews, and adaptive surfaces
│   │   ├── services/             # Audio utilities, playlist formats, metadata, storage guard & power mode
│   │   ├── theme/                # Color schemes, typography, and Material 3 design tokens
│   │   ├── usecase/              # Base UseCase abstractions
│   │   └── utils/                # Path resolution, form factor detection, locale collation & sort keys
│   └── features/                 # Modular feature-driven application modules
│       ├── assistant/            # Siri & Voice Assistant media search service
│       ├── car_integration/      # Native Apple CarPlay & Android Auto integration controllers
│       ├── home_widgets/         # iOS & Android home screen widget sync and deep link services
│       ├── library/              # Music library repository, MusicBrainz metadata, tag editor, trash manager
│       ├── mixtape/              # Collaborative playlist sessions (Host, Guest, Join, QR scanner)
│       ├── player/               # Now Playing UI, visualizers, equalizer, sleep timer, routing, lyrics & loudness
│       ├── playlists/            # Playlist management, mood playlist generation, reordering, and remote import
│       ├── remote/               # SFTP, Subsonic, Plex connection services & background download manager
│       ├── rss_feeds/            # Podcast RSS feed parsing, episode playback, and background sync
│       ├── scrobbling/           # Last.fm & ListenBrainz scrobbling clients, credential store & offline queue
│       ├── settings/             # Settings screens (appearance, equalizer, scrobbling, downloads, RSS, privacy)
│       ├── splash/               # App launch splash screen
│       ├── subscription/         # Ember Pro paywall, in-app purchase bloc, and entitlements
│       └── watch/                # Apple Watch & Wear OS playback synchronization service
├── test/                         # Unit tests, BLoC tests, accessibility tests, and locale sweep tests
├── build_menu.py                 # Automated interactive build & environment menu script
└── pubspec.yaml                  # Project dependencies and asset definitions
```

---

## ⚙️ Environment Variables & Configuration

Ember uses a flavor-based environment configuration (`AppConfig`) alongside secure native keychains for sensitive credentials.

### Environment Flavor
The app uses the production build flavor configured in `lib/core/config/app_config.dart`:

| Flavor | Target Entry Point | Application ID Suffix | Display Name |
| :--- | :--- | :--- | :--- |
| **Production** (`prod`) | `lib/main.dart` | *(None)* | Ember |

### Firebase & Google Services Setup
- **Android**: `android/app/google-services.json` is configured for `dev.morninglight.ember_audio`.
- **iOS**: `ios/Runner/GoogleService-Info.plist` is configured for `com.emberaudio.emberAudio`.
- **Forks / Custom Builds**: The included Firebase API keys are restricted to official app IDs and limited strictly to Firebase Installations and Crashlytics. If you change the Android application ID or iOS bundle identifier in a fork, regenerate Firebase configuration with `flutterfire configure` using your own Firebase project.

### Optional Last.fm & ListenBrainz Scrobbling Credentials
- **Last.fm**: Uses compile-time Dart environment variables (`LASTFM_API_KEY` and `LASTFM_API_SECRET`). The app builds and runs without them (only Last.fm authentication is disabled).
  1. Copy `.env/secrets.json.example` to `.env/secrets.json` and fill in your Last.fm API key and shared secret (`.env/secrets.json` is ignored and never tracked).
  2. Run `python3 build_menu.py` (which automatically detects `.env/secrets.json`) or pass `--dart-define-from-file=.env/secrets.json` (or individual `--dart-define=LASTFM_API_KEY=... --dart-define=LASTFM_API_SECRET=...` flags) to `flutter run` / `flutter build`.
- **ListenBrainz**: Requires no build-time keys; users connect directly in Settings using their ListenBrainz user token (stored in native secure storage).

### Android Release Signing
`android/app/build.gradle.kts` reads release signing credentials from `android/key.properties` when present. If `android/key.properties` is absent, Android release builds automatically fall back to debug signing so contributors can build and test locally without private release keystores.

### Native Secure Credentials & App Groups
- **Secure Credentials**: Remote server passwords, SSH keys, and host credentials are stored using platform native security (`Keychain` on iOS, `EncryptedSharedPreferences` on Android) via `flutter_secure_storage`. No secrets are stored in plain text or SQLite database files.
- **iOS App Groups**: Shared group container `group.com.emberaudio.ember` allows data synchronization between the main app, home screen widgets, and watch bridge.
- **Deep Links**: Supported URL schemes:
  - `emberaudio://playpause`
  - `emberaudio://next`
  - `emberaudio://previous`
  - `emberaudio://open`

---

## 🚀 Beginner's Guide: Setting Up & Running Ember

Follow these step-by-step instructions to set up your environment and launch the app.

---

### Step 1: Install Required Tools

#### 1. Download & Install Flutter SDK
1. Go to the official Flutter download page: [https://docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install)
2. Choose your operating system (macOS, Windows, or Linux) and follow the installation wizard.
3. Add Flutter to your system `PATH`.
4. Open a Terminal and run:
   ```bash
   flutter doctor
   ```
   *`flutter doctor` checks your environment and shows what tools are installed or missing.*

#### 2. Install Code Editor (VS Code or Android Studio)
- **Visual Studio Code (Recommended)**: Download from [https://code.visualstudio.com/](https://code.visualstudio.com/)
  - Open VS Code, open Extensions (Ctrl+Shift+X or Cmd+Shift+X), search for **Flutter**, and click **Install**.
- **Android Studio** (Required for Android emulator / builds): Download from [https://developer.android.com/studio](https://developer.android.com/studio)

---

### Step 2: Set Up Devices / Emulators

#### To Run on Android (Emulator or Physical Device):
- **Option A (Emulator)**: Open Android Studio -> Device Manager -> Create Virtual Device (e.g., Pixel 7) -> Finish and Start it.
- **Option B (Physical Phone)**: Enable **Developer Options** and **USB Debugging** on your Android device, then plug it into your computer via USB.

#### To Run on iOS (macOS required):
- Download **Xcode** from the Mac App Store.
- Open Xcode once to accept the license agreement and install command-line tools.
- Launch the iOS Simulator:
  ```bash
  open -a Simulator
  ```

---

### Step 3: Open the Project

1. Open **VS Code** (or your preferred editor).
2. Click **File > Open Folder...** and select the `ember_audio` directory.

---

### Step 4: Run Setup Commands

Open the terminal in VS Code (**Terminal > New Terminal**) and execute:

#### Command 1: Download project packages
```bash
flutter pub get
```

#### Command 2: Generate background code & database files
```bash
dart run build_runner build --delete-conflicting-outputs
```
*This generates Drift SQLite queries, DAOs, and GetIt dependency injection wiring.*

#### Command 3: Generate localization strings
```bash
flutter gen-l10n
```

---

### Step 5: Launch the App!

#### Interactive Build Helper:
Launch the interactive CLI build utility script:
```bash
python3 build_menu.py
```

#### Running from VS Code:
1. Select your target device in the bottom-right status bar in VS Code.
2. Press **F5** or go to **Run > Start Debugging**.

#### Running from the Command Line:
- **Android**:
  ```bash
  flutter run --flavor prod
  ```
- **iOS**:
  ```bash
  flutter run
  ```

#### Building Release Bundles:
- **Android APK**:
  ```bash
  flutter build apk --flavor prod --release
  ```
- **Android AppBundle**:
  ```bash
  flutter build appbundle --flavor prod --release
  ```
- **iOS IPA** *(iOS uses the default `lib/main.dart` entrypoint without custom Gradle-style flavors)*:
  ```bash
  flutter build ipa --release
  ```

---

## 🛠️ Advanced Platform Setup

### 📱 iOS Setup (App Store / Physical Device Requirements)

1. Open `ios/Runner.xcworkspace` in **Xcode**.
2. Select the **Runner** project in the left sidebar and click **Signing & Capabilities**:
   - **External Contributors / Physical Device Builds**: Update the **Signing Team**, **Bundle Identifier** (across `Runner`, `EmberWidget`, `EmberAudioWatch Watch App`, and `EmberAudioWatchWidget`), and **App Group** to identifiers owned by your Apple Developer account. Remove the `com.apple.developer.carplay-audio` entitlement from `ios/Runner/Runner.entitlements` unless your account has Apple CarPlay Audio approval.
   - Enable **Background Modes** and check **Audio, AirPlay, and Picture in Picture**.
   - Enable **App Groups** and ensure `group.com.emberaudio.ember` is checked.
   - Add **CarPlay Audio** entitlement (`com.apple.developer.carplay-audio`). *(Note: Apple developer approval is required for App Store distribution).*
3. Verify `ios/Runner/Runner.entitlements` is linked under Code Signing Entitlements.
4. **Home Screen Widget & Live Activities**: Widget Extension target named `EmberWidget` linking `ios/EmberWidget/EmberHomeWidget.swift` and `ios/EmberWidget/DownloadActivityWidget.swift`.
5. **CarPlay Implementation**: Native Swift implementation handled via `CarPlaySceneDelegate.swift`, `CarPlayChannelHandler.swift`, and `CarPlayVoiceController.swift` communicating directly over `MethodChannel`.

### 🤖 Android Setup

- Background audio playback is declared using `AudioService` and `MediaButtonReceiver` in `AndroidManifest.xml`.
- Android Auto descriptors are configured in `res/xml/automotive_app_desc.xml`.
- Home screen widget layout resides in `EmberWidget` (`ember_widget` layout).
- Wear OS companion app lives in the `:ember_audio_wear` Gradle module (`android/ember_audio_wear/`), communicating with the phone app via Google Play Services Wearable Data Layer (`play-services-wearable`).
- App deep links accept `emberaudio://playpause`, `emberaudio://next`, `emberaudio://previous`, and `emberaudio://open`.

---

## 🧪 Testing & Code Quality

Run unit tests and static code analysis from the root directory:

```bash
# Run unit and widget tests
flutter test

# Run code linter and static code check
flutter analyze
```

---

## ⚠️ Known Limitations

- **Apple CarPlay Distribution**: Apple requires developer approval for the `com.apple.developer.carplay-audio` entitlement before releasing CarPlay-enabled builds to App Store Connect or TestFlight.
- **Remote Access & Offline Mode**: Streaming and downloading from remote servers (SFTP, Subsonic/Navidrome, Plex) or RSS podcasts require a working network connection. Cached and downloaded files remain fully playable offline.
- **Mixtape Local Discovery**: Local peer-to-peer collaborative rooms require devices to be connected to the same local Wi-Fi subnet; cross-network sessions require an Ember Pro cloud relay.
- **Battery Optimization for Visualizers**: Real-time FFT analysis is resource-intensive. Ember automatically pauses visualizer calculations when the app enters the background while preserving uninterrupted audio playback.

---

## 🔒 Security & Architecture Notes

- **Credential Security**: Remote server passwords, Subsonic tokens, and SSH private keys are saved using `flutter_secure_storage` (Keychain on iOS, EncryptedSharedPreferences on Android). They are never written to SQLite database files or logged.
- **Offline-First Data Flow**: Local SQLite (Drift) serves as the single source of truth for library metadata. The UI reacts directly to Drift streams.
- **Clean Architecture & Separation of Concerns**: Logic is divided into distinct Presentation (BLoC), Domain (Entities & UseCases), and Data (Repositories & DataSources) layers.

---

## ⚖️ License & Compliance

Ember Audio is free software licensed under the **GNU Affero General Public License v3.0 or later (`AGPL-3.0-or-later`)**.

- **Full License & Section 7 Exceptions**: See [LICENSE.md](LICENSE.md) and [COPYING.iOS](COPYING.iOS) for the complete AGPL-3.0 license text, the App Store / Google Play Store distribution exception, and the proprietary platform/service SDK linking exception.
- **Official Source Repository**: [https://github.com/Morning-Light-Development-LLC/ember_audio](https://github.com/Morning-Light-Development-LLC/ember_audio)
- **Third-Party Media Libraries (LGPL)**:
  - **FFmpeg** (bundled dynamically via `media_kit_libs_audio`) is licensed under the **GNU LGPL v3.0 or later** (`--enable-version3`, without `--enable-gpl`).
  - **libmpv** (bundled dynamically via `media_kit_libs_audio`) is licensed under the **GNU LGPL v2.1 or later** (`-Dgpl=false`).
  - Upstream build recipes and corresponding source references:
    - iOS: [`media-kit/libmpv-darwin-build`](https://github.com/media-kit/libmpv-darwin-build) (`v0.6.0`)
    - Android: [`media-kit/libmpv-android-audio-build`](https://github.com/media-kit/libmpv-android-audio-build) (`v1.1.8`)
- **Third-Party Animation Assets (Lottie Simple License)**:
  - `assets/lottie/animated_icon.json` is original Ember Audio artwork licensed under `AGPL-3.0-or-later`.
  - `assets/lottie/success_confetti.json`, `assets/lottie/favorite.json`, and `assets/lottie/now_playing.json` are third-party animations bundled separately under the [Lottie Simple License](https://lottiefiles.com/page/license) (not AGPL-3.0). See [assets/lottie/NOTICE.md](assets/lottie/NOTICE.md) for creator credits and source links.
- **Optional Proprietary Cloud Relay (`api.emberaud.io`)**:
  - The hosted Mixtape Cloud Relay service at `api.emberaud.io` (used for optional cross-network Ember Pro sessions) is a **proprietary** service operated by Morning Light Development LLC and is **not** part of this AGPL-3.0 client repository.
  - Local Wi-Fi Mixtape discovery (via NSD) and custom self-hosted relay endpoints configured in app settings work independently in the open-source client without using `api.emberaud.io`.
- **Community & Governance**:
  - See [CONTRIBUTING.md](CONTRIBUTING.md) for development workflow and inbound contribution licensing terms.
  - See [SECURITY.md](SECURITY.md) for private security vulnerability reporting.

---

## 📄 Changelog

### Recent Updates & Improvements

- **Wear OS Companion App**: Added native Jetpack Compose Wear OS module (`android/ember_audio_wear/`) with playback controls, Wear Tiles, and Watch Face Complications synced via `WatchSyncService`.
- **Last.fm & ListenBrainz Scrobbling**: Added scrobbling support for Last.fm and ListenBrainz with offline scrobble queue flushing, Wi-Fi-only delivery, and optional podcast scrobbling.
- **10-Band Graphic Equalizer**: Added ISO 10-band equalizer (32 Hz–16 kHz, ±12 dB) with bass/treble boost, built-in presets, and custom MPV filter profiles.
- **Sleep Timer & Audio Output Routing**: Added countdown and "End of Track" sleep timer with 30-second smooth volume fade-out, plus live audio output route monitoring and device selector controls.
- **Mood Playlists & Playlist Formats**: Added on-device audio mood scoring for automatic mood playlists alongside M3U, M3U8, and XSPF playlist import/export.
- **iOS Live Activities & CarPlay Voice Control**: Added Dynamic Island / Lock Screen Live Activities for active downloads (`DownloadActivityWidget`) and hands-free CarPlay voice search (`CarPlayVoiceController`).
- **SQLite FTS5 Search, Storage Limits & Offline-Only Mode**: Added FTS5 full-text library search, configurable download storage limits (1–50 GB with 500 MB free-space guard), and timed Offline-Only mode.
- **Subsonic / Navidrome Artist Intelligence**: Integrated `getArtistInfo2.view` and `getArtistInfo.view` to fetch artist biographies, photos, top songs, and similar artist recommendations directly into artist pages.
- **Mixtape Collaborative Playlists**: Added peer-to-peer room hosting and joining over local Wi-Fi (NSD), instant QR code pairing, participant nickname management, track upvoting, and Ember Pro cross-network cloud relay.
- **Podcasts & RSS Audio Feeds**: Full podcast subscription support with episode playback, chapter markers, HTML show notes rendering, periodic background feed sync, and auto-offloading.
- **Apple Watch Companion Integration**: Added real-time watch synchronization bridge (`watch_bridge.dart` & `watch_sync_service.dart`) for remote playback status and controls.
- **Multi-Language Localization (i18n)**: Comprehensive localization support across 16 ARB locale variants (8 languages: English, Spanish, French, German, Japanese, Korean, Russian, Chinese) powered by `flutter_localizations`.
- **ITU-R BS.1770 Loudness Normalization**: Added LUFS volume leveling with Quiet (-19 LUFS), Normal (-14 LUFS), and Loud (-11 LUFS with peak limiter) presets alongside ReplayGain metadata fallback.
- **Playback Session Continuity**: Active queue, track position, repeat, and shuffle states now persist across app restarts using `PlaybackSessionStore`.
- **Liquid Glass Adaptive UI**: Added Adaptive surface mode and Apple Liquid Glass translucent frosted surface styling alongside Google Material 3 tonal elevation containers (`liquid_glass_widgets`).
- **18 Curated Theme Palettes & Dynamic Extraction**: Added Ruby, Amethyst, Sapphire, Emerald, and Coffee palettes alongside dynamic album artwork theme extraction with Celebi quantization.
- **Native CarPlay UI Redesign**: Redesigned native Swift CarPlay interface with tabbed browsing, queue management, and robust shuffle/repeat control.
- **Smart Storage Auto-Offloading**: Added automated offloading for downloaded music and podcast episodes based on user-defined inactivity thresholds.
- **Ember Pro In-App Purchases**: Added StoreKit and Google Play subscription support (`in_app_purchase`) for Weekly, Monthly, and Annual tiers.
- **Bottom Sheet & UI Layout Stability**: Resolved layout overflow errors in `track_options_bottom_sheet` when miniplayer is active on smaller screens by enforcing constrained scroll behavior.
- **Audio Decoder & FLAC Exception Handling**: Addressed `AudioConversionException` during track preparation by introducing robust track validation and graceful fallback handling in `PlaybackAudioAnalyzer`.

