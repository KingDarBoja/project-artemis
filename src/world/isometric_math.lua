local Constants = require("src.core.constants")

--- @class Helpers Isometric coordinate conversion utilities.
local Helpers = {}

--- Convert mouse screen coordinates into 1-based isometric grid `(row, col)` coordinates.
--- @param grid IsometricMap The isometric map instance.
--- @param screenX number Mouse screen X coordinate in pixels.
--- @param screenY number Mouse screen Y coordinate in pixels.
--- @param cameraX? number Optional camera X offset in pixels (default `0`).
--- @param cameraY? number Optional camera Y offset in pixels (default `0`).
--- @return integer row # 1-based grid row index.
--- @return integer col # 1-based grid column index.
function Helpers.toGridCoordinate(grid, screenX, screenY, cameraX, cameraY)
    local worldX = screenX + (cameraX or 0)
    local worldY = screenY + (cameraY or 0)

    if not grid.flatMode and grid.tiles then
        local hw = grid.tileWidth * 0.5
        local hh = grid.tileHeight * 0.5

        -- Check front-to-back so elevated foreground tiles take priority.
        for row = grid.rows, 1, -1 do
            for col = grid.columns, 1, -1 do
                local tile = grid.tiles[row][col]
                local cx = tile.sx + hw
                local cy = tile.sy + hh + tile.oz
                if (math.abs(worldX - cx) / hw + math.abs(worldY - cy) / hh) <= 1 then
                    return row, col
                end
            end
        end

        return -1, -1
    end

    local i_x = 1
    local i_y = 0.5
    local j_x = -1
    local j_y = 0.5

    --- Multiply the map tile height by two as the ratio with the width is the half.
    local a = i_x * 0.5 * Constants.MAP_TILE_WIDTH
    local b = j_x * 0.5 * Constants.MAP_TILE_WIDTH
    local c = i_y * 0.5 * Constants.MAP_TILE_HEIGHT * 2
    local d = j_y * 0.5 * Constants.MAP_TILE_HEIGHT * 2

    --- The determinant of the matrix.
    local determinant = (1 / ((a * d) - (b * c)))

    local adjointA = determinant * a
    local adjointB = determinant * -b
    local adjointC = determinant * -c
    local adjointD = determinant * d

    --- Account for the screen offset. Counter the offset in the X-axis due to the
    -- half of the tile width used for the centering.
    local sx = grid.ox + grid.tileWidth * 0.5
    local sy = grid.oy

    local col = math.floor((worldX - sx) * adjointD + (worldY - sy) * adjointB) + 1
    local row = math.floor((worldX - sx) * adjointC + (worldY - sy) * adjointA) + 1

    return row, col
end

return Helpers
