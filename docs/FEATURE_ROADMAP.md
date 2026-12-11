# PERANG SARUNG — Godot implementation roadmap

## Engine decision

Official project engine: **Godot 4.7.2 stable**, using the Compatibility renderer for broad Android device support. Godot 4.8 is still a release candidate as of 11 December 2026, so the stable 4.7.2 line is pinned for reproducible builds. Official release archive: https://godotengine.org/download/archive/

## Official match decisions

- 50-player target.
- Solo, Duo, Squad.
- Bots optional.
- Dynamic shrinking safe zone.
- Solo: zero HP means immediate elimination.
- Duo/Squad: zero HP means knockdown; teammate revive takes six seconds.
- Revived HP: 50.
- Starting HP: 200.
- Armor tiers: 15%, 30%, and 45% abstract game damage reduction.
- No firearms, blades, or weapon equipment. Keep the sarong theme.

## Implemented in the Godot foundation

- Godot project, main scene, and code-generated 3D arena.
- Two original procedural starter hero blockout models (Bima and Sari).
- Keyboard and virtual joystick movement.
- HUD with Solo/Duo/Squad selection, bot toggle, action, revive, and healing-item buttons.
- Abstract HP and armor logic.
- Solo elimination and Duo/Squad knockdown transitions.
- Knockdown timeout and six-second teammate revive.
- Dynamic safe-zone shrink and zone pressure.
- Loot pickups and ten non-weapon tool/support item types.
- Android export preset and GitHub Actions pipeline.

## Next milestones

1. Upgrade both starter hero blockout models to high-quality original hero-style 3D characters with proper rigs, facial expressions, animation controllers, cosmetics, and skill/ultimate presentations.
2. Create the full Nusantara Island environment: villages, town, market, rice fields, coast, forest, hills, industrial area, interiors, and optimized LODs.
3. Complete gameplay: sarong-themed action animations, movement polish, full inventory, equipment progression, interaction system, match flow, results, and spectator mode.
4. Implement optional bots with better navigation, loot use, and team behavior.
5. Add dedicated authoritative multiplayer supporting 50 clients, matchmaking, party, reconnect, replication, and server validation.
6. Add vehicles, weather, day/night, dynamic events, audio, and environment interactions.
7. Add account profile, friends, guild, text/voice communication, ranked, missions, battle pass, shop, and seasonal events.
8. Perform device profiling, performance optimization, QA, privacy/security review, and signed release preparation.

## Development quality rules

- Build systems incrementally and keep code testable.
- Do not label a feature complete until it is implemented and tested.
- Preserve the Indonesian identity of PERANG SARUNG.
- Do not copy Free Fire's protected designs, characters, assets, or UI.
- Keep action stylized and non-graphic.
- Treat the current arena and hero blockouts as development assets, not final art.
