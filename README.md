# PERANG SARUNG — V1.11 Android Debug

**Engine:** Godot 4.7.2 stable · **Renderer:** Compatibility · **Platform:** Android ARM64  
**App version:** 1.11 · **Build type:** Debug · **Game mode:** Offline bot match

PERANG SARUNG is an original Indonesian 3D battle-arena game. Its identity uses sarong-themed, non-graphic game actions and non-weapon utility items. Other battle-royale titles are broad genre references only; this project does not copy protected characters, assets, interface, branding, or code.

## V1.11 — realistic woven sarong and complete character animation

- Reworked the sarong front into a shaped, double-sided draped fabric panel with visible thickness, soft edges, layered folds, embroidered hem and small stitch details.
- Kept the woven PBR surface and extended the character armature with a dedicated sarong-tail bone. The cloth now has secondary motion during walking, running, sprinting, jumping, landing, dodging and sarong action animations.
- Added a dedicated looping Guard animation with a readable raised-arm defensive pose. Player and bot character rigs now switch into Guard while the existing guard state is active.
- The 12 Blender-generated heroes all receive the same cloth geometry and animation set. Smoke tests check the exported cloth bone and Guard clip on every hero.

## V1.10 — living island residents and daily routines

- Added 12 interactive local residents across Kampung Nusantara, Pasar Rakyat, sawah, coastal pier and the town district. Each uses a Blender-rigged hero model and has an overhead name/occupation label.
- Residents follow offline waypoint routines between home, work points and social stops. Daytime schedules include market vending, rice-field work, coastal/fishing activity, courier errands and village/town walks; at night they return toward their home points and rest.
- Each resident has role-specific dialogue. Walk within interaction range and press INTERAKSI to talk; the HUD shows the nearby resident prompt.
- Residents use walking and talk animation states and respond by turning toward the player. They remain ambient civilians: they do not join the combat roster, do not count toward the 50 match participants and do not attack players.
- NPC navigation uses authored district routes rather than a full navigation-mesh pathfinding system. The population is local/offline and requires no server.

## V1.09 — dynamic tropical weather and rare supply drops

- The Nusantara island now cycles through clear skies, drizzle, tropical downpours and coastal mist. Rain is rendered with a mobile-tuned particle system around the active player; fog density, ambient light and sunlight adapt to each weather state.
- Tropical storms include short, random lightning flashes. Weather transitions work alongside the existing ten-minute day/night cycle rather than replacing it.
- A logistics plane event now warns players ten seconds before a supply drop lands. Each drop creates a detailed red-and-gold 3D crate, a pulsing red beacon and a tall visible signal beam.
- Every drop releases four rare pickups: a premium healing kit, premium woven armor, a tactical signal marker and an energy drink. The first drop arrives after 70 seconds, with later drops scheduled during the match.
- Supply crates expire automatically, drops are cleared when a match restarts, and the event runs in offline Solo, Duo and Squad matches.

## V1.08 — deeper combat, tactical bots and living island

- Sarong combat now chains three distinct attacks with separate damage, reach, stamina cost and recovery timing. The hit check uses range and a forward-facing arc, so attacks no longer connect indiscriminately behind the character.
- Added the DODGE control: a directional dash with a short invulnerability window, stamina cost and recovery cooldown.
- Added the TANGKIS control: a short front-facing guard that reduces incoming damage when the attacker is in front.
- Bot combat now uses the same combo action system as the player, circles and strafes at engagement range, changes attack rhythm by difficulty and may defend when its health is low.
- Added dedicated Blender clips for SarungCombo2, SarungCombo3 and Dodge. All 12 heroes now have 23 exported animation clips, including the new Guard state.
- Camera framing moves to a right-shoulder third-person view, with smoother follow response and wider FOV while sprinting or dodging.
- The island now has a ten-minute day/night lighting cycle that changes sun direction, light warmth, sky intensity, ambient light and fog colour.
- Added Android touch controls for dodge and directional guard while keeping the existing joystick, sprint, jump, skill, ultimate, inventory and interaction controls.

## V1.07 — movement, swimming, enterable homes and visual upgrades

