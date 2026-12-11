# PERANG SARUNG — V1.03 implementation status

## Workstream 1 — Hero models, rigs and animation
- Twelve separate original Blender-generated hero GLB models are committed under `assets/characters/`.
- Each imported model has a 23-bone armature and a skinned combined mesh with per-part vertex groups.
- Facial geometry includes eye whites, iris, pupils, brows, eyelids, nose, mouth, jaw and chin.
- Distinct hair silhouettes, hero palettes, outfit gear and woven sarong details differentiate the twelve profiles.
- Procedural PBR fabric grain and bump texture are applied to shirt, trousers and sarong materials.
- Nine imported actions per character: Idle (with blink keys), Run, SarungAction, Skill, Ultimate, Hit, Knockdown, Blink and Talk.
- `HeroVisual` loads the character's actual GLB and selects animation clips from local-player/bot states.
- Lobby includes a lit, rotating SubViewport preview using the chosen hero's imported GLB.
- Editable Blender source files for the 12 heroes are archived in `assets/characters/PERANG_SARUNG_BLENDER_SOURCES.zip`.
- CI regenerates assets with Blender, validates all 12 rigs/animation clips through Godot, commits the assets and builds Android APK.

## Workstream 2 — Nusantara world
- Existing procedural regions: kampung, town, market, rice fields, coast, forest, hills and industrial area.
- Added building facade details, river, stone riverbanks, wooden footbridges, village fences, market props, street lamps, coastal pier, fishing boat and coconut palms.
- Fog and distance atmosphere improvements.
- Final authored terrain, building interiors, detailed foliage and vehicle meshes remain future work.

## Workstream 3 — Combat and game feel
- Sarong-themed action, skills and ultimate use imported character animation clips.
- Damaged actors play hit reaction; floating damage values provide feedback.
- Existing HP/armor, knockdown/revive, elimination, bots, loot, safe zone, vehicles and results remain integrated.
- No firearm, blade, explosive or weapon-equipment implementation.

## Workstream 4 — UI, progression and integration
- Character lobby has 3D live preview, hero role, skill and ultimate.
- Offline Solo/Duo/Squad, bot fill, match size, difficulty, loadouts, minimap, missions, achievements, settings, career stats and results remain available.
- Smoke tests cover all twelve Blender models, 23-bone rigs, nine animation clips per model, lobby preview, map detail layer and existing game systems.

## Not yet implemented
- Photoreal hand-sculpted production hero meshes, final topology polish, detailed facial blend-shapes, facial capture and motion-captured final animation packs.
- Final authored Nusantara terrain/buildings/interiors, production vehicle assets, recorded environmental/music libraries and final optimization.
- Internet multiplayer up to 50 human players, authoritative server, matchmaking, NAT relay/reconnect, social systems, chat/moderation, cloud save, anti-cheat, ranked seasons, events, online purchases and connected battle pass.
- Production signing and broad physical-device QA.

## Definition of done
A feature is complete only when implementation is connected to the game and relevant automated checks pass. An APK is built only when GitHub Actions produces a non-empty APK artifact and a GitHub Release asset. A successful cloud build does not substitute for installation and playtesting on physical Android devices.
