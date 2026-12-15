# Project Artemis — Codebase Audit

**Date:** 2026-12-14  
**Engine / Language:** LÖVE (Love2D) / Lua (LuaJIT)  
**Target Genre:** Isometric 2D City-Builder (Moon Exploration)

---

## 1. Executive Summary

Project Artemis is an early-stage LÖVE (Love2D) prototype implementing a 10×10 isometric tile grid with mouse hover highlighting and basic tile rendering. The core isometric projection math, class-like metatable structure (`IsometricMap`, `MapTile`), and LuaLS type annotations provide a solid learning foundation.

However, the prototype currently has **several critical runtime and logic bugs**—most notably a **0-based vs. 1-based indexing mismatch** in `IsometricMap` that skips the first row/column and causes `nil` indexing crashes at the far edges of the map, as well as **asset filter ordering**, **out-of-bounds hover clamping**, and **incomplete camera/coordinate transforms**. Beyond bug fixes, the codebase needs architectural separation (camera, input, simulation, and UI layers) before building Moon city-builder mechanics.

---

## 2. Current Project Structure

| Path | Purpose | Status |
| :--- | :--- | :--- |
| `conf.lua` | Window title (`Project Artemis`), 1280×720, resizable, `t.console = true` | Working |
| `main.lua` | Entry point: loads sprites, creates 10×10 `IsometricMap`, handles hover & commented camera/debug HUD | Has bugs / WIP |
| `map/constants.lua` | Global tile dimensions (`MAP_TILE_WIDTH = 100`, `MAP_TILE_HEIGHT = 50`, `MAX_MAP_TILE_HEIGHT = 80`) | Working |
| `map/helpers.lua` | `ToGridCoordinate(grid, screenX, screenY)` screen-to-grid isometric inverse transform | Partial / flat-only |
| `map/isometric_map.lua` | `IsometricMap` class: grid storage, tile creation, rendering, getters/setters | **Critical indexing bugs** |
| `map/isometric_tile.lua` | `MapTile` class: tile sprite, screen position, height offset (`oz`), highlight & debug rendering | Working (tightly coupled to debug draw) |
| `UI/textures.lua` | `LoadTileSprites()` (loads `tile-0.png`..`tile-34.png`) and unused `LoadTextures()` / `CreateQuads()` | Mixed / unused code |
| `types/love-conf.lua` | LuaLS `@meta` definitions for `LoveConfig` | Editor support |
| `assets/textures/` | `tilesheet01.png` + `tilemap/tile-0.png`..`tile-34.png`, `grass.png`, `sand.png`, `water.png` | Prototype art |

---

## 3. Bugs & Defects

### 3.1 Critical: 0-Based vs. 1-Based Indexing Mismatch in `IsometricMap`

**Status:** Fixed (standardized on 1-based indexing in `IsometricMap`, `MapTile`, and `ToGridCoordinate`)

- **Location:** `map/isometric_map.lua` (`createTiles` L44–58, `render` L64–71, `setTile` L104–110, `getTile` L117–132) and `main.lua` (L88–89).
- **Details:**
  - `IsometricMap:createTiles()` populates `self.tiles` using **0-based** loops (`for row = 0, self.rows - 1`, `for col = 0, self.columns - 1`). Valid indices in `self.tiles` are `0..9`.
  - `IsometricMap:render()` iterates **1-based** (`for row = 1, self.rows`, `for col = 1, self.columns`).
  - `IsometricMap:getTile(x, y)` clamps `x` and `y` to `[1, self.rows]` and `[1, self.columns]`, then returns `self.tiles[newX][newY]`.
- **Impact:**
  1. Row `0` and Column `0` are **never rendered**.
  2. When `row == self.rows` (10) or `col == self.columns` (10), `self.tiles[10]` or `self.tiles[newX][10]` is `nil`, causing a **runtime crash** (`attempt to index a nil value` / `attempt to index local 'tile' (a nil value)`) when rendering or hovering the bottom/right edges.
  3. `IsometricMap:setTile(x, y, newTile)` checks `x < 1 or y < 1`, so calls with `prevTile.pos.row == 0` or `col == 0` in `main.lua` silently fail.
- **Fix:** Standardize on **1-based indexing** throughout Lua (`1..self.rows`, `1..self.columns`) in `createTiles()`, `getTileValue()`, `ToGridCoordinate()`, and `MapTile.pos`.

### 3.2 High: Swapped `rows` and `columns` Initialization

**Status:** Fixed (swapped `rows = #grid` and `columns = #grid[1]` with a non-empty 2D grid guard in `IsometricMap:new`)

