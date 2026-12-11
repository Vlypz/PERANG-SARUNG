# PERANG SARUNG — V1.02 Android Debug

**Engine:** Godot 4.7.2 stable · **Renderer:** Compatibility · **Platform:** Android ARM64  
**App version:** 1.02 · **Build type:** Debug · **Game mode:** Offline bot match

PERANG SARUNG is an original Indonesian 3D battle-arena game. Its identity uses sarong-themed, non-graphic game actions and non-weapon utility items. Other battle-royale games are broad genre references only; this project does not copy protected characters, assets, interface, branding, or code.

## V1.02 workstreams

### 1. Hero characters and animation
- Twelve original character profiles, with a selectable hero role, skill, and ultimate.
- New articulated procedural 3D rig with separate torso, head, upper/lower arms, hands, legs, knees, shoes, sarong, and outfit details.
- Procedural idle breathing, run cycles, arm/leg swing, jump pose, hit reaction, sarong movement, action animation, skill pose, ultimate pose, and knockdown/eliminated pose.
- The animation hooks are used by both the local player and offline bots.
- Lobby character selection now displays the chosen hero's role, skill, and ultimate.

### 2. Nusantara map and environment
- Expanded procedural island dressing: detailed building doors/windows, river and stone banks, three wooden crossings, village fences, market props, street lamps, a coastal pier, fishing boat, and coconut palms.
- Existing districts remain: kampung, town, market, rice fields, coast, forest, hills, and industrial area.
- Improved distance atmosphere with environment fog and warm decorative lighting.
- The island remains a procedural blockout/art pass; the additions are original runtime-generated geometry, not final authored Blender environment assets.

### 3. Combat and gameplay feedback
- Sarong action, skills, and ultimate now trigger distinct character poses and an ability ring.
- Damage feedback uses floating damage values; hit reactions are triggered for damaged actors.
- Existing HP, armor, knockdown, revive, elimination, dynamic safe zone, loot, inventory, vehicles, and bot behaviours remain connected.
- No firearms, blades, explosives, or real-world weapon equipment are included.

### 4. Player experience and integration
- Character selection exposes character abilities before a match.
- Existing Solo, Duo, Squad, bot difficulty, participant count, starter loadouts, local settings, minimap, persistent profile, offline missions, achievements, match results, and replay remain available.
- CI tests now check the articulated character hierarchy, animation hooks, map detail layer, hero info panel, and existing game systems.

## Existing offline match systems
- Solo, Duo, and Squad.
- Optional bot fill with 12, 24, 36, or 50 local participants.
- Bot-free Solo training.
- Three bot difficulty levels.
- Dynamic shrinking safe zone.
- Eight-slot inventory, healing, armor, speed and ultimate-support items.
- Two rideable motor vehicles.
- Local profile, XP, coins, career statistics, four offline missions, and seven achievements.

## Build and download from a phone

A push to `main` that changes game source, tests, export settings, documentation, or the workflow starts GitHub Actions:

1. Godot import and script validation.
2. Offline gameplay smoke tests.
3. Android ARM64 Debug APK export.
4. APK artifact upload and versioned GitHub Release.

From an Android phone, open **Actions** and select the latest **PERANG SARUNG — Godot V1.02 Android Debug** run. When successful, download the APK from **Artifacts** or open its matching GitHub Release.

Expected APK name: `PERANG-SARUNG-V1.02-DEBUG.apk`

## Honest V1.02 boundary

V1.02 expands the offline playable project and does not claim the planned full game is complete. It still uses procedural character meshes and runtime animation rather than final high-detail Blender character models, production motion-captured animation, or finished facial animation. The map is still a procedural blockout with additional dressing, not a final authored open-world environment.

Internet multiplayer with up to 50 human players, authoritative dedicated servers, matchmaking, NAT traversal/relay, reconnect service, parties/friends/clans, chat/moderation, cloud save, server-side anti-cheat, ranked seasons, live events, online purchases, and connected battle pass are not implemented. Those need backend infrastructure, credentials, deployment, and network testing.

The Debug APK is for development/testing, is not a production-signed Play Store release, and still requires installation and performance testing on physical Android devices.
