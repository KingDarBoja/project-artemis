local T = require("tests.test_runner")
local Textures = require("src.core.assets")

T.describe("src.core.assets", function()
    T.it("loads all 35 tile atlas quads preserving varying tile heights", function()
        local savedAtlas = Textures.TileAtlas
        local savedQuads = Textures.TileAtlasQuads

        Textures.TileAtlas = nil
        Textures.TileAtlasQuads = {}

        Textures.loadTileAtlas()

        T.assertTrue(Textures.TileAtlas ~= nil, "TileAtlas should be loaded")
        T.assertEq(#Textures.TileAtlasQuads, 35, "TileAtlasQuads should contain 35 entries")

        local _, _, w8, h8 = Textures.TileAtlasQuads[8]:getViewport()
        T.assertEq(w8, 100, "tile 8 width should be 100")
        T.assertEq(h8, 80, "tile 8 height should be 80")

        local _, _, w11, h11 = Textures.TileAtlasQuads[11]:getViewport()
        T.assertEq(w11, 100, "tile 11 width should be 100")
        T.assertEq(h11, 58, "tile 11 height should be 58")

        Textures.TileAtlas = savedAtlas
        Textures.TileAtlasQuads = savedQuads
    end)

    T.it("guards loadTileAtlas against duplicate reloads once loaded", function()
        local savedAtlas = Textures.TileAtlas
        local savedQuads = Textures.TileAtlasQuads

        local sentinelAtlas = { isSentinel = true }
        local sentinelQuads = { isSentinel = true }
        Textures.TileAtlas = sentinelAtlas
        Textures.TileAtlasQuads = sentinelQuads

        Textures.loadTileAtlas()

        T.assertEq(Textures.TileAtlas, sentinelAtlas, "should keep existing TileAtlas instance")
        T.assertEq(Textures.TileAtlasQuads, sentinelQuads, "should keep existing TileAtlasQuads table")

        Textures.TileAtlas = savedAtlas
        Textures.TileAtlasQuads = savedQuads
    end)
end)
