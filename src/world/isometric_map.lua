local Constants = require("src.core.constants")
local Textures = require("src.core.assets")
local MapTile = require("src.world.isometric_tile")

--- @class MapChunk A rectangular chunk of tiles sharing one `SpriteBatch` and relative bounds.
--- @field spriteBatch love.SpriteBatch Batched terrain draw for this chunk.
--- @field minX number Left bound relative to `map.ox`.
--- @field minY number Top bound relative to `map.oy`.
--- @field maxX number Right bound relative to `map.ox`.
--- @field maxY number Bottom bound relative to `map.oy`.

--- @class IsometricMap Represents a 2D isometric tile map with a raw grid and rendered tile instances.
--- @field grid integer[][] The raw 2D matrix of 0-based tile IDs (indexed `[row][col]`).
--- @field columns integer The number of columns per row (`#grid[1]`).
--- @field rows integer The number of rows in the grid (`#grid`).
--- @field tileWidth number The fixed isometric tile width in pixels (`MAP_TILE_WIDTH`).
--- @field tileHeight number The fixed isometric tile height in pixels (`MAP_TILE_HEIGHT`).
--- @field ox number The horizontal screen origin offset in pixels.
--- @field oy number The vertical screen origin offset in pixels.
--- @field flatMode boolean When true, renders tiles without `oz` height offsets.
--- @field chunkSize integer Number of tiles per chunk side (default `16`).
--- @field chunkRows integer Number of chunk rows.
--- @field chunkCols integer Number of chunk columns.
--- @field chunks MapChunk[][]? Chunked `SpriteBatch` terrain cache.
--- @field tiles MapTile[][]? The rendered `MapTile` instances, populated by `createTiles()`.
local IsometricMap = {}

