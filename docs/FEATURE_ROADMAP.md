# PERANG SARUNG — V1.01 scope and implementation status

## Engine and target
Godot 4.7.2 stable, Compatibility renderer, Android ARM64 Debug build. App version 1.01 (version code 2).

## Implemented offline systems

### Match and gameplay
- Solo, Duo, Squad, and bot-free solo training.
- Configurable offline match size: 12, 24, 36, or 50 local participants.
- Three bot difficulty levels affecting movement and abstract action cadence/damage.
- Team assignment for Solo, Duo, and Squad.
- Twelve original hero profiles with skill and ultimate categories.
- Third-person movement, connected Android virtual joystick, touch camera look, and persistent camera sensitivity.
- Sarong-themed abstract short-range game action; no real-world weapon instructions or weapon equipment.
- HP, armor durability, knockdown, revive, elimination, match results, and match replay.
- Improved bot support: skill/ultimate use and attempted teammate revives.
- Dynamic safe zone with phases and outside pressure.
- Loot, eight-slot inventory, selectable starter loadouts, healing, armor, speed, and ultimate-support items.
- Working team-aware minimap and safe-zone display.
- Two rideable motor vehicles.
- Procedural Nusantara island blockout with kampung, town, market, rice fields, coastal area, forest, hills, and industrial district.

### Persistence and player experience
- Local player profile, level/XP, coins, match statistics, wins, eliminations, best placement, best match eliminations, and damage dealt.
- Four persistent offline missions with manually claimable XP/coin rewards.
- Seven persistent offline achievements with one-time rewards.
- Local settings persistence for camera sensitivity, master volume, and graphics/frame-rate preset.
- Original runtime-generated ambience and synthesized action, skill, pickup, match-start, and match-end sound cues.

### Build and quality
- GitHub Actions Godot validation and smoke tests.
- Android ARM64 Debug APK export, artifact upload, and versioned GitHub Release.
- Smoke tests cover match rules, progression and rewards, settings, minimap creation, starter loadouts, selectable participant counts, bot difficulty, and the 50-actor limit.

## Not implemented — external infrastructure or production art required

- Internet multiplayer with up to 50 human clients.
- Dedicated authoritative server, matchmaking service, NAT traversal/relay, reconnect service, party formation, and cross-device synchronization.
- Friends, clans, text/voice chat, moderation, cloud account/profile sync, and server-side anti-cheat.
- Ranked seasons, online leaderboards, live events, server-side economy, purchases, and connected battle pass.
- Final high-detail Blender character meshes, production skeletal rigs, facial animation, and bespoke animation packs.
- Fully authored final Nusantara Island environment art, polished building interiors, final vehicle models/handling, and recorded environmental/music libraries.
- Production signing and broad physical-device performance verification.

## Release quality rule

A feature is complete only when its implementation is connected to the game and relevant automated checks pass. An Android APK is considered built only when GitHub Actions produces a non-empty APK artifact and a GitHub Release asset. A successful cloud build does not substitute for installation and gameplay testing on physical Android devices.
