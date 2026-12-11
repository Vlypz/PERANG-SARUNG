# PERANG SARUNG — V1.04 Android Debug

**Engine:** Godot 4.7.2 stable · **Renderer:** Compatibility · **Platform:** Android ARM64  
**App version:** 1.04 · **Build type:** Debug · **Game mode:** Offline bot match

PERANG SARUNG is an original Indonesian 3D battle-arena game. Its identity uses sarong-themed, non-graphic game actions and non-weapon utility items. Other battle-royale titles are broad genre references only; this project does not copy protected characters, assets, interface, branding, or code.

## V1.04 — character motion, gameplay and world pass

### 1. Character models and animation
- Twelve separate Blender-generated hero models with 23-bone armatures, skinned meshes, facial geometry and distinct outfits.
- PBR woven fabric materials and additional sarong diamond/hem details.
- Sixteen exported clips per hero: Idle, Walk, Run, Sprint, Jump, Fall, Land, Revive, Victory, SarungAction, Skill, Ultimate, Hit, Knockdown, Blink and Talk.
- The game selects locomotion, airborne, landing, action, revive, victory and facial animation clips from actual player/bot state.
- Lobby 3D hero preview remains available with idle rotation and optimized hidden rendering.
- Editable Blender source archive: `assets/characters/PERANG_SARUNG_BLENDER_SOURCES.zip`.

### 2. Touch gameplay and movement
- Mobile Jump button and keyboard Space.
- Hold-to-sprint button and keyboard Shift.
- Stamina drains during sprint/jump and regenerates after a short recovery delay.
- Sprint is faster than normal movement and changes the camera's follow distance/FOV.
- Third-person camera uses a collision ray to reduce clipping through nearby obstacles.
- Jump, landing, sprint, revive and vehicle interactions have matching procedural sound cues.

### 3. Nusantara environment upgrade
- Existing kampung, town, market, rice fields, coast, forest, hills and industrial regions.
- Kampung homes have roof ridges, eaves, veranda posts, rails, steps and awnings.
- City buildings have upper windows, sunshades and AC units.
- Added market/town benches, bus stop, rice irrigation channels, footpaths, scarecrow, beach umbrellas, kiosk and grass clusters.
- Existing river, footbridges, street lighting, pier, fishing boat and coconut palms remain.
- World remains runtime-generated procedural geometry; final authored terrain/buildings/interiors remain future art work.

### 4. Vehicles and visual/audio feedback
- Motorbikes now have layered fairings, fuel tank, rear cowl, footrests, mirrors, mudguards, headlamp, tail lamp, indicators, exhaust, alloy rims and hubs.
- Wheels rotate with speed, steering responds, and the bike leans into turns.
- Character victory animation is played on a match win.
- Jump, landing, sprint, revive and vehicle sounds are connected to gameplay events.

## Existing offline match systems
- Solo, Duo and Squad.
- Optional bots with 12, 24, 36 or 50 local participants.
- Three bot difficulties and bot-free Solo training.
- Dynamic shrinking safe zone, loot, eight-slot inventory, armor and healing.
- Two rideable motorbikes, minimap, profile, XP, coins, career stats, missions, achievements, settings and match results.

## Build from a phone

GitHub Actions installs Blender/NumPy, regenerates the 12 hero models, imports them into Godot, runs rig/animation/gameplay tests, commits updated assets, exports the Android ARM64 Debug APK and publishes a release.

From an Android phone, open the repository's **Actions** tab and select the latest **PERANG SARUNG — Godot V1.04 Android Debug** run. After success, download the APK from **Artifacts** or open its matching GitHub Release.

Expected APK name: `PERANG-SARUNG-V1.04-DEBUG.apk`

## Honest V1.04 boundary

V1.04 improves the playable offline experience and character/world presentation, but it is not the complete planned game. Characters are stylized Blender-generated models with real rigs and animation clips; they are not yet photoreal hand-sculpted production meshes, motion-captured animation or facial blend-shape performances. The map and its buildings are still procedural blockout/detail geometry, not a fully authored open world with enterable interiors. Vehicle models and audio remain procedural game assets.

Internet multiplayer with up to 50 human players, authoritative dedicated servers, matchmaking, relay/reconnect, parties/friends/clans, chat/moderation, cloud save, server-side anti-cheat, ranked seasons, live events, online purchases and connected battle pass are not implemented. Those systems require backend infrastructure and cross-device network testing.

The Debug APK is for development/testing, not production Play Store signing. It still needs installation and performance testing on physical Android devices.
