# STARWAKE

You are in the chair. Mouse-only cockpit fighter. Fly a teal/amber nebula corridor and dodge rocks.

## Run on Windows (Godot 4)

1. Install **Godot 4.3+** (4.7.x is what this was built against).
2. Open Godot → **Import** → select `project.godot`.
3. Press **F5**.

Export `.exe`: Project → Export → **Windows Desktop** (preset in `export_presets.cfg`, x86_64, embed PCK). One click if export templates are installed. Do not use a web/HTML5 build.

## Controls (mouse only)

| Input | Action |
| --- | --- |
| Mouse move | Look (Fly). Offset from center turns the ship. |
| Hold **RMB** | Thrust toward look |
| **LMB** | Shoot (Fly only) |
| **MMB** (wheel **click**, not scroll) | Toggle **Fly ↔ Command** |
| Scroll wheel | Camera zoom: cockpit (0) ↔ chase (~0.35) ↔ far (1). You always see your ship. |
| **Esc** | Free / recapture cursor (menus only — not movement) |

Command mode: LMB is UI (pie stubs Hold/Flank/Attack). No thrust. Gear slots on the HUD are stubs this pass.

No WASD. No keyboard fly, shoot, or orders.

## Playable now

- First-person cockpit, chase (slightly below/behind engines), far boom — one camera.
- Colorful nebula: teal/emerald left, fiery amber right, volumetric dust, warm sun bloom.
- Asteroid **lane** to weave through. Hitting a rock bounces you.
- Shoot drifting junk for score.
- Amber HUD: score, Fly/Command, glass brackets.

Not this pass: hull grow, gear upgrades, escort AI, missions, multiplayer.