- **Location:** `map/isometric_map.lua` (L21–22).
- **Details:**

  ```lua
  rows = #grid[1],
  columns = #grid,
  ```

  `self.grid[x + 1][y + 1]` treats the outer table as rows and inner table as columns, which means `rows` should be `#grid` and `columns` should be `#grid[1]`.
- **Impact:** Works only by coincidence on square maps (10×10). Any rectangular map (`rows ~= columns`) will misrender or crash out of bounds.
- **Fix:** Swap to `rows = #grid` and `columns = #grid[1]` (with a guard for empty grids).

### 3.3 High: `love.graphics.setDefaultFilter('nearest', 'nearest')` Runs Too Late

**Status:** Fixed (moved `LoadTileSprites()`, `IsometricMap:new(tiles)`, and `gameMap:createTiles()` into `love.load()` after `setDefaultFilter('nearest', 'nearest')`)

- **Location:** `main.lua` (L6 vs. L59).
- **Details:** `LoadTileSprites()` is called at module top-level on line 6, **before** `love.load()` runs `love.graphics.setDefaultFilter('nearest', 'nearest')` on line 59.
- **Impact:** All 35 tile textures are created with LÖVE's default `'linear'` filter, causing blurry scaling instead of crisp pixel art.
- **Fix:** Move `LoadTileSprites()`, `IsometricMap:new(tiles)`, and `gameMap:createTiles()` inside `love.load()` *after* `setDefaultFilter('nearest', 'nearest')`.

### 3.4 Medium: Out-of-Bounds Mouse Hover Highlights Edge Tiles

**Status:** Fixed (`getTile` returns `nil` out of bounds; `updateTileHover` guards `if currentTile then`)

- **Location:** `map/isometric_map.lua` (`getTile` L117–132) and `main.lua` (L84–94).
- **Details:** `getTile(x, y)` clamps any out-of-bounds coordinate to `[1, rows]` / `[1, columns]` instead of returning `nil`.
- **Impact:** Moving the mouse outside the isometric grid highlights the nearest border tile instead of clearing the hover highlight.
- **Fix:** Have `getTile(x, y)` return `nil` when out of bounds, and guard `if currentTile then currentTile:setHighlight(true) end` in `main.lua`.

### 3.5 Medium: `ToGridCoordinate` Does Not Account for Height (`oz`) or Camera Offset

**Status:** Fixed (`ToGridCoordinate` accepts `cameraX, cameraY` and performs front-to-back diamond hit-testing with `oz` when `FlatExample` is false)

- **Location:** `map/helpers.lua` (L9–43).
- **Details:**
  - When `FlatExample = false`, tiles are drawn shifted vertically by `oz = MAX_MAP_TILE_HEIGHT - tileImage:getHeight()`, but `ToGridCoordinate` projects onto the flat `z = 0` plane.
  - Camera translation (`Player.x`, `Player.y`) is not subtracted/added when converting screen coordinates to world coordinates.
- **Impact:** Mouse picking is inaccurate on elevated terrain and will break completely once camera panning/zooming is enabled.
- **Fix:** Convert screen coordinates to world coordinates via the camera transform first, and for height-varied maps, either test tiles in reverse painter's order (front-to-back) against their rendered diamond/bounds or store elevation explicitly.

### 3.6 Medium: `MapTile:setHighlight()` Is a Toggle Without State Parameter

**Status:** Fixed (`setHighlight(enabled)` now takes an explicit boolean)

- **Location:** `map/isometric_tile.lua` (L112–118).
- **Details:** `setHighlight()` flips `self.highlighted = not self.highlighted` rather than accepting a boolean.
- **Impact:** Easy to desync if called redundantly or when initializing/clearing selection.
- **Fix:** Change signature to `MapTile:setHighlight(enabled)` (e.g., `self.highlighted = enabled and true or false`).

### 3.7 Low: Window Resizing Leaves Map Off-Center

**Status:** Fixed (added `IsometricMap:recenter(width)` and `love.resize(w, h)` handler)

- **Location:** `conf.lua` (L11) and `map/isometric_map.lua` (L34).
- **Details:** `t.window.resizable = true`, but `ox` is computed once at map creation and baked into every `MapTile.sx`. `love.resize(w, h)` is not implemented.
- **Fix:** Decouple tile world coordinates from screen centering, and use a camera system that centers on `love.graphics.getDimensions()`.

### 3.8 Low: `globals.lua` Clobbers `_G` If Required

**Status:** Fixed (deleted the unused runtime global assignment)

- **Location:** `globals.lua` (L1–3).
- **Details:** `_G = { love = require("love") }` is not marked `---@meta` and is not required anywhere. If ever required, it overwrites the global `_G` table.
- **Fix:** Delete `globals.lua` because it is unused and its runtime assignment overwrites `_G`.

