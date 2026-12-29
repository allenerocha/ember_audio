# Contributing to Ember Audio

Thank you for your interest in contributing to **Ember Audio**!

## Development Setup

### Prerequisites
- Flutter SDK (`stable` channel, Dart SDK `^3.11.1`)
- Android Studio / Xcode (depending on target platform)
- Python 3 (optional, for [build_menu.py](build_menu.py))

### Getting Started
1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run code generation (Drift database & GetIt dependency injection):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Generate localization files:
   ```bash
   flutter gen-l10n
   ```
4. *(Optional)* Configure Last.fm credentials for local testing by copying `.env/secrets.json.example` to `.env/secrets.json` and filling in your Last.fm API key and secret. The app builds and runs without these credentials.

## Code Quality & Style

- Follow Flutter/Dart best practices and the project's lint rules in `analysis_options.yaml`.
- Keep changes focused, readable, and well-tested; avoid unrelated refactoring.
- Ensure static analysis and tests pass before submitting a pull request:
  ```bash
  flutter analyze
  flutter test
  ```
- **Copyright & SPDX Header**: Every new source or test file must include the standard header using the current year:
  ```dart
  // Copyright (C) 2026 Morning Light Development LLC
  // SPDX-License-Identifier: AGPL-3.0-or-later
  // See LICENSE.md and COPYING.iOS for additional Section 7 permissions.
  ```
  *(Use `#` comments for Python/shell scripts.)*

## Localization

If you add or modify user-facing strings, update the ARB files under `lib/l10n/` and run `flutter gen-l10n` so `l10n_untranslated.json` stays clean.

## Licensing of Contributions

Ember Audio is licensed under the **GNU Affero General Public License v3.0 or later (`AGPL-3.0-or-later`)** together with the **Section 7 Additional Permissions** documented in [LICENSE.md](LICENSE.md) and [COPYING.iOS](COPYING.iOS) (covering Apple App Store / Google Play Store distribution and linking with proprietary platform and service SDKs).

By submitting a pull request or other contribution to this repository, you represent that you have the right to license your contribution and agree that your contribution is licensed under **GNU AGPL-3.0-or-later including all Section 7 Additional Permissions set forth in `LICENSE.md` and `COPYING.iOS`**.

## Reporting Security Issues

Please **do not** report security vulnerabilities in public GitHub issues. Follow the private disclosure instructions in [SECURITY.md](SECURITY.md).
