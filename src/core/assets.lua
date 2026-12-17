--- @class Textures
--- @field TileTextures table<string, love.Image?>
--- @field TileQuads table<string, love.Quad[]?>
--- @field TileSprites love.Image[]
local Textures = {
    TileTextures = {
        ["grid"] = nil,
    },
    TileQuads = {
        ["grid"] = nil,
    },
    TileSprites = {},
}

--- Compute the texture image to split each "tile" into its own.
--- @param texture love.Image
--- @param tileWidth integer
--- @param tileHeight integer
--- @return love.Quad[] # The quads
function Textures.createQuads(texture, tileWidth, tileHeight)
    if tileWidth <= 0 then
        error("Invalid tile width")
    elseif tileHeight <= 0 then
        error("Invalid tile height")
    end

    local quads = {}

    local rows = texture:getHeight() / tileHeight
    local cols = texture:getWidth() / tileWidth

    for j = 0, rows - 1 do
        for i = 0, cols - 1 do
            local quad = love.graphics.newQuad(
                i * tileWidth,
                j * tileHeight,
                tileWidth,
                tileHeight,
                texture:getDimensions()
            )

            table.insert(quads, quad)
        end
    end

    return quads
end

--- Load the tilesheet and generate 64x64 quads.
function Textures.loadTextures()
    local image = love.graphics.newImage("assets/textures/tilesheet01.png")
    Textures.TileTextures["grid"] = image
    Textures.TileQuads["grid"] = Textures.createQuads(image, 64, 64)
end

--- Load individual tile sprites (`tile-0.png` .. `tile-34.png`) into `Textures.TileSprites`.
function Textures.loadTileSprites()
    Textures.TileSprites = {}
    for i = 0, 34 do
        local filename = string.format("assets/textures/tilemap/tile-%d.png", i)
        local newTile = love.graphics.newImage(filename)

        table.insert(Textures.TileSprites, newTile)
    end
end

return Textures
