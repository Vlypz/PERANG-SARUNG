# Phone-only development and Android Debug builds

This project uses Godot 4.7.2 stable. You can manage it and download Android builds from an Android phone; Blender assets are generated in GitHub Actions.

## Automatic V1.04 build

A push to `main` that changes game source, Blender tools/assets, tests, export settings or workflow starts:

1. Install Blender and NumPy.
2. Generate twelve rigged hero models and sixteen animation clips per hero.
3. Import GLB files into Godot and run model, animation, gameplay and scene tests.
4. Commit generated character assets and upload the asset bundle between jobs.
5. Export Android ARM64 Debug APK, upload artifact and publish a GitHub Release.

Open the repository's **Actions** tab to monitor **PERANG SARUNG — Godot V1.04 Android Debug**. After success, download the APK from **Artifacts** or open the matching GitHub Release.

## V1.04 controls
- Mobile: joystick, camera drag, AKSI, SKILL, ULTI, REVIVE, ITEM, KENDARAAN, LOMPAT and hold SPRINT.
- Keyboard: WASD movement, Space to jump, Shift to sprint; right mouse drag for camera look.
- Sprint and jump use a shared stamina meter.

## Character assets
- Twelve GLB models are in `assets/characters/`.
- Editable Blender source archive: `assets/characters/PERANG_SARUNG_BLENDER_SOURCES.zip`.
- Generator: `tools/generate_heroes.py`.
- Each hero has a 23-bone rig and sixteen animation clips.

## Build toolchain
- Blender + Python NumPy
- Godot 4.7.2 stable and matching Android Debug export template
- OpenJDK 17
- Android SDK Platform 35, Build Tools 35.0.1
- Android NDK r28b and CMake 3.10.2.4988404

Debug APKs are for testing and are not production-signed. Cloud validation does not replace installation and performance testing on physical Android devices.

## Multiplayer boundary
V1.04 remains an offline bot-match build. Bots simulate up to 50 local actors; internet multiplayer with 50 human players and dedicated servers is separate future work.
