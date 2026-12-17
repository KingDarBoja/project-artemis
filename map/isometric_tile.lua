require 'map.constants'

--- @class MapTile Represents a single rendered isometric tile on the map.
--- @field tValue integer The 1-based `TileSprites` index used to render this tile.
--- @field tImage love.Image The tile sprite image.
--- @field tw number The tile width in pixels (`MAP_TILE_WIDTH`).
--- @field th number The tile height in pixels (`MAP_TILE_HEIGHT`).
--- @field sx number Screen position in the X axis (pixels).
--- @field sy number Screen position in the Y axis (pixels).
--- @field oz number Vertical Z-axis offset in pixels (`MAX_MAP_TILE_HEIGHT - tImage:getHeight()`).
--- @field highlighted boolean Whether the tile is currently hovered/highlighted.
--- @field pos { row: integer, col: integer } 1-based `[row, col]` coordinates in the grid.
MapTile = {}

--- Create a new `MapTile` instance.
--- @param pos { row: integer, col: integer } 1-based `[row, col]` coordinates in the grid.
--- @param offset { x: number, y: number } Map screen origin offsets.
--- @param val integer 1-based `TileSprites` index.
--- @return MapTile # The newly created tile instance.
function MapTile:new(pos, offset, val)
    local tileImage = TileSprites[val]
    local tw = MAP_TILE_WIDTH
    local th = MAP_TILE_HEIGHT

    local this = {
        highlighted = false,
        tValue = val,
        tImage = tileImage,
        pos = {
            row = pos.row,
            col = pos.col,
        },
        tw = tw,
        th = th,
        sx = offset.x + ((pos.col - 1) - (pos.row - 1)) * tw * 0.5,
        sy = offset.y + ((pos.col - 1) + (pos.row - 1)) * th * 0.5,
        oz = MAX_MAP_TILE_HEIGHT - tileImage:getHeight(),
    }

    setmetatable(this, self)
    self.__index = self

    return this
end

--- Update the tile's sprite and vertical height offset from a 1-based `TileSprites` index.
--- @param val integer 1-based `TileSprites` index.
function MapTile:updateValue(val)
    local tileImage = TileSprites[val]
    self.tImage = tileImage
    self.tValue = val
    self.oz = MAX_MAP_TILE_HEIGHT - tileImage:getHeight()
end

--- Render a single map tile.
function MapTile:render()
    --- Draw the tile image in the screen.
    love.graphics.draw(self.tImage, self.sx, self.sy + (FlatExample and 0 or self.oz))

    --- Draw the tile coordinate (i, j) in the screen.
    love.graphics.printf(
        string.format('[%d, %d]', self.pos.row, self.pos.col),
        self.sx,
        self.sy,
        MAP_TILE_WIDTH,
        'center',
        nil,
        nil,
        nil,
        nil,
        -0.5 * MAP_TILE_HEIGHT
    )

    -- love.graphics.printf(
    --     string.format('oz: %d', self.oz),
    --     self.sx,
    --     self.sy,
    --     MAP_TILE_WIDTH,
    --     'center',
    --     nil,
    --     nil,
    --     nil,
    --     nil,
    --     -0.5 * MAP_TILE_HEIGHT
    -- )

    local lx, ly = self.tw * 0.5 + self.sx - self.tw * 0.5, self.th * 0.5 + self.sy + (FlatExample and 0 or self.oz)
    local tx, ty = self.tw * 0.5 + self.sx, self.th * 0.5 + self.sy - self.th * 0.5 + (FlatExample and 0 or self.oz)
    local rx, ry = self.tw * 0.5 + self.sx + self.tw * 0.5, self.th * 0.5 + self.sy + (FlatExample and 0 or self.oz)
    local bx, by = self.tw * 0.5 + self.sx, self.th * 0.5 + self.sy + self.th * 0.5 + (FlatExample and 0 or self.oz)

    --- Draw the tile outline.
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.polygon('line', lx, ly, tx, ty, rx, ry, bx, by)

    --- Draw the tile edges.

    --- Draw the tile vertices.
    love.graphics.setColor(1, 0, 0)
    love.graphics.setPointSize(4)
    love.graphics.points(lx, ly, tx, ty, rx, ry, bx, by)

    --- Reset color to white
    love.graphics.setColor(1, 1, 1)
end

--- Render the tile hover highlight overlay.
function MapTile:renderHighlight()
    if not self.highlighted then
        return
    end

    local oz = FlatExample and 0 or self.oz
    local lx, ly = self.sx, self.th * 0.5 + self.sy + oz
    local tx, ty = self.tw * 0.5 + self.sx, self.sy + oz
    local rx, ry = self.tw + self.sx, self.th * 0.5 + self.sy + oz
    local bx, by = self.tw * 0.5 + self.sx, self.th + self.sy + oz

    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.polygon('fill', lx, ly, tx, ty, rx, ry, bx, by)
    love.graphics.setColor(1, 1, 1, 1)
end

--- Set the tile hover highlight state.
--- @param enabled boolean Whether the tile should be highlighted.
function MapTile:setHighlight(enabled)
    self.highlighted = enabled and true or false
end