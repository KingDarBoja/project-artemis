local Textures = require("src.core.assets")
local Camera = require("src.core.camera")
local DebugOverlay = require("src.ui.debug_overlay")
local Helpers = require("src.world.isometric_math")
local IsometricMap = require("src.world.isometric_map")
local Maps = require("src.world.maps")

--- Select which named map preset to load (`"flat_plains"` | `"pikuma_heights"`).
--- @type string
local selectedMap = "pikuma_heights"

--- Toggle debug overlays (tile coordinates, outlines, axes) with `F3`.
--- @type boolean
local debugMode = true

--- Map instance initialized in `love.load()` after setting the default filter.
--- @type IsometricMap
local gameMap

--- World camera instance.
--- @type Camera
local camera = Camera:new(0, 0, 200)

--- Variable to store the previous "hovered" tile.
--- @type MapTile?
local prevTile = nil

--- Updates the hovered tile highlight based on the mouse position and camera offset.
local function updateTileHover()
  local mouseX, mouseY = love.mouse.getPosition()
  local tileX, tileY = Helpers.toGridCoordinate(gameMap, mouseX, mouseY, camera.x, camera.y)

  local currentTile = gameMap:getTile(tileX, tileY)
  if currentTile ~= prevTile then
    if prevTile then
      prevTile:setHighlight(false)
    end

    if currentTile then
      currentTile:setHighlight(true)
    end
    prevTile = currentTile
  end
end

--- One-time setup of the game.
--- @param args? string[] Command-line arguments passed by LÖVE.
--- @diagnostic disable-next-line: duplicate-set-field
function love.load(args)
  for _, v in ipairs(args or {}) do
    if v == "--test" then
      local passed = require("tests.run_tests")
      love.event.quit(passed and 0 or 1)
      return
    end
  end

  love.graphics.setDefaultFilter('nearest', 'nearest')

  --- Load packed tilemap atlas after setting the default filter.
  Textures.loadTileAtlas()

  --- Load the selected map preset and initialize grid tile images.
  local preset = Maps.get(selectedMap)
  gameMap = IsometricMap:new(preset.grid, preset.flatMode)
  gameMap:createTiles()
  love.window.setTitle("Project Artemis — " .. preset.name)

  -- Set default background color to #282d34 (40, 45, 52).
  local r, g, b = love.math.colorFromBytes(40, 45, 52)
  love.graphics.setBackgroundColor(r, g, b)
end

--- Manage the game state frame-to-frame.
--- @param dt number Time since the last update in seconds.
--- @diagnostic disable-next-line: duplicate-set-field
function love.update(dt)
  updateTileHover()
  camera:update(dt)
end

--- Handle key press events (F3 toggles debug overlays).
--- @param key love.KeyConstant Pressed key name.
--- @diagnostic disable-next-line: duplicate-set-field
function love.keypressed(key)
  if key == "f3" then
    debugMode = not debugMode
  end
end

--- Handle window resize events to keep the map centered.
--- @param w number New window width.
--- @param h number New window height.
--- @diagnostic disable-next-line: duplicate-set-field
function love.resize(w, h)
  if gameMap then
    gameMap:recenter(w, h)
  end
end

--- Draw on the screen every frame.
--- @diagnostic disable-next-line: duplicate-set-field
function love.draw()
  camera:attach()
  gameMap:render(debugMode)
  if debugMode then
    DebugOverlay.drawAxes(gameMap)
  end
  camera:detach()
end
