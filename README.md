# PERANG SARUNG

A mobile-first, cross-platform 3D battle royale project with an Indonesian identity and sarong-themed, non-graphic arcade gameplay.

## Project status

**Foundation in progress — not a finished game or release build.**

The connected repository was empty when development started. There were no existing character models or scenes to preserve. This first foundation adds the Unity project structure, core gameplay code, an automatically generated developer test arena, and a phone-friendly GitHub Actions build pipeline.

## Engine

- Unity **6000.3.30f1** (Unity 6.3 LTS patch line)
- Main platforms: Android first, then iOS and PC
- Code-first scene/bootstrap workflow: no manual scene assembly is required
- GitHub Actions is the intended cloud build machine, so a local PC is not required for routine repository editing

## Official match rules

- 50-player match target
- Solo, Duo, and Squad
- Bots are optional
- Safe zone shrinks dynamically
- Solo: reaching zero HP means immediate elimination
- Duo/Squad: reaching zero HP enters knockdown; a living teammate may revive
- Revive duration: 6 seconds
- HP after revive: 50
- Initial HP: 200
- Armor tiers: 15%, 30%, and 45% base damage reduction

All combat is represented as non-graphic game logic. The project intentionally has no firearms, blades, or real-world weapon equipment. Loot is limited to non-weapon utility, carry, observation, communication, and recovery items.

## Source layout

- `Assets/_Project/Scripts/Runtime`: match rules and runtime systems
- `Assets/_Project/Scripts/Editor`: automatic developer-scene and build setup
- `Assets/_Project/Tests`: lightweight edit-mode tests
- `.github/workflows`: cloud validation and Android build

## Build from a phone

1. Open the repository in GitHub.
2. Use **Actions** → **PERANG SARUNG — Android Debug Build** → **Run workflow**.
3. The workflow validates the repository even when Unity credentials are not present.
4. An actual APK build requires a Unity Personal `.ulf` license in the repository Actions secret named `UNITY_LICENSE`; `UNITY_EMAIL` and `UNITY_PASSWORD` are also required by GameCI. Never put license contents or account credentials in source files, issues, or chat.
5. After the license secrets are configured, run the workflow again. The APK is uploaded as an artifact and attached to a GitHub Release.

Unity Personal activation currently requires a Unity Hub activation step on a computer. If the owner only has a phone, a one-time activation by a trusted computer is still needed before Unity's cloud build can produce an APK. Editing this repository and running the non-Unity checks can be done from a phone.

## Current implementation boundary

This foundation does **not** claim that a 50-player online service, matchmaking, voice chat, anti-cheat, final Nusantara Island art, final hero character models, or a production-ready APK already exists. Those require subsequent implementation, assets, backend infrastructure, and verified builds. The generated arena is a developer test scene, not the final game map or character art.

## Development rule

Implement and test systems incrementally. Keep the original PERANG SARUNG identity, avoid copying Free Fire's protected characters/assets/UI, and do not mark features complete until they are implemented and tested.
