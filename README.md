# PERANG SARUNG — V1.01 Android Debug

**Engine:** Godot 4.7.2 stable · **Renderer:** Compatibility · **Platform:** Android ARM64  
**App version:** 1.01 · **Build type:** Debug · **Game mode:** Offline

PERANG SARUNG is an original Indonesian 3D battle-arena game. Its identity is built around sarong-themed, stylized non-graphic game actions and non-weapon utility tools. Other battle-royale games are only broad genre references; this project does not copy protected characters, assets, interface, branding, or code.

## V1.01 additions

- Match size selector: 12, 24, 36, or 50 local participants.
- Three offline bot difficulty settings: Santai, Normal, and Tangguh.
- Three selectable starter loadouts: Kotak P3K, Pelindung Dasar, and Minuman Energi.
- Four persistent offline missions with claimable XP and coin rewards.
- Seven persistent career achievements with one-time rewards.
- Career tracking for matches, wins, eliminations, best placement, best eliminations, and damage dealt.
- Settings saved on-device: camera sensitivity, master volume, and graphics/frame-rate preset.
- Working on-screen movement joystick connection and an always-visible match minimap.
- Improved bot behaviour: difficulty-based movement/action tuning, healing skills, ultimate use, and teammate revive attempts.
- Original procedural island ambience and synthesized gameplay sound cues.
- Updated Android version code/name and automated V1.01 Debug Release publishing.

## Core gameplay carried over from V1

- Solo, Duo, and Squad modes.
- Optional offline bot fill, up to 50 local match participants.
- Bot-disabled Solo training.
- Twelve original hero profiles with skill and ultimate categories.
- Procedural low-poly hero models and outfit variations.
- Third-person movement, virtual Android joystick, and touch camera look.
- Sarong-themed abstract short-range game action, cooldown, skills, and ultimate charge.
- HP, armor tiers, knockdown, revive, elimination, and match results.
- Dynamic shrinking safe zone and outside-zone pressure.
- Loot pickup, eight-slot inventory, healing, armor, speed and ultimate-support items.
- Twelve non-weapon support/utility item definitions.
- Team-aware minimap and safe-zone ring.
- Two rideable motor vehicles.
- Procedurally generated Nusantara island blockout with kampung, town, market, rice fields, coastal area, forest, hills and industrial district.
- Local profile, level/XP, coins, match record, wins, eliminations, rewards, replay.
- GitHub Actions project validation, gameplay smoke tests, Android Debug export, artifact upload, and GitHub Release.

## Match rules

- Up to 50 local participants in bot-filled offline matches; the lobby also offers smaller match sizes.
- Solo: zero HP immediately eliminates.
- Duo/Squad: zero HP enters knockdown; a teammate revive takes six seconds and restores 50 HP.
- Starting HP: 200.
- Armor tiers reduce abstract game damage by 15%, 30%, and 45%.
- No firearms, blades, or weapon equipment. Sarong-themed game actions and non-weapon utility tools remain the identity.

## Build and download from a phone

A push to `main` that changes game source, tests, export settings, documentation, or the workflow starts GitHub Actions:

1. Godot import and script validation.
2. Offline gameplay smoke tests, including progression, settings, minimap, loadouts, bot difficulty, configurable match sizes and 50-actor fill.
3. Android Debug APK export.
4. APK artifact upload and a V1.01 GitHub Release.

From an Android phone, open **Actions** and select the latest **PERANG SARUNG — Godot V1.01 Android Debug** run. When successful, download the APK from **Artifacts** or open its matching GitHub Release. You can also use **Actions → Run workflow** to request another build manually.

Expected APK name: `PERANG-SARUNG-V1.01-DEBUG.apk`

## Honest V1.01 boundary

V1.01 is still an **offline bot-match build**. Bots simulate local actors on one device. It is not an online multiplayer release with 50 human players.

The following require dedicated backend infrastructure, credentials, service deployment, and network testing and are **not implemented**: authoritative internet multiplayer servers, 50-human matchmaking, NAT traversal/relay, party/friends/clans, voice/text chat and moderation, cloud account/profile sync, server-side anti-cheat, ranked seasons, live events, online store purchases, and a connected battle pass.

The twelve hero appearances and Nusantara island are original procedural low-poly assets. They are playable blockout content, not final high-detail Blender hero meshes, production skeletal rigs/facial animation, bespoke animation packs, or fully authored final map art. V1.01 adds generated ambience and sound cues, not a complete recorded sound library. The Debug APK is for development/testing only; it is not a production-signed Play Store release, and it still needs physical-device testing across a wider Android device matrix.
