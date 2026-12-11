# Phone-only development and Android Debug builds

This repository uses Godot 4.7.2 stable. You can manage the project and download Android builds entirely from your Android phone; Blender models are generated in GitHub Actions.

## Automatic Debug APK publishing

A push to `main` that changes game source, Blender tools/assets, tests, export settings or this workflow starts:

1. Install Blender and generate the twelve rigged hero GLBs plus editable source archive.
2. Import all character models and animations into Godot.
3. Run Godot script validation, hero rig/animation checks, gameplay smoke tests and scene smoke run.
4. Commit generated hero assets and upload their bundle between workflow jobs.
5. Export Android ARM64 Debug APK, upload the artifact and publish a GitHub Release.

From your Android phone, open the repository's **Actions** tab and monitor the latest **PERANG SARUNG — Godot V1.03 Android Debug** run. After success, download the APK from **Artifacts** or open the matching GitHub Release.

## Character assets

- Twelve Godot-ready GLB files live in `assets/characters/`.
- The editable Blender source archive is `assets/characters/PERANG_SARUNG_BLENDER_SOURCES.zip`.
- Each hero has a 23-bone rig and nine imported animation clips.
- The generator is `tools/generate_heroes.py`; no local Blender installation is required for routine phone-based builds.

## Cloud build toolchain

- Blender and Python NumPy
- Godot 4.7.2 stable editor and matching official Android Debug export template
- OpenJDK 17
- Android SDK Platform 35
- Android Build Tools 35.0.1
- Android NDK r28b
- CMake 3.10.2.4988404

## Signing and quality

- Each workflow run creates a temporary Android Debug keystore.
- The APK is intended for development/testing only, not Play Store publishing.
- CI validates imports, scripts, hero rigs, animation clips, lobby preview and offline gameplay.
- The APK still needs installation and performance testing on physical Android devices.

## Multiplayer boundary

V1.03 remains an offline bot-match build. Bots simulate up to 50 local actors. It is not an internet multiplayer release with 50 human players; dedicated servers, matchmaking, relay and cross-device network testing are separate milestones.
