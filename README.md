# PERANG SARUNG

**Engine: Godot 4.7.2 stable** · **Renderer: Compatibility** · **Primary target: Android**

PERANG SARUNG is an original 3D battle royale project with an Indonesian identity and stylized, non-graphic sarong-themed gameplay. It uses genre-level feature inspiration only; it does not copy Free Fire's protected characters, art, UI, names, or code.

## Open project

Open this repository folder in Godot 4.7.2 stable. The project entry file is `project.godot`; the main scene is `scenes/main.tscn`.

The initial arena and characters are assembled from code when the main scene starts. No manual scene wiring is required.

## Run from a phone

You can edit files and manage builds using GitHub from your Android phone. Godot itself is not required on the phone for cloud builds.

1. Open this repository's **Actions** tab.
2. Select **PERANG SARUNG — Godot Android Debug**.
3. Tap **Run workflow**.
4. Wait for validation and Android export jobs to complete.
5. Download the APK from the workflow Artifacts or its GitHub Release.

Godot is free and open source. The cloud workflow installs OpenJDK 17, Android SDK components, and the matching official Godot Android debug template automatically. See the official Godot Android export setup documentation: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html

## Current playable foundation

- Procedurally generated 3D training arena with Indonesian-inspired environment blockout.
- Two original starter hero blockout models: Bima and Sari.
- Third-person movement using WASD or a virtual touch joystick.
- On-screen action, revive, item-use, and match-mode controls.
- Solo, Duo, and Squad rule selection.
- Abstract health, armor, knockdown, revive, and elimination state logic.
- Dynamic shrinking safe zone with outside-zone pressure.
- Optional simple test bots.
- Ten non-weapon utility/recovery loot pickups.

## Official match rules

- Target capacity: 50 players per match.
- Modes: Solo, Duo, Squad.
- Bots: optional.
- Safe zone: dynamic and shrinking.
- Solo: reaching zero HP results in immediate elimination.
- Duo/Squad: reaching zero HP results in knockdown; a teammate can revive after six seconds.
- HP after revive: 50.
- Starting HP: 200.
- Armor tiers: 15%, 30%, and 45% abstract game damage reduction.

All combat values are fictional game mechanics. No firearms, blades, or weapon equipment are part of the game's design.

## Honest implementation status

The current build is an early playable systems prototype, not a finished 50-player online battle royale. The local arena currently simulates a few actors only. Dedicated servers, real 50-player networking, production character meshes, full Nusantara Island map, complete inventory interface, vehicles, ranked, social systems, anti-cheat, and production polish remain future milestones.

The two starter characters are original procedural blockout models. They are not final high-detail hero models yet.

## Roadmap

See [docs/FEATURE_ROADMAP.md](docs/FEATURE_ROADMAP.md) for implemented systems and remaining milestones.
