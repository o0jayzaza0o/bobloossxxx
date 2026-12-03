# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Roblox game (Luau, `--!strict`) synced into Studio with Rojo. README, code comments and player-facing text are in Thai.

## Commands

```sh
rokit install                # install the tool versions pinned in rokit.toml
wally install                # generate Packages/ and ServerPackages/ (gitignored; Rojo fails without them)
rojo serve                   # sync to Studio, then Plugins → Rojo → Connect

# what CI runs, in order
stylua --check src           # `stylua src` to fix
selene src
wally install
rojo build default.project.json -o build.rbxl
```

There is no automated test suite. Verify changes by playing in Studio; a healthy boot prints a `[Server]`, a `[PlayerData]` and a `[Client]` line in Output.

## Architecture

- `default.project.json` maps `src/server` → `ServerScriptService.Server`, `src/client` → `StarterPlayerScripts.Client`, `src/shared` → `ReplicatedStorage.Shared`. Rojo owns only those folders plus `Packages` and `ServerPackages`; everything else in the place (map, UI, lighting) lives in Studio and is not in git.
- Edit synced scripts on disk, never in Studio (including through the Studio MCP tools): Rojo overwrites Studio edits.
- `src/server/main.server.luau` is the only server entry point. It requires each module in `Services/` and calls its `Start()` in order, so a new service must be added there.
- Player saves go through `PlayerDataService` (ProfileStore with session locking). Other server code reads and mutates the table returned by `GetData(player)`, which is `nil` until the profile loads. New fields go in `PROFILE_TEMPLATE`; `Reconcile()` fills them in for existing players.
- In Studio, saves use ProfileStore's Mock store (`USE_MOCK_IN_STUDIO`), so data never persists between playtests.

## Dependencies and workflow

- Versions are pinned exactly in `rokit.toml` and `wally.toml`; commit `wally.lock` with any change. Server-only libraries go under `[server-dependencies]`.
- `main` takes changes only through pull requests with one approval and green CI. Work on a branch such as `feature/shop`.
