--- @class TileRect
--- @field x integer
--- @field y integer
--- @field w integer
--- @field h integer

--- @class Textures Asset registry for the packed tilemap atlas and its quads.
--- @field TileAtlas love.Image? Loaded tilemap atlas texture.
--- @field TileAtlasQuads love.Quad[] 1-based quads indexed by tile sprite ID.
local Textures = {
    TileAtlas = nil,
    TileAtlasQuads = {},
}

--- Exact viewport rects for `assets/textures/tilemap_atlas.png` (1-based).
--- @type TileRect[]
local TILE_ATLAS_RECTS = {
    [1] = { x = 0, y = 0, w = 100, h = 65 },
    [2] = { x = 100, y = 0, w = 100, h = 65 },
    [3] = { x = 200, y = 0, w = 100, h = 65 },
    [4] = { x = 300, y = 0, w = 100, h = 65 },
    [5] = { x = 400, y = 0, w = 100, h = 65 },
    [6] = { x = 500, y = 0, w = 100, h = 65 },
    [7] = { x = 600, y = 0, w = 100, h = 65 },
    [8] = { x = 0, y = 80, w = 100, h = 80 },
    [9] = { x = 100, y = 80, w = 100, h = 80 },
    [10] = { x = 200, y = 80, w = 100, h = 80 },
    [11] = { x = 300, y = 80, w = 100, h = 58 },
    [12] = { x = 400, y = 80, w = 100, h = 58 },
    [13] = { x = 500, y = 80, w = 100, h = 65 },
    [14] = { x = 600, y = 80, w = 100, h = 58 },
    [15] = { x = 0, y = 160, w = 100, h = 58 },
    [16] = { x = 100, y = 160, w = 100, h = 58 },
    [17] = { x = 200, y = 160, w = 100, h = 65 },
    [18] = { x = 300, y = 160, w = 100, h = 65 },
    [19] = { x = 400, y = 160, w = 100, h = 65 },
    [20] = { x = 500, y = 160, w = 100, h = 58 },
    [21] = { x = 600, y = 160, w = 100, h = 65 },
    [22] = { x = 0, y = 240, w = 100, h = 58 },
    [23] = { x = 100, y = 240, w = 100, h = 65 },
    [24] = { x = 200, y = 240, w = 100, h = 58 },
    [25] = { x = 300, y = 240, w = 100, h = 65 },
    [26] = { x = 400, y = 240, w = 100, h = 65 },
    [27] = { x = 500, y = 240, w = 100, h = 65 },
    [28] = { x = 600, y = 240, w = 100, h = 65 },
    [29] = { x = 0, y = 320, w = 100, h = 65 },
    [30] = { x = 100, y = 320, w = 100, h = 65 },
    [31] = { x = 200, y = 320, w = 100, h = 65 },
    [32] = { x = 300, y = 320, w = 100, h = 65 },
    [33] = { x = 400, y = 320, w = 100, h = 65 },
    [34] = { x = 500, y = 320, w = 100, h = 65 },
    [35] = { x = 600, y = 320, w = 100, h = 65 },
}

--- Load the packed tilemap atlas and build quads preserving each tile's height.
--- Guarded so repeated calls are a no-op once the atlas is loaded.
function Textures.loadTileAtlas()
    if Textures.TileAtlas then
        return
    end
    local atlas = love.graphics.newImage("assets/textures/tilemap_atlas.png")
    local atlasW, atlasH = atlas:getDimensions()
    Textures.TileAtlas = atlas
    Textures.TileAtlasQuads = {}

    for index, rect in ipairs(TILE_ATLAS_RECTS) do
        Textures.TileAtlasQuads[index] = love.graphics.newQuad(
            rect.x,
            rect.y,
            rect.w,
            rect.h,
            atlasW,
            atlasH
        )
    end
end

return Textures