--- Create a new "IsometricMap" object by using metatable.
--- @param grid integer[][] The raw tiles 2D array with 0-based tile IDs.
--- @param flatMode? boolean Optional flag to disable height offsets (default `false`).
--- @param chunkSize? integer Optional chunk dimension in tiles (default `16`).
--- @return IsometricMap # The new "IsometricMap" object.
function IsometricMap:new(grid, flatMode, chunkSize)
    assert(
        type(grid) == "table" and #grid > 0 and type(grid[1]) == "table" and #grid[1] > 0,
        "IsometricMap:new requires a non-empty 2D grid"
    )

    local rows = #grid
    local columns = #grid[1]

    for row = 1, rows do
        local rowData = grid[row]
        assert(
            type(rowData) == "table" and #rowData == columns,
            string.format("IsometricMap:new requires rectangular rows (row %d length mismatch)", row)
        )
        for col = 1, columns do
            assert(
                rowData[col] ~= nil,
                string.format("IsometricMap:new grid cannot contain holes (nil at [%d, %d])", row, col)
            )
        end
    end

    local size = math.max(1, chunkSize or 16)
    local this = {
        grid = grid,
        rows = rows,
        columns = columns,
        tileWidth = Constants.MAP_TILE_WIDTH,
        tileHeight = Constants.MAP_TILE_HEIGHT,
        flatMode = flatMode and true or false,
        chunkSize = size,
        chunkRows = math.ceil(rows / size),
        chunkCols = math.ceil(columns / size),
        chunks = nil,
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

--- Rebuild a single `MapChunk` `SpriteBatch` and its relative bounding box.
--- @param chunkRow integer 1-based chunk row index.
--- @param chunkCol integer 1-based chunk column index.
function IsometricMap:rebuildChunk(chunkRow, chunkCol)
    if not self.tiles or not Textures.TileAtlas then
        return
    end

    self.chunks = self.chunks or {}
    self.chunks[chunkRow] = self.chunks[chunkRow] or {}

    local startRow = (chunkRow - 1) * self.chunkSize + 1
    local endRow = math.min(self.rows, chunkRow * self.chunkSize)
    local startCol = (chunkCol - 1) * self.chunkSize + 1
    local endCol = math.min(self.columns, chunkCol * self.chunkSize)
    local capacity = (endRow - startRow + 1) * (endCol - startCol + 1)

    local chunk = self.chunks[chunkRow][chunkCol]
    if not chunk then
        chunk = {
            spriteBatch = love.graphics.newSpriteBatch(Textures.TileAtlas, capacity),
            minX = math.huge,
            minY = math.huge,
            maxX = -math.huge,
            maxY = -math.huge,
        }
        self.chunks[chunkRow][chunkCol] = chunk
    else
        chunk.spriteBatch:clear()
        chunk.minX = math.huge
        chunk.minY = math.huge
        chunk.maxX = -math.huge
        chunk.maxY = -math.huge
    end

    for row = startRow, endRow do
        for col = startCol, endCol do
            local tile = self.tiles[row][col]
            if tile then
                local spriteOz = self.flatMode and 0 or tile.spriteOz
                local rx = tile.sx - self.ox
                local ry = tile.sy - self.oy + spriteOz
                chunk.spriteBatch:add(tile.tQuad, rx, ry)

                local _, _, quadW, quadH = tile.tQuad:getViewport()
                chunk.minX = math.min(chunk.minX, rx)
                chunk.minY = math.min(chunk.minY, ry)
                chunk.maxX = math.max(chunk.maxX, rx + quadW)
                chunk.maxY = math.max(chunk.maxY, ry + quadH)
            end
        end
    end
end

--- Rebuild all chunk `SpriteBatch`es from `self.tiles`.
function IsometricMap:rebuildSpriteBatch()
    if not self.tiles or not Textures.TileAtlas then
        return
    end

    for chunkRow = 1, self.chunkRows do
        for chunkCol = 1, self.chunkCols do
            self:rebuildChunk(chunkRow, chunkCol)
        end
    end
end

--- Check whether a chunk intersects the given world-space view rectangle.
--- @param chunk MapChunk Chunk to test.
--- @param viewMinX number Left edge of visible world area.
--- @param viewMinY number Top edge of visible world area.
--- @param viewMaxX number Right edge of visible world area.
--- @param viewMaxY number Bottom edge of visible world area.
--- @return boolean # `true` if the chunk overlaps the view rectangle.
function IsometricMap:isChunkVisible(chunk, viewMinX, viewMinY, viewMaxX, viewMaxY)
    local cMinX = chunk.minX + self.ox
    local cMinY = chunk.minY + self.oy
    local cMaxX = chunk.maxX + self.ox
    local cMaxY = chunk.maxY + self.oy
    return cMaxX >= viewMinX and cMinX <= viewMaxX and cMaxY >= viewMinY and cMinY <= viewMaxY
end

--- Create `MapTile` instances from the raw `self.grid` matrix.
--- Converts each 0-based grid tile ID to a 1-based `TileAtlasQuads` index (`tileId + 1`).
--- Must be called after `IsometricMap:new()` and after `Textures.loadTileAtlas()`.
function IsometricMap:createTiles()
    --- @type MapTile[][]
    local tiles = {}
    for row = 1, self.rows do
        --- Assign a new inner table for each row.
        tiles[row] = {}
        for col = 1, self.columns do
            local gridValue = self:getGridValue(row, col)
            local spriteIndex = (gridValue or 0) + 1

            local tile = MapTile:new({ row = row, col = col }, { x = self.ox, y = self.oy }, spriteIndex)

            tiles[row][col] = tile
        end
    end

    self.tiles = tiles
    self:rebuildSpriteBatch()
end

--- Allow rendering the grid using Love2D graphics with optional frustum culling.
--- @param debugMode? boolean When true, renders debug overlays on each visible tile.
--- @param camera? Camera Optional camera used to frustum-cull offscreen chunks.
function IsometricMap:render(debugMode, camera)
    local viewMinX, viewMinY, viewMaxX, viewMaxY
    if camera then
        viewMinX, viewMinY = camera:screenToWorld(0, 0)
        viewMaxX, viewMaxY = camera:screenToWorld(love.graphics.getWidth(), love.graphics.getHeight())
    end

    if self.chunks then
        for chunkRow = 1, self.chunkRows do
            for chunkCol = 1, self.chunkCols do
                local chunk = self.chunks[chunkRow][chunkCol]
                if chunk and (not camera or self:isChunkVisible(chunk, viewMinX, viewMinY, viewMaxX, viewMaxY)) then
                    love.graphics.draw(chunk.spriteBatch, self.ox, self.oy)
                end
            end
        end
    end

    --- @type MapTile?
    local highlightedTile

    for row = 1, self.rows do
        for col = 1, self.columns do
            local tile = self:getTile(row, col)
            if tile then
                if not self.chunks then
                    tile:render(self.flatMode)
                end
                if debugMode then
                    tile:renderDebug(self.flatMode)
                end
                if tile.highlighted then
                    highlightedTile = tile
                end
            end
        end
    end

    if highlightedTile then
        highlightedTile:renderHighlight(self.flatMode)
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

--- Obtain the raw 0-based tile ID from `self.grid` (grid-only).
--- @param row integer 1-based row index.
--- @param col integer 1-based column index.
--- @return integer? # The raw 0-based tile ID, or `nil` if out of bounds.
function IsometricMap:getGridValue(row, col)
    if row < 1 or col < 1 or row > self.rows or col > self.columns then
        return nil
    end
    return self.grid[row][col]
end

--- Set the raw 0-based tile ID in `self.grid` (grid-only).
--- Does not modify `self.tiles`; call `createTiles()` to rebuild rendered tiles.
--- @param row integer 1-based row index.
--- @param col integer 1-based column index.
--- @param tileId integer The raw 0-based tile ID to store in the grid.
--- @return boolean # `true` if updated, `false` if `(row, col)` is out of bounds.
function IsometricMap:setGridValue(row, col, tileId)
    if row < 1 or col < 1 or row > self.rows or col > self.columns then
        return false
    end
    self.grid[row][col] = tileId
    return true
end

--- Replace a `MapTile` instance at `(row, col)` in `self.tiles`.
--- @param row integer 1-based row index.
--- @param col integer 1-based column index.
--- @param newTile MapTile The replacement tile instance.
--- @return boolean # `true` if replaced, `false` if out of bounds or `tiles` is uninitialized.
function IsometricMap:setTile(row, col, newTile)
    if not self.tiles or row < 1 or col < 1 or row > self.rows or col > self.columns then
        return false
    end
    self.tiles[row][col] = newTile
    self:rebuildChunk(math.ceil(row / self.chunkSize), math.ceil(col / self.chunkSize))
    return true
end

--- Obtain the `MapTile` instance at `(row, col)` from `self.tiles`.
--- @param row integer 1-based row index.
--- @param col integer 1-based column index.
--- @return MapTile? # The tile object, or `nil` if out of bounds or `tiles` is uninitialized.
function IsometricMap:getTile(row, col)
    if not self.tiles or row < 1 or col < 1 or row > self.rows or col > self.columns then
        return nil
    end
    return self.tiles[row][col]
end

--- Compute the world-space bounding box of the isometric map diamond.
--- @return number minX # Leftmost world X coordinate.
--- @return number minY # Topmost world Y coordinate.
--- @return number maxX # Rightmost world X coordinate.
--- @return number maxY # Bottommost world Y coordinate.
function IsometricMap:getWorldBounds()
    local minX = self.ox - (self.rows - 1) * self.tileWidth * 0.5
    local maxX = self.ox + self.tileWidth + (self.columns - 1) * self.tileWidth * 0.5
    local minY = self.oy
    local maxY = self.oy + (self.rows + self.columns) * self.tileHeight * 0.5 + Constants.MAX_MAP_TILE_HEIGHT
    return minX, minY, maxX, maxY
end

return IsometricMap
