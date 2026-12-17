local Constants = require("map.constants")
local Textures = require("UI.textures")
local Helpers = require("map.helpers")
local IsometricMap = require("map.isometric_map")

--- Switch to true to render a flat grid without height differences.
local flatExample = false

--- Toggle debug overlays (tile coordinates, outlines, axes) with F3.
local debugMode = true

--- @type integer[][]
local tiles = flatExample and {
  --- Flat surface example
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
  { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
} or {
  --- Height difference example
  { 14, 23, 23, 23, 23, 23, 23, 23, 23, 13 },
  { 21, 32, 33, 33, 28, 33, 28, 33, 31, 20 },
  { 21, 34, 0,  0,  25, 33, 30, 1,  34, 20 },
  { 21, 34, 0,  0,  34, 1,  1,  10, 34, 20 },
  { 21, 25, 33, 33, 24, 33, 33, 33, 27, 20 },
  { 21, 34, 4,  7,  34, 18, 17, 10, 34, 20 },
  { 21, 34, 4,  7,  34, 16, 19, 10, 34, 20 },
  { 21, 34, 6,  8,  34, 10, 10, 10, 34, 20 },
  { 21, 29, 33, 33, 26, 33, 33, 33, 30, 20 },
  { 11, 22, 22, 22, 22, 22, 22, 22, 22, 12 },
}

--- Map instance initialized in love.load() after setting default filter.
--- @type IsometricMap
local gameMap

--- Camera offset in world coordinates.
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

  --- Load tile textures after setting the default filter.
  Textures.loadTileSprites()

  --- Create the map and initialize grid tile images.
  gameMap = IsometricMap:new(tiles, flatExample)
  gameMap:createTiles()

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
