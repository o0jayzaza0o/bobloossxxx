# Progress report: diving game (2026-12-03)

Branch: `feature/dive-game`. Not merged into `main` yet; not synced into the shared game.

## Concept

Dive underwater, catch fish, bring them back to your own aquarium. Fish in the aquarium earn coins.
Oxygen and water pressure limit how long and how deep you can dive. No stealing between players.

## What was built

| File | Purpose |
|---|---|
| `src/shared/Config.luau` | Fish, depth zones, upgrades, tuning numbers |
| `src/shared/Remotes.luau` | Notification RemoteEvent |
| `src/server/main.server.luau` | Starts all services |
| `src/server/Services/WorldService.luau` | Sea, seabed, walls, dock, ramps, decorations (built from code) |
| `src/server/Services/DiveService.luau` | Oxygen, pressure damage, respawn at the dock |
| `src/server/Services/FishService.luau` | Fish and treasure chests |
| `src/server/Services/AquariumService.luau` | 8 aquarium plots, deposit, passive income |
| `src/server/Services/ShopService.luau` | Upgrades: oxygen tank, pressure suit, fish bag |
| `src/server/Services/PlayerStateService.luau` | Carried fish, HUD attributes |
| `src/server/Services/Build.luau` | Part helpers |
| `src/server/Services/PlayerDataService.luau` | Added `Aquarium` and `Upgrades` to saved data |
| `src/client/Hud.luau` | Coins, bag, aquarium, upgrade prices, oxygen bar, depth |
| `src/client/Underwater.luau` | Dive button and depth tint |
| `src/client/main.client.luau` | Starts client modules |

All code, comments and in-game text under `src/` are in English.

## Gameplay

- 4 depth zones, 8 fish species, 3 chests per zone. Deeper means more valuable.
- Past your suit's depth limit you take damage. Running out of oxygen also deals damage.
- Dying loses the fish in your bag.
- A full aquarium (30 fish) keeps the best earners and sells the rest.

Controls: hold `Q` to dive, `Space` to swim up, hold `E` to catch, open, deposit or upgrade.

## Test status

Playtested in Studio on `build.rbxl` (before the English translation):
diving, oxygen, pressure, catching, depositing, income, opening a chest, buying the bag upgrade,
death and respawn, swimming back onto the dock.

Not tested: real saving (Mock store was used), multiple players, the mobile dive button,
selling from a full aquarium, maxed upgrades.

## How to run

```sh
wally install
rojo build default.project.json -o build.rbxl
```

Open `build.rbxl` and press Play. Never press Rojo Connect in the shared team game.

## Open items

- `WorldService` builds the map from code, but `CONTRIBUTING.md` says the map lives in Studio.
  Syncing into the shared game would fill water and rock around x,z ±212 (Y about 88-300),
  change the water color and move the spawn to the dock. The team needs to decide before a PR.
- Add `*.rbxl.lock` to `.gitignore`.
- `README.md` still shows the old player data output (`{ Coins = 0, Level = 1 }`), and its expected
  Output lines are the old Thai messages.
- `README.md`, `CONTRIBUTING.md` and `CLAUDE.md` are still partly or fully in Thai or say that
  game text is Thai.
