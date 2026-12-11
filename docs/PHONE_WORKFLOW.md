# Phone-only development and Android builds

This repository uses **Godot 4.7.2 stable**.

## Manage the game from Android

Use GitHub in your mobile browser or app:

1. Open **Actions**.
2. Choose **PERANG SARUNG — Godot Android Debug**.
3. Tap **Run workflow** to request a cloud Android build.
4. Open the completed run and download the APK from Artifacts, or open Releases.

The regular push workflow validates and parses the Godot project. A manually dispatched workflow also installs Android build requirements and exports an APK.

## What the cloud workflow configures

- Godot 4.7.2 stable editor
- Official Godot Android debug export template (Perfetto-enabled)
- OpenJDK 17
- Android SDK Platform 35
- Android Build Tools 35.0.1
- Android NDK r28b
- CMake 3.10.2.4988404

These versions follow the Godot 4.7 Android export documentation: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html

The Godot 4.7 documentation also provides a standalone Perfetto-enabled Android debug template for non-Gradle exports, so the workflow downloads that template rather than the much larger all-platform template archive.

## Important limitations

- No paid engine license or license secret is required.
- You do not need to install Godot on your phone to trigger cloud builds.
- The APK is a development/debug build. It is not a Play Store release.
- The game still needs device testing on real phones after the APK is produced.
