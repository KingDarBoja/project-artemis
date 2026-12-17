# Project Artemis — Codebase Audit

**Date:** 2026-12-16  
**Engine / Language:** LÖVE / Lua (LuaJIT)  
**Scope:** Entire repository, including `src/`, `tests/`, root entry points, configuration, documentation, and shipped assets

---

## 1. Executive Summary

Project Artemis is a modular LÖVE isometric-map prototype organized under `src/` (`core`, `world`, `ui`, `gameplay`) with a mirrored headless unit test suite in `tests/`.

All previously reported defects and Phase 1 architecture/maintainability items—including ragged/sparse grid validation, the explicit grid-only API, module isolation, `F3` debug overlay toggling, packed `SpriteBatch` atlas rendering, sprite bounds validation, LuaCATS annotations, and automated unit tests (`22 passed, 0 failed` via `lovec . --test`)—are now resolved.

There are **no confirmed open bugs** in the current codebase. The prototype is ready to advance to Phase 2+ (camera zoom, lunar terrain/building placement, and city-builder simulation).

---

## 2. Project Structure

| Path | Purpose | Current state |
| :--- | :--- | :--- |
| `conf.lua` | LÖVE window configuration and `--test` headless mode | Working |
| `main.lua` | Thin entry point wiring LÖVE callbacks to `Camera`, `IsometricMap`, `Maps`, and `DebugOverlay` | Working |
| `src/core/constants.lua` | Tile dimensions (`MAP_TILE_WIDTH`, `MAP_TILE_HEIGHT`, `MAX_MAP_TILE_HEIGHT`) | Working |
| `src/core/assets.lua` | Packed tilemap atlas (`tilemap_atlas.png`) and quad loader (`loadTileAtlas`) | Working; idempotent |
| `src/core/camera.lua` | `Camera` class: WASD panning, `attach`/`detach`, `screenToWorld`/`worldToScreen` | Working |
| `src/world/isometric_map.lua` | `IsometricMap`: grid validation, `SpriteBatch` rendering, recentering, grid-only & tile APIs | Working |
| `src/world/isometric_tile.lua` | `MapTile`: atlas quad, `oz` height offset, explicit highlight, debug rendering | Working |
| `src/world/isometric_math.lua` | `Helpers.toGridCoordinate()`: flat matrix inverse and height-aware diamond hit-testing | Working |
| `src/world/maps.lua` | Named map presets (`flat_plains`, `pikuma_heights`) | Working |
| `src/ui/debug_overlay.lua` | `DebugOverlay.drawAxes()` 3-axis gizmo aligned with tile `[1, 1]` `oz` | Working |
| `src/gameplay/` | Placeholder for future lunar building, resource, and simulation modules | Scaffolded |
| `tests/` | Mirrored headless unit test suite (`tests/core`, `tests/world`, `tests/ui`) | 22/22 passing via `lovec . --test` |
| `types/love-conf.lua` | LuaLS configuration metadata | Editor support |
| `assets/textures/` | Packed `tilemap_atlas.png` plus original `tile-0.png`..`tile-34.png` and prototype art | Prototype art |
| `README.md` | Setup, execution (`love .`), and test (`lovec . --test`) instructions | Accurate |

---

## 3. Confirmed Open Bugs

**None.** All confirmed defects from prior audits have been resolved and moved to Section 4.

---

## 4. Previously Reported Defects — Current Status

All previously reported bugs and Phase 1 architecture/maintainability items are resolved in the current codebase:

### Bugfixes

- **1-based indexing:** Used consistently across `IsometricMap`, `MapTile`, and `Helpers.toGridCoordinate()`.
- **Grid dimensions:** `rows` comes from `#grid` and `columns` from `#grid[1]` in `IsometricMap:new()`.
- **Ragged & sparse grid validation:** `IsometricMap:new()` validates that every row is a table of length `#grid[1]` with no `nil` holes, rejecting invalid grids before tile creation.
- **Explicit grid-only API:** Replaced ambiguous `getTileValue()` / `setTileValue()` with grid-only `getGridValue()` / `setGridValue()` operating strictly on `self.grid`, while `getTile()` / `setTile()` operate on `self.tiles`.
- **Texture filter timing:** `Textures.loadTileAtlas()` runs inside `love.load()` after `setDefaultFilter('nearest', 'nearest')`.
- **Out-of-bounds hover:** `getTile()` returns `nil` outside the grid, and `updateTileHover()` guards against `nil`.
- **Camera & height-aware picking:** `Helpers.toGridCoordinate()` accepts `cameraX, cameraY` offsets and performs front-to-back diamond hit-testing with `oz` when `flatMode` is `false`.
- **Explicit highlight state:** `MapTile:setHighlight(enabled)` accepts an explicit boolean, and highlights render in a post-render pass on top of terrain.
- **Window resize recentering:** `IsometricMap:recenter()` and `love.resize()` keep the map centered horizontally (`ox`) and vertically (`oy`).
- **Removed dead/unsafe files:** Obsolete runtime `_G` overwrite file and commented-out camera/debug code have been removed.

### Architecture & Maintainability

