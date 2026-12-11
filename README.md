# PERANG SARUNG — V1.03 Android Debug

**Engine:** Godot 4.7.2 stable · **Renderer:** Compatibility · **Platform:** Android ARM64  
**App version:** 1.03 · **Build type:** Debug · **Game mode:** Offline bot match

PERANG SARUNG is an original Indonesian 3D battle-arena game. Its identity uses sarong-themed, non-graphic game actions and non-weapon utility items. Other battle-royale games are broad genre references only; this project does not copy protected characters, assets, interface, branding, or code.

## V1.03 character-art upgrade

- Twelve separate original hero models authored by a Blender generation pipeline and imported as Godot-ready GLB scenes.
- Each hero has a 23-bone armature, skinned mesh, unique outfit palette, hair silhouette, accessories and sarong details.
- Facial construction includes eyes, iris/pupils, brows, eyelids, jaw and mouth geometry.
- The clothing materials use procedural PBR fabric grain and bump detail for shirt, trousers and sarong cloth.
- Nine animation clips are exported per hero: Idle (with an idle blink), Run, SarungAction, Skill, Ultimate, Hit, Knockdown, Blink and Talk.
- The local player and bots load the same imported Blender hero assets. Action, skill, ultimate, hit and knockdown states select the matching imported clip.
- The lobby has a rotating, lit 3D preview of the selected hero and shows its role, skill and ultimate.
- Editable Blender source projects for all 12 heroes are included in `assets/characters/PERANG_SARUNG_BLENDER_SOURCES.zip`. The individual GLB files in `assets/characters/` are what the game imports.

These are original stylized 3D game characters with actual armatures and animation data—not the old primitive-only character blockouts. They are not yet photorealistic hand-sculpted production characters, motion-captured animation, facial blend-shapes, or likenesses of any external reference photos that are not present in this repository.

## Other integrated workstreams

### Nusantara map and environment
- Procedural island dressing includes building facade doors/windows, river and stone banks, three wooden crossings, village fences, market props, street lamps, coastal pier, fishing boat and coconut palms.
- Existing districts: kampung, town, market, rice fields, coast, forest, hills and industrial area.
- Atmosphere uses environment fog and warm decorative lighting.
- The map is still a procedural blockout with added original props, not the final authored environment art or fully modeled interiors.

### Combat and gameplay
- Sarong-themed close-range action, character skills and ultimate.
- Imported animation clips, ability ring feedback, hit reactions and floating damage values.
- Health, armor, knockdown/revive, elimination, dynamic safe zone, loot, inventory, vehicles and bots remain connected.
- No firearms, blades, explosives or real-world weapon equipment.

### UI, progression and integration
- Live 3D hero preview and hero ability information in the lobby.
- Solo, Duo and Squad; optional offline bot fill; participant sizes 12/24/36/50; three bot difficulties; starter loadouts.
- Minimap, local profile, XP, coins, career stats, offline missions, achievements, settings, results and replay.

## Blender asset generation

GitHub Actions installs Blender and NumPy, generates the 12 hero GLBs and editable Blender source archive, imports the GLBs through Godot, runs smoke tests, commits the character assets, builds the Android Debug APK and publishes a GitHub Release.

## Build and download from a phone

A push to `main` that changes game source, tests, export settings, docs or the workflow starts GitHub Actions:

1. Generate 12 Blender hero models, rigs and animation clips.
2. Import all GLB assets into Godot and run script validation and gameplay smoke tests.
3. Commit generated character assets and upload the source asset bundle.
4. Export Android ARM64 Debug APK, upload artifact and publish a release.

From an Android phone, open **Actions** and select the latest **PERANG SARUNG — Godot V1.03 Android Debug** run. When successful, download the APK from **Artifacts** or open its matching GitHub Release.

Expected APK name: `PERANG-SARUNG-V1.03-DEBUG.apk`

## Honest V1.03 boundary

V1.03 advances the character art pipeline and offline playable project; it is not the finished full game. The characters are Blender-generated stylized assets with actual rigging and animation clips, but still need a further hand-authored polish pass, refined mesh topology, facial blend-shapes, and device-side animation/performance QA. The island remains procedural; final authored map assets, building interiors, complete vehicle modeling and recorded audio libraries remain future work.

Internet multiplayer with up to 50 human players, authoritative dedicated servers, matchmaking, NAT traversal/relay, reconnect, parties/friends/clans, chat/moderation, cloud saves, server-side anti-cheat, ranked seasons, live events, online purchases and connected battle pass are not implemented. These require backend infrastructure and network testing.

The Debug APK is for development/testing, not a production-signed Play Store release. It still needs installation and performance testing on physical Android devices.
