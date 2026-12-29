#!/usr/bin/env python3
# Copyright (C) 2026 Morning Light Development LLC
# SPDX-License-Identifier: AGPL-3.0-or-later
# See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import os
import sys
import subprocess

# Ensure cargo/rust and homebrew are included in PATH for subprocesses
cargo_bin = os.path.expanduser("~/.cargo/bin")
if cargo_bin not in os.environ.get("PATH", ""):
    os.environ["PATH"] = f"{cargo_bin}:/opt/homebrew/bin:" + os.environ.get("PATH", "")

def run_command(command, description):
    print(f"\n========================================")
    print(f"Running: {description}")
    print(f"Command: {command}")
    print(f"========================================\n")
    try:
        # Use subprocess.run with check=True to raise an exception on failure
        # Stream the output directly to the terminal
        subprocess.run(command, shell=True, check=True)
        print(f"\n✅ {description} completed successfully.\n")
    except subprocess.CalledProcessError as e:
        print(f"\n❌ Error: {description} failed with exit code {e.returncode}.\n", file=sys.stderr)
        sys.exit(1)

def main():
    print("========================================")
    print("      Flutter Pre-build Routine         ")
    print("========================================")

    # 1. flutter pub get
    run_command("flutter pub get", "Flutter Pub Get")

    # 2. dart run build_runner build --delete-conflicting-outputs
    run_command("dart run build_runner build --delete-conflicting-outputs", "Build Runner Code Generation")

    # 3. flutter gen-l10n
    run_command("flutter gen-l10n", "Flutter Localization Generation")

    selected_env = {
        "name": "Production (prod)",
        "flavor": "prod",
        "target_file": "lib/main.dart",
    }

    build_targets = [
        {"name": "Android APK", "type": "apk"},
        {"name": "Android AppBundle", "type": "appbundle"},
        {"name": "iOS IPA", "type": "ipa"},
        {"name": "iOS (build ios)", "type": "ios"},
    ]

    print("========================================")
    print("           Select Build Target          ")
    print("========================================")
    for idx, target in enumerate(build_targets, 1):
        print(f"[{idx}] {target['name']}")

    while True:
        try:
            choice = input(f"\nSelect build target [1-{len(build_targets)}]: ").strip()
            if not choice:
                continue
            choice_idx = int(choice) - 1
            if 0 <= choice_idx < len(build_targets):
                selected_target = build_targets[choice_idx]
                break
            else:
                print(f"Please enter a number between 1 and {len(build_targets)}.")
        except ValueError:
            print("Invalid input. Please enter a valid number.")

    # Check for environment / secrets files to pass via --dart-define-from-file
    define_args = ""
    candidate_env_files = [
        f".env/{selected_env['flavor']}.json",
        ".env/secrets.json",
        f".env.{selected_env['flavor']}",
        ".env",
    ]
    for candidate in candidate_env_files:
        if os.path.isfile(candidate):
            define_args = f" --dart-define-from-file={candidate}"
            print(f"\nℹ️  Using environment file: {candidate}")
            break

    if not define_args:
        env_defines = []
        for key in ["LASTFM_API_KEY", "LASTFM_API_SECRET"]:
            val = os.environ.get(key)
            if val:
                env_defines.append(f"--dart-define={key}={val}")
        if env_defines:
            define_args = " " + " ".join(env_defines)
            print("\nℹ️  Using Last.fm credentials from shell environment.")

    # Construct build command
    # Android uses Gradle productFlavors; iOS uses the default entrypoint (lib/main.dart) without custom Xcode configurations.
    if selected_target['type'] in ('ipa', 'ios'):
        build_cmd = f"flutter build {selected_target['type']} {selected_env['target_file']}{define_args}"
    else:
        build_cmd = f"flutter build {selected_target['type']} {selected_env['target_file']} --flavor {selected_env['flavor']}{define_args}"
    
    run_command(build_cmd, f"Flutter Build ({selected_target['name']} - {selected_env['name']})")

if __name__ == "__main__":
    main()