- **Modular `src/` layout & zero globals:** Code is organized under `src/core/`, `src/world/`, `src/ui/`, and `src/gameplay/`; all modules return local tables via `require()` with explicit dependencies (`flatMode` stored on `IsometricMap`).
- **Extracted `Camera`, `Maps`, and `DebugOverlay`:** Camera controls (WASD & middle-mouse drag pan, mouse-wheel zoom-to-cursor, `Backspace` reset, and world-bounds clamping) live in `src/core/camera.lua`, named map presets in `src/world/maps.lua`, and the 3-axis gizmo in `src/ui/debug_overlay.lua`.
- **Toggleable debug rendering:** `MapTile:renderDebug()` and `DebugOverlay.drawAxes()` are gated behind `debugMode` (toggled with `F3`) and include `oz` alignment for labels and axes.
- **Batched terrain rendering:** `tile-0.png`..`tile-34.png` are packed into `assets/textures/tilemap_atlas.png` (preserving original files), and `IsometricMap` renders terrain via `16×16` chunked `SpriteBatch`es with camera frustum culling.
- **Clean asset pipeline:** Removed unused `createQuads`, `loadTextures`, and `loadTileSprites` dead code from `src/core/assets.lua` and guarded `loadTileAtlas()` against duplicate loads.
- **Sprite bounds validation:** `MapTile:new()` and `MapTile:updateValue()` assert that the resolved quad in `Textures.TileAtlasQuads` is non-nil.
- **Automated unit tests:** Added a headless unit test suite in `tests/` mirroring `src/` (`tests/core`, `tests/world`, `tests/ui`), runnable via `lovec . --test` (`25 passed, 0 failed`).
- **LuaCATS documentation:** Added `@class`, `@field`, `@param`, `@return`, and `@type` annotations across all source files.
- **Linting, formatting & CI:** Added `.luacheckrc`, `stylua.toml`, and `.github/workflows/ci.yml` to run `stylua --check .`, `luacheck .`, and `love . --test` on push and pull requests.
- **Documentation sync:** Annotated `Hexagonal Grids` and `libhex` in `README.md` as reference resources while the project stays on diamond isometric grids.

---

## 5. Remaining Architecture & Maintainability Opportunities

**None.** All Phase 1 and early Phase 2 maintainability items have been addressed.

---

## 6. Readiness Assessment

Phase 1 (Core Engine Stabilization) is complete, and the prototype provides a solid foundation for city-builder development:

- Core isometric projection, `SpriteBatch` terrain rendering, and `oz` height-aware picking are tested and working.
- Ragged/sparse grid validation and explicit grid-only vs. `MapTile` APIs are in place.
- Domain modules are cleanly separated under `src/` (`core`, `world`, `ui`, `gameplay`) with full LuaCATS annotations.
- Debug overlays (`F3`) are decoupled from terrain rendering.
- Headless regression coverage (`25 passed, 0 failed`) runs in one command via `lovec . --test`.

---

## 7. Roadmap for a Moon Exploration City-Builder

### Phase 1: Stabilize the Core Engine *(Completed)*

- Ragged/sparse grid validation and explicit grid-only vs. tile APIs.
- Modular `src/` layout, `Camera`, `Maps`, and `DebugOverlay` extraction.
- `F3` debug overlay toggle, `SpriteBatch` atlas rendering, and LuaCATS annotations.
- Mirrored headless unit test suite (`tests/`).

### Phase 2: Camera, Input & Map Scale *(Completed)*

- Mouse-wheel zoom-to-cursor, middle-mouse drag panning, `Backspace` view reset, and world-bounds clamping in `Camera`, keeping `screenToWorld` / `worldToScreen` consistent for hover picking.
- Chunked `SpriteBatch` terrain rendering (`16×16` chunks) with camera frustum culling.

### Phase 3: Lunar Terrain & Building System (`src/gameplay/`)

- Separate terrain data (regolith, crater rim, basalt mare, permanently shadowed ice crater, elevation, buildability) from placed structures (`building` instance, footprint).
- Add a data-driven building registry for lunar structures (habitats, solar arrays, oxygen extractors, water-ice miners, regolith refiners, landing pads, rover depots).
- Add placement previews with valid/invalid tinting, footprint checks, click-to-build, and right-click cancellation.

### Phase 4: City-Builder Simulation Loop (`src/gameplay/`)

- Decouple simulation ticks from frame rendering with a fixed-timestep loop and pause / 1× / 2× / 4× speed controls.
- Track lunar resources and life-support values: Power (kW), Oxygen ($O_2$), Water ($H_2O$), Regolith/Metals, storage, and Colonists.
- Add a lunar day/night solar-cycle model and optional power/pipe connectivity.

### Phase 5: UI, Persistence & Polish (`src/ui/`)

- Add a top resource bar, bottom build toolbar, selected-tile/building inspector, and speed controls.
- Serialize map seed/grid, terrain elevations, buildings, resource state, and simulation time via `love.filesystem`.
- Replace prototype grass/sand/water art with lunar regolith palettes, crater textures, dust particles, and status indicators.
