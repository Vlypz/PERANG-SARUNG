# PERANG SARUNG V1 — scope and implementation status

## Engine
Godot 4.7.2 stable, Compatibility renderer, landscape Android Debug build.

## Implemented V1 offline systems
- Solo, Duo, Squad.
- Optional bot fill to 50 local match actors; bot-disabled mode is solo training.
- Team assignment for Solo, Duo, and Squad bot matches.
- Twelve original hero profiles with skill and ultimate categories.
- Procedural low-poly hero blockout visuals and outfit variants.
- Third-person movement, Android virtual joystick, and touch camera look.
- Mobile controls for action, skill, ultimate, revive, item use, and vehicle entry/exit.
- Abstract action damage, armor durability, HP, knockdown, revive, elimination.
- Basic bot target selection, movement, and game-action logic.
- Dynamic safe zone with phases and outside pressure.
- Loot, eight-slot inventory, healing, armor, movement, and ultimate-support items.
- Team-aware minimap and safe-zone display.
- Two rideable motor vehicles.
- Procedural Nusantara island districts and environmental props.
- Local profile, XP, coins, match statistics, rewards, result screen, and replay.
- GitHub Actions Godot validation, gameplay smoke tests, Android Debug export, artifact upload, and GitHub Release.

## Not included in V1 — requires separate infrastructure or production art
- Real internet multiplayer with 50 human clients.
- Dedicated authoritative server, global matchmaking, NAT traversal/relay, party and reconnect service.
- Friends, clans, voice chat, moderation, cloud profile sync and anti-cheat service.
- Ranked seasons, live event service, server-side economy, store purchases and battle pass.
- Final high-detail Blender character models, full skeletal rigging, facial animation and bespoke animation packs.
- Fully authored final Nusantara Island art, polished building interiors, vehicle models/handling polish and environmental audio.
- Verified performance on a broad device matrix and production release signing.

## Quality rule
A feature is complete only after its implementation and relevant tests pass. An Android APK is considered built only when GitHub Actions produces a non-empty APK artifact and a GitHub Release asset.
