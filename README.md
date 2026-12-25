# RESTRIKE

An original mobile tactical FPS prototype built with Godot 4.3.

## Current playable slice

- Procedurally assembled 3D training yard with lanes, cover, containers, supply crates and collision.
- Procedural sky, directional lighting, atmospheric fog and noise-based surface grain.
- First-person player controller with mouse look, WASD and sprint.
- Five training opponents with basic pursuit and close-range damage behavior.
- Three short enemy waves, target damage, eliminations and round timer.
- Hitscan practice rifle with a first-person weapon model and brief muzzle flash.
- Health, ammunition, reload and restart controls.
- Android touch controls for movement, look, fire, reload and jump.

## Controls

- Desktop: WASD to move, mouse to look, left mouse button to fire, Shift to sprint, Ctrl to crouch, R to reload, Space to jump.
- Android: drag on the left half to move, drag on the right half to look; use on-screen Fire, Reload, Jump, Sprint and Crouch buttons.

## Build

Open the project in Godot 4.3 and use the Android export preset. GitHub Actions builds an Android APK on pushes to `main` and uploads it as a workflow artifact. The artifact is named `RESTRIKE-Android-APK`.

## Roadmap

This is an early playable vertical slice, not a complete competitive shooter. Next milestones: custom high-quality character and weapon assets, animation, sound, weapon selection, team rounds, objective mode, map polish, optimization, and then authoritative online multiplayer with matchmaking.
