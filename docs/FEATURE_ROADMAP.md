# PERANG SARUNG — V1.02 implementation status

## Workstream 1 — Heroes and animation
- Twelve original character profiles with skill and ultimate definitions.
- Articulated procedural hero rig: torso/head pivots, segmented arms and legs, elbows, knees, hands, shoes, sarong, hair variants, and outfit details.
- Procedural idle, running, jumping, attack, skill, ultimate, hit-reaction, and knocked-down/eliminated poses.
- Both the local character and bots trigger the correct action animation hooks.
- Lobby character selector shows role, skill, and ultimate details.

## Workstream 2 — Nusantara world
- Existing procedural regions: kampung, town, market, rice fields, coast, forest, hills, and industrial area.
- New building facade details, river, stone riverbanks, three wooden footbridges, village fence lines, market props, street lamps, coastal pier, fishing boat, and coconut palms.
- Fog and distance atmosphere improvements.
- All new map geometry is runtime-generated. Final authored Blender map assets and complete building interiors remain future work.

## Workstream 3 — Combat and game feel
- Sarong-themed close-range action starts a visible attack pose.
- Skills and ultimates use dedicated body poses and an expanding visual ring.
- Damaged actors play a hit reaction and show floating damage feedback.
- Existing health/armor, knockdown/revive, elimination, bots, loot, safe zone, vehicles, and results remain integrated.
- No firearm, blade, explosive, or weapon equipment implementation.

## Workstream 4 — UI, progression, and integration
- Hero ability information appears in the lobby when a character is selected.
- Offline Solo/Duo/Squad, optional bot fill, participant size, bot difficulty, loadouts, minimap, missions, achievements, settings, career tracking, and results remain available.
- CI smoke tests cover the new rig and animation hooks, map details, hero info panel, and existing core systems.

## Not yet implemented
- High-detail Blender hero models, exported production skeletal rigs, facial blend-shapes, motion-captured or bespoke final animation packs.
- Final authored terrain, buildings/interiors, materials, foliage, vehicle assets, recorded environmental audio/music and full optimization pass.
- Online multiplayer with up to 50 human players, authoritative server, matchmaking, NAT traversal/relay, reconnect, party/friends/clans, voice/text chat and moderation, cloud save, server-side anti-cheat, ranked seasons, online leaderboards, events, purchases, connected battle pass.
- Production signing and broad physical-device QA.

## Definition of done
A feature is complete only when implementation is connected to the game and the relevant automated tests pass. An APK is built only when GitHub Actions produces a non-empty APK artifact and a GitHub Release asset. A successful cloud build does not substitute for installation and playtesting on physical Android devices.
