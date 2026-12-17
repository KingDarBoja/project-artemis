local Constants = require("src.core.constants")
local Textures = require("src.core.assets")

--- Mapping from logical elevation level to vertical surface offset in pixels.
--- @type table<integer, number>
local ELEVATION_OZ = {
    [-1] = 22,
    [0] = 15,
    [1] = 0,
}

--- @class MapTile Represents a single rendered isometric tile on the map.
--- @field tValue integer The 1-based `TileAtlasQuads` index used to render this tile.
--- @field tQuad love.Quad The tile quad in `Textures.TileAtlas`.
--- @field tw number The tile width in pixels (`MAP_TILE_WIDTH`).
--- @field th number The tile height in pixels (`MAP_TILE_HEIGHT`).
--- @field sx number Screen position in the X axis (pixels).
--- @field sy number Screen position in the Y axis (pixels).
--- @field elevation integer Logical elevation level (`-1` = low/water, `0` = ground, `1` = plateau).
--- @field spriteOz number Visual sprite Z-axis offset in pixels (`MAX_MAP_TILE_HEIGHT - tileHeight`).
--- @field oz number Logical surface Z-axis offset in pixels used for picking, debug, and highlights.
--- @field highlighted boolean Whether the tile is currently hovered/highlighted.
--- @field pos { row: integer, col: integer } 1-based `[row, col]` coordinates in the grid.
local MapTile = {}

--- Create a new `MapTile` instance.
--- @param pos { row: integer, col: integer } 1-based `[row, col]` coordinates in the grid.
--- @param offset { x: number, y: number } Map screen origin offsets.
--- @param val integer 1-based `TileAtlasQuads` index.
--- @return MapTile # The newly created tile instance.
function MapTile:new(pos, offset, val)
    local tileQuad = Textures.TileAtlasQuads[val]
    assert(tileQuad, string.format("MapTile:new invalid sprite index '%s'", tostring(val)))

    local _, _, _, tileHeight = tileQuad:getViewport()
    local tw = Constants.MAP_TILE_WIDTH
    local th = Constants.MAP_TILE_HEIGHT
    local elevation = Textures.getTileElevation(val)

    local this = {
        highlighted = false,
        tValue = val,
        tQuad = tileQuad,
        pos = {
            row = pos.row,
            col = pos.col,
        },
        tw = tw,
        th = th,
        sx = offset.x + ((pos.col - 1) - (pos.row - 1)) * tw * 0.5,
        sy = offset.y + ((pos.col - 1) + (pos.row - 1)) * th * 0.5,
        elevation = elevation,
        spriteOz = Constants.MAX_MAP_TILE_HEIGHT - tileHeight,
        oz = ELEVATION_OZ[elevation] or (Constants.MAX_MAP_TILE_HEIGHT - tileHeight),
    }

    setmetatable(this, self)
    self.__index = self

    return this
end

--- Update the tile's quad, logical elevation, and vertical offsets from a 1-based `TileAtlasQuads` index.
--- @param val integer 1-based `TileAtlasQuads` index.
function MapTile:updateValue(val)
    local tileQuad = Textures.TileAtlasQuads[val]
    assert(tileQuad, string.format("MapTile:updateValue invalid sprite index '%s'", tostring(val)))

    local _, _, _, tileHeight = tileQuad:getViewport()
    local elevation = Textures.getTileElevation(val)
    self.tQuad = tileQuad
    self.tValue = val
    self.elevation = elevation
    self.spriteOz = Constants.MAX_MAP_TILE_HEIGHT - tileHeight
    self.oz = ELEVATION_OZ[elevation] or self.spriteOz
end

--- Render a single map tile sprite directly (fallback when not using a SpriteBatch).
--- @param flatMode? boolean When true, ignores `spriteOz` height offsets.
function MapTile:render(flatMode)
    local spriteOz = flatMode and 0 or self.spriteOz
    if Textures.TileAtlas then
        love.graphics.draw(Textures.TileAtlas, self.tQuad, self.sx, self.sy + spriteOz)
    end
end

--- Render debug overlays for a single map tile (`[row, col]` label, outline, and vertices).
--- @param flatMode? boolean When true, ignores `oz` height offsets.
function MapTile:renderDebug(flatMode)
    local oz = flatMode and 0 or self.oz

    --- Draw the tile coordinate (row, col) aligned with the tile's vertical offset.
    love.graphics.printf(
        string.format("[%d, %d]", self.pos.row, self.pos.col),
        self.sx,
        self.sy + oz,
        Constants.MAP_TILE_WIDTH,
        "center",
        nil,
        nil,
        nil,
        nil,
        -0.5 * Constants.MAP_TILE_HEIGHT
    )

    local lx, ly = self.sx, self.th * 0.5 + self.sy + oz
    local tx, ty = self.tw * 0.5 + self.sx, self.sy + oz
    local rx, ry = self.tw + self.sx, self.th * 0.5 + self.sy + oz
    local bx, by = self.tw * 0.5 + self.sx, self.th + self.sy + oz

    --- Draw the tile outline.
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.polygon("line", lx, ly, tx, ty, rx, ry, bx, by)

    --- Draw the tile vertices.
    love.graphics.setColor(1, 0, 0)
    love.graphics.setPointSize(4)
    love.graphics.points(lx, ly, tx, ty, rx, ry, bx, by)

    --- Reset color and point size.
    love.graphics.setPointSize(1)
    love.graphics.setColor(1, 1, 1)
end

--- Render the tile hover highlight overlay.
--- @param flatMode? boolean When true, ignores `oz` height offsets.
function MapTile:renderHighlight(flatMode)
    if not self.highlighted then
        return
    end

    local oz = flatMode and 0 or self.oz
    local lx, ly = self.sx, self.th * 0.5 + self.sy + oz
    local tx, ty = self.tw * 0.5 + self.sx, self.sy + oz
    local rx, ry = self.tw + self.sx, self.th * 0.5 + self.sy + oz
    local bx, by = self.tw * 0.5 + self.sx, self.th + self.sy + oz

    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.polygon("fill", lx, ly, tx, ty, rx, ry, bx, by)
    love.graphics.setColor(1, 1, 1, 1)
end

--- Set the tile hover highlight state.
--- @param enabled boolean Whether the tile should be highlighted.
function MapTile:setHighlight(enabled)
    self.highlighted = enabled and true or false
end

return MapTile
