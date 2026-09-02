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

Command mode: no thrust. LMB clicks a drone, then **Flank / Hold / Attack** on the pie. HUD gear (**SPD / ESC / GUN / GROW**) activates add-ons; it does not cycle weapons.

No WASD. No keyboard fly, shoot, or orders.

## Drones

Collectible charcoal fighters that fly *with* the ship. Orders are Homeworld-style from inside the cockpit, not an RTS map.

1. Fly into an **escort pod** (tiny charcoal dart with an amber lamp — first one is just ahead of spawn).
2. Click **ESC** on the HUD to launch a wingman. It forms up on your flank.
3. Scroll out so you can see it. **MMB** into Command.
4. **LMB** the drone (amber ring), then **Flank / Hold / Attack**.

| Order | What the drone does |
| --- | --- |
| **Flank** | Default. Holds a wing slot beside/ahead of you and matches your flight. |
| **Hold** | Stops at that point in space and stations there. |
| **Attack** | Hunts nearby junk and fires. |

Upgrade: a second pod + **ESC** launches another drone and fattens the wing's bolts. **GUN** gear (while ON) also uses the existing firepower hook — drone shots hit harder with the player cannon.

Up to four drones. Stay in Fly to thrust; Command is for pointing at your wing.

## Playable now

- First-person cockpit, chase (slightly below/behind engines), far boom — one camera.
- Colorful nebula: teal/emerald left, fiery amber right, volumetric dust, warm sun bloom.
- Asteroid **lane** to weave through. Hitting a rock bounces you.
- Shoot drifting junk for score.
- Amber HUD: score, Fly/Command, glass brackets, gear add-ons.
- Escort drones: collect, launch, Command-click, Flank/Hold/Attack.

Not this pass: missions, multiplayer.
