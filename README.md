# THE LAST SHADOW

Godot 4 third-person action-adventure prototype targeting Android and Windows.

## Current prototype systems
- Third-person player movement, sprint, jump and camera controls
- Melee and hitscan firearm combat
- Service pistol, assault rifle and combat shotgun with magazine/reserve ammo, reload and switching
- Procedural first-person weapon blockout models, firing recoil, muzzle flash and reload motion
- Field Armory inventory menu and mobile inventory/fire/reload/swap controls
- Character XP, levels, health rewards and bonus weapon damage
- Enemy AI states: idle, chase, attack wind-up and defeated
- Scaling enemy waves, enemy count HUD and timed next-wave loop
- Procedurally generated large test region with perimeter walls, buildings, trees and rocks
- Player/enemy health, weapon, ammo, level and wave HUD

## Run
1. Install Godot 4.3 or newer.
2. Import this repository folder in Godot.
3. Open and run `scenes/main.tscn` (or press F6/F5).

## Controls
- WASD: Move
- Shift: Sprint
- Space: Jump
- Mouse: Look
- Left mouse button: Fire
- F: Melee attack
- R: Reload
- E / Q: Next / previous weapon
- Tab: Open/close Field Armory
- Escape: Release mouse

## Development status
This remains an early gameplay prototype. World props and weapon models are procedural blockouts, not final art. The source has been committed to GitHub, but it has not been run through the Godot editor/runtime or device QA in this environment. The current world is a generated test region, not a production open world. Navigation meshes/pathfinding, online 16-player multiplayer, backend authentication/cloud saves, final animation/audio, QA, and Android/Windows release builds remain future milestones.
