# Project Artemis — Codebase Audit

**Date:** 2026-12-15
**Engine / Language:** LÖVE / Lua (LuaJIT)
**Scope:** Entire repository, including runtime Lua, configuration, editor settings, documentation, and shipped assets

---

## 1. Executive Summary

Project Artemis is a small LÖVE isometric-map prototype. The shipped 10×10 map now uses 1-based Lua indexing, loads textures after the nearest-neighbor filter is configured, supports camera-aware mouse picking, clears hover outside the map, and recenters on resize.

The current project has **two confirmed bugs**:

1. `IsometricMap:new()` accepts ragged grids, which can crash tile creation or silently truncate data.
2. `IsometricMap:setTileValue()` updates the raw grid but leaves the existing `MapTile` image and value unchanged, so a live map can display stale tiles.

The current project also has architectural risks rather than additional confirmed runtime defects: global namespace pollution, debug rendering on every tile, and per-tile image draws.

---

## 2. Project Structure

| Path | Purpose | Current state |
| :--- | :--- | :--- |
| `conf.lua` | LÖVE window configuration | Working |
| `main.lua` | Entry point, map setup, camera input, hover, resize, debug axes | Working for the shipped grid |
| `map/constants.lua` | Tile dimensions and maximum tile height | Working |
| `map/helpers.lua` | Screen-to-grid conversion | Working for shipped examples |
| `map/isometric_map.lua` | Map construction, tile storage, rendering, recentering, and mutation APIs | Two confirmed bugs |
| `map/isometric_tile.lua` | Tile image, position, height offset, highlight, and debug rendering | Working; debug drawing is always enabled |
| `UI/textures.lua` | Loads 35 individual tile images and unused spritesheet helpers | Working; duplicate loading is not guarded |
| `types/love-conf.lua` | LuaLS configuration metadata | Editor support |
| `assets/textures/` | 35 tile PNGs plus a spritesheet and grass/sand/water images | Prototype art |
| `README.md` | Setup and resource links | Setup is accurate; tutorial links describe future/alternate approaches |

---

## 3. Confirmed Bugs

### 3.1 High: Ragged Grids Are Accepted

**Status:** Fixed (`IsometricMap:new()` validates every row is a table of length `#grid[1]` with no `nil` holes)

**Location:** `map/isometric_map.lua`, `IsometricMap:new()` and `createTiles()`

`IsometricMap:new()` validates only that the outer grid and first row are non-empty:

```lua
assert(type(grid) == "table" and #grid > 0 and
    type(grid[1]) == "table" and #grid[1] > 0, ...)
```

It does not verify that every row is a table with the same length. `columns` is set from `#grid[1]`, then `createTiles()` assumes every row has that many values.

#### Impact of Ragged Grids

- A shorter row makes `getTileValue()` return `-1`, which is then used as an index into `TileSprites`; `MapTile:new()` attempts to call `getHeight()` on `nil` and crashes.
- A longer row is silently truncated to the first row's width.
- A row with a hole may produce undefined `#` behavior and inconsistent tile creation.

#### Fix of Ragged Grids

Validate the complete grid in `new()`:

- Every row must be a table.
- Every row must have the same length as `grid[1]`.
- The grid must be rectangular and non-empty.

Reject invalid grids with an explicit assertion or error before creating the map.

---

### 3.2 High: `setTileValue()` Leaves the Rendered Tile Stale

**Status:** Fixed (refactored to an explicit grid-only API: `getGridValue()` / `setGridValue()` operate strictly on `self.grid`, while `getTile()` / `setTile()` operate on `self.tiles`)

**Location:** `map/isometric_map.lua`, `IsometricMap:setTileValue()`; `map/isometric_tile.lua`, `MapTile:updateValue()`

`setTileValue(x, y, tileType)` changes only `self.grid[x][y]`:

```lua
self.grid[x][y] = tileType
```

It does not update `self.tiles[x][y]`, even though `IsometricMap:render()` renders the `MapTile` object. `MapTile:updateValue()` exists, but `setTileValue()` never calls it.

#### Impact of Stale Tiles

