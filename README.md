# STARWAKE

You are in the chair. Mouse-only cockpit fighter. Fly a purple/orange nebula corridor and dodge rocks.

## Run on Windows (Godot 4)

1. Install **Godot 4.3+** (4.7.x is what this was built against).
2. Open Godot → **Import** → select `project.godot`.
3. Press **F5**.

## Controls (mouse only)

| Input | Action |
| --- | --- |
| Mouse move | Look (Fly). Offset from center turns the ship. |
| Hold **RMB** | Thrust toward look. Exhaust brightens; the world comes at you. |
| **LMB** | Shoot (Fly only) |
| **MMB** (wheel **click**, not scroll) | Toggle **Fly ↔ Command** |
| Scroll wheel | Camera zoom: cockpit (0) ↔ 45° chase (~0.35) ↔ far (1). |
| **Esc** | Free / recapture cursor (menus only — not movement) |

Default view is a high 3/4 chase cam, above and behind the ship.

Command mode: LMB is UI. **HOLD / FLANK / ATTACK** sit on the HUD (they do not follow the cursor). No thrust.

HUD gear:

- **SPD** — click cycles thrust gears 1/3 → 2/3 → 3/3. Readout is top-left. Speed pickups bump the gear.
- **GUN** — dim until a gun pickup is banked; click applies a bigger/faster gun.
- **GROW** — dim until a grow pickup is banked; click lengthens the hull with a visible add-on segment.

No WASD. No keyboard fly, shoot, or orders.
