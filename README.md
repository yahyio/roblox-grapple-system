# Grapple System — advanced movement for Roblox

Grappling hook with a visible hook projectile and real rope physics, wall running, dashing, sliding, a movement HUD and a speed-reactive camera. Six ModuleScripts plus one LocalScript controller — everything physics-driven (RopeConstraint + impulses), no CFrame teleporting.

## Controls
| Input | Action |
|-------|--------|
| Left click / E | Fire the hook at the crosshair — it visibly flies out, snaps on with a flash and a sound |
| W while hooked | Zip toward the anchor (rope shortens + pull impulse) |
| S while hooked | Let rope out |
| A / D while hooked | Pump the swing sideways |
| Q | Dash with particles, camera shake and an FOV kick (1.6s cooldown, HUD bar) |
| C / LeftCtrl | Slide — low camera, dust trail, keeps your speed |
| Space on a wall | Wall jump (up + away) |

Wall running starts automatically when airborne, fast and next to a wall — the camera rolls into it. A speed trail kicks in above 55 studs/s.

## HUD
- Crosshair turns green when the hook would land, orange while attached
- Live speed readout (studs/s)
- Dash cooldown bar

## Setup in Studio
1. Create a Folder named `MovementModules` in **ReplicatedStorage**.
2. Add six ModuleScripts inside it, named `Grapple`, `WallRun`, `Dash`, `Slide`, `CameraFx`, `Hud` — paste the matching file from `src/`.
3. Add a LocalScript named `MovementController` in **StarterPlayer → StarterPlayerScripts** — paste `MovementController.client.lua`.
4. Press play. Tall buildings recommended.

## How it works
- **Grapple.lua** — raycasts to the cursor (`RespectCanCollide` so decor never blocks the shot), tweens a glowing hook ball to the hit point, then connects a `RopeConstraint` so swinging is solved by the physics engine — a real pendulum, not faked velocity. Reeling shrinks the rope while a pull impulse gives that zip feel; releasing converts speed into an upward boost.
- **WallRun.lua** — side raycasts every Heartbeat; holds horizontal speed, damps gravity and presses the character into the wall, capped at 2.2s.
- **Dash.lua** — velocity burst along the move direction, cooldown-gated.
- **Slide.lua** — ground slide that preserves momentum with decay, drops the camera and emits dust.
- **CameraFx.lua** — FOV scales with speed (70→98), camera rolls into wall runs, and a decaying shake can be kicked by other systems.
- **Hud.lua** — builds the crosshair, speed meter and cooldown bar in code; the controller feeds it every frame.
- **MovementController.client.lua** — wires input, respawns and the update loops; modules stay independent.