After a map has been created, a caller can change `getTileValue()` and the backing grid while the screen continues showing the old tile image. The public mutation API therefore has different behavior depending on whether it is called before or after `createTiles()`.

#### Fix of Stale Tiles

When `self.tiles` exists, update the corresponding `MapTile` after changing the grid:

- Convert the raw 0-based tile type to the 1-based `TileSprites` index (`tileType + 1`).
- Call `tile:updateValue(tileType + 1)`.
- Preserve the current behavior for calls made before `createTiles()`.

Alternatively, make the API explicitly grid-only and rename it, but the current name and existing API surface imply that it updates the tile.

---

## 4. Previously Reported Defects — Current Status

The previous audit's fixes are present in the current project:

- 1-based indexing is used consistently in `IsometricMap`, `MapTile`, and `ToGridCoordinate`.
- `rows` comes from `#grid`, and `columns` comes from `#grid[1]`.
- `LoadTileSprites()` runs inside `love.load()` after `setDefaultFilter('nearest', 'nearest')`.
- `getTile()` returns `nil` outside the grid, and hover updates guard against `nil`.
- `ToGridCoordinate()` accepts camera offsets and performs tile diamond hit-testing for the height example.
- `setHighlight()` accepts an explicit boolean.
- `IsometricMap:recenter()` and `love.resize()` keep the map centered horizontally (`ox`) and vertically (`oy`).
- The obsolete runtime `_G` overwrite file is no longer present.
- The obsolete commented-out camera/debug code has been replaced.

These fixes should remain regression-tested when the map APIs are changed.

---

## 5. Architecture and Maintainability Observations

These are not confirmed runtime bugs in the shipped project, but they are the highest-value follow-up work.

### 5.1 Global Namespace Pollution

`IsometricMap`, `MapTile`, `TileSprites`, `TileTextures`, `TileQuads`, `LoadTileSprites`, `ToGridCoordinate`, `FlatExample`, and `MAP_TILE_*` are globals. This makes load order and test isolation fragile.

Prefer modules that return local tables and pass dependencies explicitly.

### 5.2 Debug Rendering Is Always Enabled

`MapTile:render()` always:

- Prints `[row, col]` (note: `love.graphics.printf` uses `self.sy` without `self.oz`, so labels are vertically misaligned on elevated/sunken tiles when `FlatExample = false`).
- Draws a tile outline.
- Draws four red points.

Similarly, `drawDebugAxes()` in `main.lua` draws at `(gameMap.ox + MAP_TILE_WIDTH * 0.5, gameMap.oy)` without accounting for tile `[1, 1]`'s `oz` offset when `FlatExample = false`.

This couples production rendering to debug overlays and adds work for every tile. Put these overlays behind a debug flag or a separate debug renderer.

### 5.3 Per-Tile Image Draws

The map draws each tile with an individual `love.graphics.draw()` call. This is acceptable for 10×10, but a larger lunar map will be substantially slower. A sprite batch or chunked renderer should be considered before increasing map scale.

### 5.4 Unused Spritesheet Helpers & Unguarded Sprite Loading

`UI/textures.lua` defines `LoadTextures()` and `CreateQuads()` for `tilesheet01.png`, but the project uses `LoadTileSprites()` and 35 individual PNG files. The unused helpers add dead code and make the intended asset pipeline ambiguous. Additionally, `LoadTileSprites()` appends to `TileSprites` via `table.insert` without resetting `TileSprites = {}`, so calling it more than once duplicates entries.

### 5.5 Missing Sprite Bounds Validation in `MapTile`

`MapTile:new()` and `MapTile:updateValue()` index `TileSprites[val]` and immediately call `tileImage:getHeight()` without checking that `tileImage` is non-nil. Invalid tile IDs (such as `-1` or `>= 35`) will crash at runtime.

### 5.6 No Automated Tests

The repository has no test runner or test files. The confirmed bugs and prior fixes would benefit from focused tests for:

- Rectangular and ragged grids.
- Tile mutation before and after `createTiles()`.
- 1-based coordinate bounds.
- Flat and height-aware coordinate conversion.
- Resize/recenter behavior.

