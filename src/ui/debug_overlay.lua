local Constants = require("src.core.constants")

--- @class DebugOverlay Debug visualization helpers for the isometric world.
local DebugOverlay = {}

--- Draw a 3-axis gizmo (X/col, Y/row, Z/height) at the map origin.
--- @param gameMap IsometricMap The active isometric map instance.
--- @param length? number Axis line length in pixels (default `45`).
function DebugOverlay.drawAxes(gameMap, length)
    local topTile = gameMap:getTile(1, 1)
    local oz = (not gameMap.flatMode and topTile) and topTile.oz or 0
    local ox = gameMap.ox + Constants.MAP_TILE_WIDTH * 0.5
    local oy = gameMap.oy + oz
    local len = length or 45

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

return DebugOverlay
