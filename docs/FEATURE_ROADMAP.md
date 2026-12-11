# PERANG SARUNG — implementation roadmap

This roadmap records the agreed product direction. A roadmap entry is not proof that a feature is implemented.

## Match rules

- 50-player target per match.
- Solo, Duo, and Squad modes.
- Optional bot fill.
- Dynamic shrinking safe zone.
- Solo: zero HP leads directly to elimination.
- Duo/Squad: zero HP enters knockdown; an eligible teammate can revive.
- Initial HP 200; revive time 6 seconds; revived HP 50.
- Armor tiers reduce game damage by 15%, 30%, and 45%.

## Implemented in this foundation

- Match mode and team-size rules.
- Numeric HP and armor state.
- Solo elimination and Duo/Squad knockdown transitions.
- Knockdown timeout and teammate revive transaction.
- Dynamic shrinking safe-zone simulation with zone pressure.
- Inventory capacity and non-weapon tool pickup data.
- Starter non-weapon tool catalog: medical kit, bandage, water bottle, backpack, compass, binoculars, signal marker, traditional hand fan, folding mat, and woven protector.
- Code-generated developer test arena and Android build entry point.

## Verification state

The source files and automated repository checks are committed. The GitHub Actions structure/manifest validation passed, but Unity compilation, Play Mode testing, and Android APK generation remain unverified because the Unity license secrets are not configured yet.

## Next implementation milestones

1. Character production: original hero designs, rigged meshes, animation controller, cosmetics, and character selection. The empty source repository had no existing character models to import.
2. Gameplay: responsive third-person mobile controls, interaction UI, match state machine, spectator flow, kill-free/non-graphic match feedback, and team result handling.
3. Loot and map: authored Nusantara Island regions, spawn tables, inventory UI, item effects, safe-zone presentation, and environment audio.
4. Multiplayer: dedicated authoritative server, 50-client capacity tests, matchmaking, parties, reconnect, replication, and server-side validation.
5. Social and live systems: friends, clans, chat, ranked, progression, missions, shop, battle pass, seasonal events, and reporting.
6. Vehicles and world simulation: vehicle physics, day/night, weather, NPC ambience, and performance streaming.
7. Release quality: Android profiling, device matrix, automated tests, crash reporting, accessibility, privacy review, and signed production builds.

## Design guardrails

- Preserve PERANG SARUNG's Indonesian identity.
- Do not include firearms, blades, or real-world weapon equipment.
- Keep the game's action stylized and non-graphic.
- Do not copy Free Fire's protected characters, assets, UI, names, or proprietary content. Use it only as a broad genre-completeness reference.
- Implement in small, testable increments and only mark a feature done after verification.
