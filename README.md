# PERANG SARUNG — V1 Offline Battle Build

**Engine:** Godot 4.7.2 stable · **Renderer:** Compatibility · **Primary target:** Android

An original Indonesian 3D battle-arena game built around sarong-themed, stylized non-graphic game actions and non-weapon utility tools. Free Fire is only a broad genre-completeness reference; this project does not copy protected characters, assets, interface, branding, or code.

## V1 gameplay included

- Solo, Duo, and Squad modes.
- Optional offline bot fill up to 50 local match participants.
- Bot-disabled mode is solo training (it does not silently add bots).
- Twelve original hero profiles, with skill and ultimate categories.
- Procedural low-poly hero models with distinct palette and outfit variations.
- Third-person movement, virtual Android joystick, touch camera look.
- Sarong-themed abstract short-range game action, cooldown, skills, and ultimate charge.
- HP, armor tiers, knockdown, revive, elimination, and match results.
- Dynamic shrinking safe zone and outside-zone pressure.
- Loot pickup, eight-slot inventory, healing, armor, speed and ultimate-support items.
- Twelve non-weapon support/utility item definitions.
- Team-aware minimap and safe-zone ring.
- Two rideable motor vehicles.
- Procedurally generated Nusantara island blockout with kampung, town, market, rice fields, coastal area, forest, hills and industrial district.
- Local profile, level/XP, coins, match record, wins, eliminations, rewards, replay.
- Automated GitHub Actions validation and Android Debug APK publishing.

## Match rules

- 50 local participants maximum in bot-filled offline matches.
- Solo: zero HP immediately eliminates.
- Duo/Squad: zero HP enters knockdown; a teammate revive takes six seconds and restores 50 HP.
- Starting HP: 200.
- Armor tiers reduce abstract game damage by 15%, 30%, and 45%.
- No firearms, blades, or weapon equipment. Sarong-based gameplay and non-weapon tools remain the identity.

## Build and download from a phone

The repository automatically validates and exports an Android Debug APK when game source, tests, export settings, or the workflow changes on `main`.

1. Open the repository's **Actions** tab.
2. Select the latest **PERANG SARUNG — Godot V1 Android Debug** run.
3. Wait for the validation and Android export jobs to complete.
4. Download the APK from **Artifacts** or open the GitHub Release created by that run.

You can also use **Actions → Run workflow** to request another build manually. Godot's official Android export guide documents the JDK/SDK setup and supported debug signing variables: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html

## Honest V1 boundary

V1 is an **offline bot-match build**, not an online 50-human multiplayer release. Bot fill simulates up to 50 local actors on one device. Dedicated authoritative servers, internet matchmaking, NAT traversal/relay, party/friends, voice chat, cloud account sync, anti-cheat, ranked seasons, store/battle pass services, and cross-device multiplayer are not part of V1; those need a separate backend and network/device tests.

The 12 hero appearances and island are original procedural low-poly game assets. They are playable, replaceable blockout models/environment, not final high-detail Blender hero meshes, full skeletal/facial animation packages, or finished production map art. Do not treat the current APK as a store-ready release.