---

## 6. Readiness Assessment

The prototype is suitable for continued engine experimentation, but it is not yet a stable foundation for a larger city-builder:

- Core isometric projection and tile rendering are understandable and usable.
- The shipped 10×10 grid runs with the prior indexing/filter/hover fixes.
- Public map mutation APIs need consistency.
- Grid input validation is incomplete.
- Camera, input, simulation, UI, and map data remain coupled in `main.lua`.
- The project has no automated regression coverage.

Before adding buildings or simulation, fix the two confirmed bugs and introduce focused tests around map construction and mutation.

---

## 7. Readiness & Roadmap for a Moon Exploration City-Builder

The long-term goal is to evolve this basic isometric prototype into a Moon Exploration City-Builder. The roadmap below is ordered by dependency: stabilize the existing engine first, then add camera and input systems, then introduce lunar terrain and buildings, and finally build the simulation and player-facing UI.

### Phase 1: Stabilize the Core Engine

- Fix ragged-grid validation and make `setTileValue()` update rendered tiles consistently.
- Add focused regression tests for map construction, mutation, bounds, coordinate conversion, and resize behavior.
- Standardize the project on 1-based indexing and explicit rectangular-grid rules.
- Modularize the code so map, tile, texture, input, camera, and UI dependencies are explicit instead of relying on globals.
- Separate debug overlays from normal tile rendering behind a debug toggle.

### Phase 2: Camera, Input & Map Scale

- Implement a dedicated camera module with smooth WASD or middle-mouse panning, mouse-wheel zoom, and `screenToWorld` / `worldToScreen` transforms.
- Keep camera transforms in one place so hover picking, placement previews, and debug drawing use the same coordinate system.
- Add a debug toggle, such as `F3`, for tile coordinates, outlines, and camera information.
- Replace individual tile image draws with a sprite batch or chunked renderer before increasing the map beyond 10×10.
- Support rectangular maps and validate all map dimensions before tile creation.

### Phase 3: Lunar Terrain & Building System

- Separate terrain data from placed structures:
  - Terrain type, such as regolith, crater rim, basalt mare, or permanently shadowed ice crater.
  - Elevation and buildability.
  - Optional building instance and building footprint.
- Add a data-driven building registry for lunar structures such as habitats, solar arrays, oxygen extractors, water-ice miners, regolith refiners, landing pads, and rover depots.
- Add placement previews with valid/invalid tinting, footprint checks, and click-to-build behavior.
- Add right-click cancellation and clear selection or placement state when the pointer leaves the map.
- Keep building data and rendering separate so buildings can be added without changing core tile logic.

### Phase 4: City-Builder Simulation Loop

- Decouple simulation ticks from frame rendering with a fixed-timestep loop.
- Add pause and simulation-speed controls, such as 1×, 2×, and 4×.
- Track lunar resources and life-support values, including power, oxygen, water, regolith/metals, storage, and colonists.
- Add a day/night or solar-cycle model so power production changes over time.
- Add optional power and pipe connectivity, either through adjacency or radius-based coverage from hubs and substations.
- Add production, consumption, and storage calculations using explicit simulation steps so they can be tested independently.

### Phase 5: UI, Persistence & Polish

- Add a top resource bar, bottom build toolbar, selected-tile/building inspector, and pause/speed controls.
- Add build-category filtering and keyboard shortcuts for common actions.
- Serialize map seed/grid, terrain elevations, buildings, resource state, and simulation time through `love.filesystem`.
- Add save/load validation and migration so older save files fail safely.
- Replace prototype grass/sand/water art with lunar palettes and crater textures.
- Add dust particles, ambient lighting, and visual feedback for power, oxygen, water, and structural status.

### Recommended First Milestone

The next practical milestone should be a tested, modular 10×10 map with:

- Validated rectangular grid input.
- Consistent tile mutation.
- A dedicated camera and shared coordinate transforms.
- A debug toggle.
- A placement-preview API that can eventually host lunar buildings.

That milestone will establish a stable engine foundation before the Moon economy and city-builder systems are introduced.
