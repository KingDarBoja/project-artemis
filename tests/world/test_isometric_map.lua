local T = require("tests.test_runner")
local IsometricMap = require("src.world.isometric_map")
local MapTile = require("src.world.isometric_tile")

T.describe("src.world.isometric_map", function()
    T.it("rejects empty, non-table, ragged, and sparse grids", function()
        T.assertError(function()
            IsometricMap:new({})
        end, "empty grid")
        T.assertError(function()
            IsometricMap:new({ {} })
        end, "empty first row")
        T.assertError(function()
            IsometricMap:new({ { 1, 1 }, "bad" })
        end, "non-table row")
        T.assertError(function()
            IsometricMap:new({ { 1, 1 }, { 1 } })
        end, "ragged shorter row")
        T.assertError(function()
            IsometricMap:new({ { 1, 1 }, { 1, 1, 1 } })
        end, "ragged longer row")
        T.assertError(function()
            IsometricMap:new({ { 1, nil, 1 }, { 1, 1, 1 } })
        end, "sparse hole")
    end)

    T.it("supports rectangular grids with 1-based bounds and returns nil outside", function()
        local grid = {
            { 0, 1, 2, 3 },
            { 4, 5, 6, 7 },
        }
        local map = IsometricMap:new(grid, true)
        map:createTiles()

        T.assertEq(map.rows, 2, "rows should equal #grid")
        T.assertEq(map.columns, 4, "columns should equal #grid[1]")
        T.assertTrue(map:getTile(1, 1) ~= nil, "tile [1, 1] should exist")
        T.assertTrue(map:getTile(2, 4) ~= nil, "tile [2, 4] should exist")
        T.assertNil(map:getTile(0, 1), "row 0 should return nil")
        T.assertNil(map:getTile(1, 0), "col 0 should return nil")
        T.assertNil(map:getTile(3, 1), "row > rows should return nil")
        T.assertNil(map:getTile(1, 5), "col > columns should return nil")
    end)

    T.it("keeps getGridValue() and setGridValue() strictly grid-only", function()
        local map = IsometricMap:new({
            { 0, 1 },
            { 2, 3 },
        }, true)
        map:createTiles()

        T.assertEq(map:getGridValue(1, 2), 1)
        T.assertNil(map:getGridValue(0, 1))
        T.assertNil(map:getGridValue(1, 3))

        local tileBefore = map:getTile(1, 2)
        T.assertTrue(tileBefore ~= nil)
        local originalSpriteVal = tileBefore.tValue

        T.assertTrue(map:setGridValue(1, 2, 10))
        T.assertEq(map:getGridValue(1, 2), 10)
        T.assertEq(tileBefore.tValue, originalSpriteVal, "setGridValue must not mutate MapTile")

        T.assertEq(map:setGridValue(5, 5, 1), false, "out-of-bounds setGridValue returns false")
    end)

    T.it("recenters ox, oy, and all tile screen positions on window resize", function()
        local map = IsometricMap:new({ { 1, 1 }, { 1, 1 } }, true)
        map:createTiles()

        map:recenter(800, 600)
        T.assertEq(map.ox, 800 * 0.5 - map.tileWidth * 0.5)
        local expectedHeight = (2 + 2) * map.tileHeight * 0.5
        T.assertEq(map.oy, (600 - expectedHeight) * 0.5)

        local t11 = map:getTile(1, 1)
        T.assertTrue(t11 ~= nil)
        T.assertEq(t11.sx, map.ox)
        T.assertEq(t11.sy, map.oy)
    end)

    T.it("replaces a MapTile via setTile() and guards uninitialized or invalid calls", function()
        local uninitialized = IsometricMap:new({ { 0, 1 }, { 1, 0 } }, true)
        local dummyTile = MapTile:new({ row = 1, col = 1 }, { x = 0, y = 0 }, 1)
        T.assertNil(uninitialized:getTile(1, 1), "getTile before createTiles returns nil")
        T.assertEq(uninitialized:setTile(1, 1, dummyTile), false, "setTile before createTiles returns false")

        uninitialized:createTiles()
        local replacement = MapTile:new({ row = 1, col = 1 }, { x = uninitialized.ox, y = uninitialized.oy }, 5)
        T.assertTrue(uninitialized:setTile(1, 1, replacement))
        T.assertEq(uninitialized:getTile(1, 1), replacement)
        T.assertEq(uninitialized:setTile(0, 1, replacement), false)
    end)

    T.it("computes world-space bounding box via getWorldBounds()", function()
        local map = IsometricMap:new({ { 1, 1 }, { 1, 1 } }, true)
        local minX, minY, maxX, maxY = map:getWorldBounds()
        T.assertEq(minX, map.ox - map.tileWidth * 0.5)
        T.assertEq(maxX, map.ox + map.tileWidth + map.tileWidth * 0.5)
        T.assertEq(minY, map.oy)
        T.assertTrue(maxY > minY, "maxY should exceed minY")
    end)

    T.it("splits large maps into chunks and performs frustum culling", function()
        local grid = {}
        for r = 1, 20 do
            grid[r] = {}
            for c = 1, 20 do
                grid[r][c] = 1
            end
        end

        local map = IsometricMap:new(grid, true, 16)
        map:createTiles()

        T.assertEq(map.chunkRows, 2, "20 rows at chunkSize 16 should create 2 chunk rows")
        T.assertEq(map.chunkCols, 2, "20 cols at chunkSize 16 should create 2 chunk cols")

        local topChunk = map.chunks[1][1]
        T.assertTrue(
            map:isChunkVisible(
                topChunk,
                topChunk.minX + map.ox,
                topChunk.minY + map.oy,
                topChunk.maxX + map.ox,
                topChunk.maxY + map.oy
            ),
            "chunk overlapping view should be visible"
        )
        T.assertEq(
            map:isChunkVisible(topChunk, 50000, 50000, 50500, 50500),
            false,
            "far offscreen chunk should be culled"
        )
    end)
end)