- Improved animation crossfades and movement acceleration for less rigid running and direction changes.
- Added dedicated death, swim-idle and swim-stroke clips to each Blender-rigged hero.
- The river and sea now use an animated water shader and swim volumes; players get buoyancy and directional swimming, with jump input acting as a swim stroke.
- Fourteen village/coastal houses use separate wall collisions and real doorway openings. The new INTERAKSI control swings each hinged door smoothly.
- Blender exports a furnished interior GLB with bedroom, living, dining and kitchen furniture; the same authored asset is instantiated inside each enterable home.
- Blender renders one 512×512 portrait from each matching hero model. The lobby selection card displays the selected hero's own rendered portrait.

## V1.06 — character motion, gameplay and world pass

### 1. Character models and animation
- Twelve separate Blender-generated hero models with 23-bone armatures, skinned meshes, facial geometry and distinct outfits.
- PBR woven fabric materials and additional sarong diamond/hem details.
- Twenty-two exported clips per hero, including Idle, Walk, Run, Sprint, Jump, Fall, Land, Revive, Victory, SarungAction, SarungCombo2, SarungCombo3, Dodge, Skill, Ultimate, Hit, Knockdown, Death, SwimIdle, Swim, Blink and Talk.
- The game selects locomotion, airborne, landing, action, revive, victory, death and swim clips from actual player/bot state.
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

## V1.06 — environment, characters and mobile presentation

- Android launches in landscape orientation. Running the project with Godot Play still starts its configured main scene; the first visible game screen is the lobby, and the match waits for the Start button.
- 26 vegetation GLBs, 21 city building GLBs and 72 road/traffic prop GLBs from a pinned GitHub source commit are imported. 21 of the buildings replace the city/industrial blockout buildings, with collision volumes retained.
- Seven 2K PBR surface sets are used for terrain, fields, asphalt, brick, concrete, road surfaces and industrial metal. Verified JPEG PBR maps retain their original compressed bytes in runtime data files and are decoded to 512px on mobile / 1024px on desktop to limit texture memory.
- The 2K HDR sky provides environment lighting; V1.08 varies its energy and the island lighting across the day/night cycle. Imported trees, bushes, ferns, flowers, rocks and plants are distributed over forest, farm and coast districts.
- A 2,800-instance grass field bends continuously with wind and reacts around the moving grounded player using a GPU vertex shader. It is a visual deformation effect, not a physical vegetation simulation.
- The mobile HUD uses rounded dark-glass panels and updated button states for landscape touch play.
- The Blender hero generator adds smoother facial meshes and improved physically based skin response. Characters remain stylized/semi-realistic original game models, not photoreal scanned humans or motion-captured actors.
- The asset fetcher pins the source Git commit and verifies every source file's byte size and Git blob SHA before import. Source credits are in `assets/world/ASSET_CREDITS.md`.

## Existing offline match systems
- Solo, Duo and Squad.
- Optional bots with 12, 24, 36 or 50 local participants.
- Three bot difficulties and bot-free Solo training.
- Dynamic shrinking safe zone, loot, eight-slot inventory, armor and healing.
- Two rideable motorbikes, minimap, profile, XP, coins, career stats, missions, achievements, settings and match results.

## Build from a phone

GitHub Actions installs Blender/NumPy, regenerates the 12 hero models, imports them into Godot, runs rig/animation/gameplay tests, commits updated assets, exports the Android ARM64 Debug APK and publishes a release.

From an Android phone, open the repository's **Actions** tab and select the latest **PERANG SARUNG — Godot V1.10 Android Debug** run. After success, download the APK from **Artifacts** or open its matching GitHub Release.

Expected APK name: `PERANG-SARUNG-V1.10-DEBUG.apk`

## Honest project boundary

V1.08 adds a substantial combat and presentation pass, but it is not the complete planned game. Characters are stylized Blender-generated models with real rigs and animation clips; they are not yet photoreal hand-sculpted production meshes, motion-captured animation or facial blend-shape performances. The map and its buildings are still procedural blockout/detail geometry, not a fully authored open world with enterable interiors. Vehicle models and audio remain procedural game assets.

Internet multiplayer with up to 50 human players, authoritative dedicated servers, matchmaking, relay/reconnect, parties/friends/clans, chat/moderation, cloud save, server-side anti-cheat, ranked seasons, live events, online purchases and connected battle pass are not implemented. Those systems require backend infrastructure and cross-device network testing.

The Debug APK is for development/testing, not production Play Store signing. It still needs installation and performance testing on physical Android devices.


**V1.10 package-size gate:** GitHub Actions only publishes the Debug APK when its measured size exceeds 100 MiB and confirms the runtime PBR asset files are present inside the exported PCK.
