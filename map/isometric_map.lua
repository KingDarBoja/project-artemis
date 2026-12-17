require 'map.constants'
require 'map.isometric_tile'

--- @class IsometricMap Create a global class called "IsometricMap".
--- @field grid number[][] The raw data table with zeros and ones.
--- @field columns number The number of tiles per column.
--- @field rows number The number of tiles per row.
--- @field tileWidth number The fixed tile width (100 pixels)
--- @field tileHeight number The fixed tile height (50 pixels)
--- @field ox number The grid screen offset x (width).
--- @field oy number The grid screen offset y (height).
--- @field tiles MapTile[][]
IsometricMap = {}

--- Create a new "IsometricMap" object by using metatable.
--- @param grid number[][] The raw tiles 2D array with zeros and ones.
--- @return IsometricMap # The new "IsometricMap" object.
function IsometricMap:new(grid)
    assert(type(grid) == "table" and #grid > 0 and type(grid[1]) == "table" and #grid[1] > 0,
        "IsometricMap:new requires a non-empty 2D grid")

    local rows = #grid
    local columns = #grid[1]

    for row = 1, rows do
        local rowData = grid[row]
        assert(type(rowData) == "table" and #rowData == columns,
            string.format("IsometricMap:new requires rectangular rows (row %d length mismatch)", row))
        for col = 1, columns do
            assert(rowData[col] ~= nil,
                string.format("IsometricMap:new grid cannot contain holes (nil at [%d, %d])", row, col))
        end
    end

    local this = {
        grid = grid,
        rows = rows,
        columns = columns,
        tileWidth = MAP_TILE_WIDTH,
        tileHeight = MAP_TILE_HEIGHT,
    }

    setmetatable(this, self)
    --- Assign the metamethod "__index" as the same namespace. Provides a cheap and
    --  simple way of implementing single inheritance.
    self.__index = self

    --- Offset the grid drawing based on the window size (centering in the
    -- process).
    local mapHeight = (this.rows + this.columns) * this.tileHeight * 0.5
    this.ox = love.graphics.getWidth() * 0.5 - this.tileWidth * 0.5
    this.oy = (love.graphics.getHeight() - mapHeight) * 0.5

    return this
end

--- Create the tiles with all the needed data.
function IsometricMap:createTiles()
    --- @type MapTile[][]
    local tiles = {}
    for row = 1, self.rows do
        --- Assign a new inner table for each row.
        tiles[row] = {}
        for col = 1, self.columns do
            local tValue = self:getTileValue(row, col)

            local tile = MapTile:new(
                { row = row, col = col },
                { x = self.ox, y = self.oy },
                tValue
            )

            tiles[row][col] = tile
        end
    end

    self.tiles = tiles
end

--- Allow rendering the grid using Love2D graphics.
function IsometricMap:render()
    --- @type MapTile?
    local highlightedTile

    for row = 1, self.rows do
        for col = 1, self.columns do
            local tile = self:getTile(row, col)
            if tile then
                tile:render()
                if tile.highlighted then
                    highlightedTile = tile
                end
            end
        end
    end

    if highlightedTile then
        highlightedTile:renderHighlight()
    end
end

--- Recenter the map when the window size changes.
--- @param width? number New window width (defaults to love.graphics.getWidth()).
--- @param height? number New window height (defaults to love.graphics.getHeight()).
function IsometricMap:recenter(width, height)
    local mapHeight = (self.rows + self.columns) * self.tileHeight * 0.5
    self.ox = (width or love.graphics.getWidth()) * 0.5 - self.tileWidth * 0.5
    self.oy = ((height or love.graphics.getHeight()) - mapHeight) * 0.5

    if not self.tiles then
        return
    end

    for row = 1, self.rows do
        for col = 1, self.columns do
            local tile = self.tiles[row][col]
            if tile then
                tile.sx = self.ox + ((tile.pos.col - 1) - (tile.pos.row - 1)) * tile.tw * 0.5
                tile.sy = self.oy + ((tile.pos.col - 1) + (tile.pos.row - 1)) * tile.th * 0.5
            end
        end
    end
end

--- Obtain the tile value by its x and y coordinates.
--- @param x integer coordinate in X (row)
--- @param y integer coordinate in Y (column)
--- @return integer # The tile value (0, 1, 2, etc)
function IsometricMap:getTileValue(x, y)
    --- Validate if the x and y coordinates are "out of bounds".
    if x < 1 or y < 1 or x > self.rows or y > self.columns then
        return -1
    end
    --- We must offset by one as the TileSprites starts at index 1.
    return self.grid[x][y] + 1
end

--- Set the tile value by its coordinates.
--- @param x integer coordinate in X (row)
--- @param y integer coordinate in Y (column)
--- @param tileType integer The tile type, in this case, just a set of specific numbers.
--- @return boolean #
function IsometricMap:setTileValue(x, y, tileType)
    if x < 1 or y < 1 or x > self.rows or y > self.columns then
        return false
    end
    self.grid[x][y] = tileType
    return true
end

--- comment
--- @param x integer
--- @param y integer
--- @param newTile MapTile
--- @return boolean
function IsometricMap:setTile(x, y, newTile)
    if x < 1 or y < 1 or x > self.rows or y > self.columns then
        return false
    end
    self.tiles[x][y] = newTile
    return true
end

--- Obtain the tile object by passing its x and y coordinates.
--- @param x integer coordinate in X (row)
--- @param y integer coordinate in Y (column)
--- @return MapTile? # The tile object, or nil if out of bounds.
function IsometricMap:getTile(x, y)
    if x < 1 or y < 1 or x > self.rows or y > self.columns then
        return nil
    end
    return self.tiles[x][y]
end
