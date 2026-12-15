require "UI.textures"
require "map.helpers"
require "map.isometric_map"

--- Switch to false to use the true height differences case.
FlatExample = true

--- @type number[][]
local tiles = FlatExample and {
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
local gameMap = nil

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
  local tileX, tileY = ToGridCoordinate(gameMap, mouseX + camera.x, mouseY + camera.y)

  local currentTile = gameMap:getTile(tileX, tileY)
  if currentTile ~= prevTile then
    if prevTile then
      prevTile:setHighlight()
    end

    if currentTile then
      currentTile:setHighlight()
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
  LoadTileSprites()

  --- Create the map and initialize grid tile images.
  gameMap = IsometricMap:new(tiles)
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

--- Draw on the screen every frame.
--- @diagnostic disable-next-line: duplicate-set-field
function love.draw()
  love.graphics.push()
  love.graphics.translate(-camera.x, -camera.y)
  gameMap:render()
  love.graphics.pop()
end
