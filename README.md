# THE LAST SHADOW

Godot 4 third-person action-adventure prototype targeting Android and Windows.

## Current prototype
- Third-person player capsule and follow camera
- WASD movement, sprint, jump and mouse look
- Melee attack and hitscan firearm combat
- Three selectable weapons: service pistol, assault rifle and combat shotgun
- Per-weapon magazine and reserve ammunition, reload and weapon switching
- Procedurally assembled first-person weapon meshes with firing recoil, muzzle flash and reload motion
- Field Armory inventory menu with selectable weapon slots
- Enemy chase AI, attack range and cooldown
- Player/enemy health, weapon and ammunition HUD
- Mobile joystick, camera touch area, fire, reload, swap and inventory controls
- Small 3D test arena generated at runtime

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
This is an early gameplay prototype. Weapon visuals are procedural blockout meshes and placeholder animations, not final production assets. The project has not yet been run or exported in a Godot runtime in this environment. Online 16-player multiplayer, backend authentication/cloud saves, final art/audio, QA and Android/Windows release builds remain future milestones.
