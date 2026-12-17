--- @class TileRect
--- @field x integer Atlas X coordinate in pixels.
--- @field y integer Atlas Y coordinate in pixels.
--- @field w integer Tile width in pixels.
--- @field h integer Tile height in pixels.
--- @field elevation integer Logical surface elevation level (`-1` = low/water, `0` = ground, `1` = plateau).

--- @class Textures Asset registry for the packed tilemap atlas and its quads.
--- @field TileAtlas love.Image? Loaded tilemap atlas texture.
--- @field TileAtlasQuads love.Quad[] 1-based quads indexed by tile sprite ID.
--- @field TileElevations integer[] 1-based logical elevation indexed by tile sprite ID.
local Textures = {
    TileAtlas = nil,
    TileAtlasQuads = {},
    TileElevations = {},
}

--- Exact viewport rects and logical elevations for `assets/textures/tilemap_atlas.png` (1-based).
--- @type TileRect[]
local TILE_ATLAS_RECTS = {
    [1] = { x = 0, y = 0, w = 100, h = 65, elevation = -1 },
    [2] = { x = 100, y = 0, w = 100, h = 65, elevation = 0 },
    [3] = { x = 200, y = 0, w = 100, h = 65, elevation = 0 },
    [4] = { x = 300, y = 0, w = 100, h = 65, elevation = 0 },
    [5] = { x = 400, y = 0, w = 100, h = 65, elevation = 0 },
    [6] = { x = 500, y = 0, w = 100, h = 65, elevation = 0 },
    [7] = { x = 600, y = 0, w = 100, h = 65, elevation = 0 },
    [8] = { x = 0, y = 80, w = 100, h = 80, elevation = 1 },
    [9] = { x = 100, y = 80, w = 100, h = 80, elevation = 1 },
    [10] = { x = 200, y = 80, w = 100, h = 80, elevation = 1 },
    [11] = { x = 300, y = 80, w = 100, h = 58, elevation = -1 },
    [12] = { x = 400, y = 80, w = 100, h = 58, elevation = -1 },
    [13] = { x = 500, y = 80, w = 100, h = 65, elevation = -1 },
    [14] = { x = 600, y = 80, w = 100, h = 58, elevation = -1 },
    [15] = { x = 0, y = 160, w = 100, h = 58, elevation = -1 },
    [16] = { x = 100, y = 160, w = 100, h = 58, elevation = -1 },
    [17] = { x = 200, y = 160, w = 100, h = 65, elevation = -1 },
    [18] = { x = 300, y = 160, w = 100, h = 65, elevation = -1 },
    [19] = { x = 400, y = 160, w = 100, h = 65, elevation = -1 },
    [20] = { x = 500, y = 160, w = 100, h = 58, elevation = -1 },
    [21] = { x = 600, y = 160, w = 100, h = 65, elevation = -1 },
    [22] = { x = 0, y = 240, w = 100, h = 58, elevation = -1 },
    [23] = { x = 100, y = 240, w = 100, h = 65, elevation = -1 },
    [24] = { x = 200, y = 240, w = 100, h = 58, elevation = -1 },
    [25] = { x = 300, y = 240, w = 100, h = 65, elevation = 0 },
    [26] = { x = 400, y = 240, w = 100, h = 65, elevation = 0 },
    [27] = { x = 500, y = 240, w = 100, h = 65, elevation = 0 },
    [28] = { x = 600, y = 240, w = 100, h = 65, elevation = 0 },
    [29] = { x = 0, y = 320, w = 100, h = 65, elevation = 0 },
    [30] = { x = 100, y = 320, w = 100, h = 65, elevation = 0 },
    [31] = { x = 200, y = 320, w = 100, h = 65, elevation = 0 },
    [32] = { x = 300, y = 320, w = 100, h = 65, elevation = 0 },
    [33] = { x = 400, y = 320, w = 100, h = 65, elevation = 0 },
    [34] = { x = 500, y = 320, w = 100, h = 65, elevation = 0 },
    [35] = { x = 600, y = 320, w = 100, h = 65, elevation = 0 },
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
    Textures.TileElevations = {}

    for index, rect in ipairs(TILE_ATLAS_RECTS) do
        Textures.TileAtlasQuads[index] = love.graphics.newQuad(rect.x, rect.y, rect.w, rect.h, atlasW, atlasH)
        Textures.TileElevations[index] = rect.elevation
    end
end

--- Return the logical elevation level for a 1-based tile sprite index.
--- @param spriteIndex integer 1-based tile sprite index.
--- @return integer # Logical elevation (`-1`, `0`, or `1`; defaults to `0`).
function Textures.getTileElevation(spriteIndex)
    return Textures.TileElevations[spriteIndex] or 0
end

return Textures
