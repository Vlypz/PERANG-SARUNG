# PERANG SARUNG — V1.04 implementation status

## 1. Character models and animation
- Twelve Blender-generated GLB hero models, with editable .blend source archive.
- 23-bone armatures, skinned mesh, facial geometry, unique hair/outfit variations and woven PBR clothing.
- Additional sarong motif/hem geometry.
- Sixteen clips per hero: Idle, Walk, Run, Sprint, Jump, Fall, Land, Revive, Victory, SarungAction, Skill, Ultimate, Hit, Knockdown, Blink and Talk.
- Player/bot motion states drive imported clips. Match victory plays the hero victory pose.
- Lobby preview continues to display actual imported model assets.

## 2. Gameplay controls
- Added mobile Jump and hold-to-Sprint controls plus keyboard Space/Shift.
- Stamina costs for jump and sprint, drain while sprinting and delayed regeneration.
- Sprint speed multiplier and sprint-aware camera FOV/distance.
- Third-person camera raycast adjusts the camera when obstacles are between focus and desired position.
- Jump, landing, sprint, revive and vehicle actions use connected sound cues.

## 3. Nusantara environment
- Existing districts: kampung, town, market, rice fields, coast, forest, hills and industrial.
- Village houses gain ridges, eaves, veranda posts/rails/steps and awnings.
- Town buildings gain upper-floor windows, sunshades and AC housings.
- More market/town furniture, bus stop, rice irrigation channels, paths, scarecrow, beach umbrellas, kiosk and grass clusters.
- Previously added river, footbridges, fences, lighting, pier, boat, palms and district markers remain integrated.

## 4. Vehicles
- Motorbikes have added fairings, tank, seat/rear cowl, footrests, mudguards, mirrors, head/tail lamps, indicators, exhaust and metallic rim/hub details.
- Wheels animate with speed; steering controls handlebar and lean angle.

## Verification target
CI smoke tests check all 12 Blender models and sixteen clips, rig bone count, facial animation, mobile stamina meter, sprint/jump physics, vehicle details, map additions, offline 50-player bot fill, 24-player match, loadouts, progression and lobby preview.

## Still future work
- Hand-sculpted production hero meshes, final topology polish, facial blend-shapes and motion-captured animation.
- Final authored island terrain/buildings/interiors, production vehicle assets, recorded environment audio/music, performance/LOD/occlusion work and broad device QA.
- Internet multiplayer up to 50 human players, server-authoritative simulation, matchmaking, relay/reconnect, social systems, chat/moderation, cloud saves, anti-cheat, ranked seasons, live events, online purchases and connected battle pass.
- Production signing and physical-device QA.

## Definition of done
A feature is done only after it is connected to gameplay and relevant tests pass. An APK is shared only after a non-empty Android artifact and a GitHub Release asset are verified. Cloud smoke tests do not replace physical device installation/playtesting.
