# Phone-only development and Android Debug builds

This repository uses **Godot 4.7.2 stable**. You do not need Unity, Unity Hub, a PC editor, or a Unity license to manage this repository.

## Automatic Debug APK publishing

A push to `main` that changes game source, tests, the export preset, or this workflow starts:

1. Godot import and script validation.
2. Offline gameplay smoke tests, including configurable match sizes, 50-actor bot fill, difficulty levels, loadouts, progression rewards, settings, and bot-free training mode.
3. Android Debug APK export on GitHub-hosted runners.
4. APK artifact upload and a GitHub Release.

From your Android phone, open the repository's **Actions** tab to monitor the run. After success, download the APK from **Artifacts** or open the matching GitHub Release. You can also manually request a build with **Actions → PERANG SARUNG — Godot V1.02 Android Debug → Run workflow**.

## Cloud build toolchain

- Godot 4.7.2 stable editor and matching official Android Debug export template
- OpenJDK 17
- Android SDK Platform 35
- Android Build Tools 35.0.1
- Android NDK r28b
- CMake 3.10.2.4988404

Godot's official export documentation confirms the JDK/SDK requirements, the custom Android Debug template flow, and debug signing environment variables: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html

## Signing and safety

- Each workflow run creates a temporary Android Debug keystore.
- It is intended for development/testing only, not Play Store publishing.
- Never put private account passwords or production signing keys in source files.
- The APK must still be installed and tested on physical Android devices.

## V1 boundary

V1.02 is an offline bot-match build. Bots simulate up to 50 local actors. It is not an internet multiplayer release with 50 human players; dedicated servers, matchmaking, relay, and cross-device network testing remain separate milestones.