### 3.9 Low: Commented-Out Camera & Debug HUD Bugs in `main.lua`

**Status:** Fixed (replaced the obsolete commented-out camera/debug HUD code)

- **Location:** `main.lua` (L69–74, L97–107, L112–142).
- **Details:**
  - `Player.x` is initialized to `gameMap.ox`, so `love.graphics.translate(-Player.x, -Player.y)` would shift the map off-screen left.
  - `love.graphics.printf` debug lines format `TileX, TileY` with `%d` while `TileX, TileY` are initialized to `nil` (would error if drawn before `love.update` runs).
- **Fix:** Remove the obsolete commented-out `Player`/debug HUD code and use the
  existing local `camera` table. Replace the unsafe `printf` debug HUD with a
  safe 3-axis gizmo that uses initialized map coordinates.

---

## 4. Architecture & Code Quality Observations

1. **Global Namespace Pollution:** `IsometricMap`, `MapTile`, `TileSprites`, `TileTextures`, `TileQuads`, `LoadTileSprites`, `ToGridCoordinate`, `FlatExample`, `Player`, and `MAP_TILE_*` are all globals. Modules should `local M = {}` and `return M` so dependencies are explicit.
2. **Unused Assets & Dead Code:** `UI/textures.lua` defines `LoadTextures()` and `CreateQuads()` for `tilesheet01.png` (64×64) which are unused, while `LoadTileSprites()` loads 35 separate PNG files (`tile-0.png`..`tile-34.png`). Consolidating onto a spritesheet / `love.graphics.newSpriteBatch` will significantly improve draw performance as maps grow beyond 10×10.
3. **Debug Drawing Coupled to `MapTile:render()`:** Every tile currently draws `[row, col]` text, diamond outlines, and 4 red vertex points every frame. Separating debug overlays behind a `DEBUG_DRAW` toggle keeps production rendering clean and fast.
4. **Documentation Drift:** `README.md` references hexagonal grids (`libhex`), whereas the codebase implements a diamond isometric grid.

---

## 5. Readiness & Roadmap for a Moon Exploration City-Builder

To evolve this prototype into a **Moon Exploration City-Builder**, the following foundational systems are recommended in order:

### Phase 1: Stabilize the Core Engine (Immediate)

- Fix 1-based indexing across `IsometricMap`, `MapTile`, and `ToGridCoordinate`.
- Move asset loading and map initialization into `love.load()`.
- Fix `getTile()` to return `nil` out of bounds and make `setHighlight(bool)` explicit.
- Modularize files to return local tables instead of polluting globals.

### Phase 2: Camera, Input & Map Scale

- Implement a dedicated `Camera` module supporting smooth WASD/middle-mouse panning, mouse-wheel zoom, and `screenToWorld` / `worldToScreen` transforms.
- Add a `DEBUG_DRAW` toggle (e.g., `F3`) for tile coordinates and grid outlines.
- Replace individual `love.graphics.draw` calls with a `SpriteBatch` or chunked rendering for larger lunar maps (e.g., 64×64 or 128×128).

### Phase 3: Lunar Terrain & Building System

- **Tile Data Model:** Separate terrain type (regolith, crater rim, basalt mare, permanently shadowed ice crater) from placed structures (`building = nil | BuildingInstance`), buildability flags, and elevation.
- **Building Registry:** Data-driven definitions for lunar structures (e.g., *Habitat Dome*, *Solar Array*, *Oxygen Extractor*, *Water Ice Miner*, *Regolith Refinery*, *Landing Pad*, *Rover Depot*).
- **Placement & Preview:** Ghost building preview on hovered tile with valid/invalid tinting, footprint checks (1×1, 2×2), and click-to-build / right-click-to-cancel.

### Phase 4: City-Builder Simulation Loop

- **Fixed-Timestep Simulation:** Decouple simulation ticks (e.g., 1 tick/sec with pause / 1× / 2× / 4× speed controls) from `love.update(dt)` frame rendering.
- **Lunar Resource & Life-Support Economy:** Track **Power (kW)**, **Oxygen ($O_2$)**, **Water ($H_2O$)**, **Regolith / Metals**, and **Colonists**, including day/night solar cycles (lunar day/night or simplified cycle) and storage capacity.
- **Connectivity / Networks:** Optional power/pipe adjacency or radius coverage from Hubs/Substations.

### Phase 5: UI, Persistence & Polish

- **HUD & Build Menu:** Top resource bar, bottom build toolbar, selected tile/building inspector panel, and pause/speed controls.
- **Save / Load:** Serialize map seed/grid, buildings, and resource state via `love.filesystem`.
- **Moon Atmosphere:** Replace placeholder grass/sand/water tiles with lunar regolith palettes, crater textures, dust particles, and ambient lighting.
