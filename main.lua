local Constants = require("src.core.constants")
local Textures = require("src.core.assets")
local Helpers = require("src.world.isometric_math")
local IsometricMap = require("src.world.isometric_map")
local Maps = require("src.world.maps")

--- @class CameraState
--- @field x number Horizontal camera offset in world pixels.
--- @field y number Vertical camera offset in world pixels.
--- @field speed number Camera panning speed in pixels per second.

--- Select which named map preset to load (`"flat_plains"` | `"pikuma_heights"`).
--- @type string
local selectedMap = "pikuma_heights"

--- Toggle debug overlays (tile coordinates, outlines, axes) with `F3`.
--- @type boolean
local debugMode = true

--- Map instance initialized in `love.load()` after setting the default filter.
--- @type IsometricMap
local gameMap

--- Camera offset in world coordinates.
--- @type CameraState
local camera = {
  x = 0,
  y = 0,
  speed = 200,
}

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

--- Controls camera movement using WASD keyboard input.
--- @param dt number Time since the last update in seconds.
local function updateCameraMovement(dt)
  if love.keyboard.isDown("a") then
    camera.x = camera.x - camera.speed * dt
  elseif love.keyboard.isDown("d") then
    camera.x = camera.x + camera.speed * dt
  end

  if love.keyboard.isDown("w") then
    camera.y = camera.y - camera.speed * dt
  elseif love.keyboard.isDown("s") then
    camera.y = camera.y + camera.speed * dt
  end
end

--- One-time setup of the game.
--- @diagnostic disable-next-line: duplicate-set-field
function love.load()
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
  updateCameraMovement(dt)
end

--- Draws a 3-axis debug gizmo (X/col, Y/row, Z/height) at the map origin.
local function drawDebugAxes()
  local topTile = gameMap:getTile(1, 1)
  local oz = (not gameMap.flatMode and topTile) and topTile.oz or 0
  local ox = gameMap.ox + Constants.MAP_TILE_WIDTH * 0.5
  local oy = gameMap.oy + oz
  local len = 45

  love.graphics.setLineWidth(2)

  -- X-axis (col, down-right)
  love.graphics.setColor(1, 0.25, 0.25)
  love.graphics.line(ox, oy, ox + len, oy + len * 0.5)
  love.graphics.print("X (col)", ox + len + 4, oy + len * 0.5 - 6)

  -- Y-axis (row, down-left)
  love.graphics.setColor(0.25, 1, 0.25)
  love.graphics.line(ox, oy, ox - len, oy + len * 0.5)
  love.graphics.print("Y (row)", ox - len - 48, oy + len * 0.5 - 6)

  -- Z-axis (height, up)
  love.graphics.setColor(0.3, 0.65, 1)
  love.graphics.line(ox, oy, ox, oy - len)
  love.graphics.print("Z", ox + 4, oy - len - 6)

  love.graphics.setLineWidth(1)
  love.graphics.setColor(1, 1, 1)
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
  love.graphics.push()
  love.graphics.translate(-camera.x, -camera.y)
  gameMap:render(debugMode)
  if debugMode then
    drawDebugAxes()
  end
  love.graphics.pop()
end
