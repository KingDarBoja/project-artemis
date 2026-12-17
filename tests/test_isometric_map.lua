local T = require("tests.test_runner")
local IsometricMap = require("src.world.isometric_map")
local MapTile = require("src.world.isometric_tile")

T.describe("IsometricMap", function()
    T.it("rejects empty, ragged, and sparse grids", function()
        T.assertError(function() IsometricMap:new({}) end, "empty grid")
        T.assertError(function() IsometricMap:new({ {} }) end, "empty row")
        T.assertError(function() IsometricMap:new({ { 1, 1 }, { 1 } }) end, "ragged shorter row")
        T.assertError(function() IsometricMap:new({ { 1, 1 }, { 1, 1, 1 } }) end, "ragged longer row")
        T.assertError(function() IsometricMap:new({ { 1, nil, 1 }, { 1, 1, 1 } }) end, "sparse hole")
    end)

    T.it("supports rectangular grids with 1-based indexing", function()
        local grid = {
            { 0, 1, 2, 3 },
            { 4, 5, 6, 7 },
        }
        local map = IsometricMap:new(grid, true)
        map:createTiles()

        T.assertEq(map.rows, 2)
        T.assertEq(map.columns, 4)
        T.assertTrue(map:getTile(1, 1) ~= nil, "top-left tile exists")
        T.assertTrue(map:getTile(2, 4) ~= nil, "bottom-right tile exists")
        T.assertNil(map:getTile(0, 1), "row 0 is out of bounds")
        T.assertNil(map:getTile(1, 0), "col 0 is out of bounds")
        T.assertNil(map:getTile(3, 1), "row > rows is out of bounds")
        T.assertNil(map:getTile(1, 5), "col > columns is out of bounds")
    end)

    T.it("keeps getGridValue and setGridValue strictly grid-only", function()
        local grid = {
            { 0, 1 },
            { 2, 3 },
        }
        local map = IsometricMap:new(grid, true)
        map:createTiles()

        T.assertEq(map:getGridValue(1, 2), 1)
        T.assertNil(map:getGridValue(0, 1))

        local tileBefore = map:getTile(1, 2)
        T.assertTrue(tileBefore ~= nil)
        local oldVal = tileBefore.tValue

        T.assertTrue(map:setGridValue(1, 2, 10))
        T.assertEq(map:getGridValue(1, 2), 10)
        T.assertEq(tileBefore.tValue, oldVal, "setGridValue should not mutate MapTile")

        local okOutOfBounds = map:setGridValue(5, 5, 1)
        T.assertEq(okOutOfBounds, false)
    end)

    T.it("updates tile positions on recenter", function()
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

    T.it("allows replacing a MapTile via setTile", function()
        local map = IsometricMap:new({ { 0, 1 }, { 1, 0 } }, true)
        map:createTiles()

        local replacement = MapTile:new({ row = 1, col = 1 }, { x = map.ox, y = map.oy }, 5)
        T.assertTrue(map:setTile(1, 1, replacement))
        T.assertEq(map:getTile(1, 1), replacement)
        T.assertEq(map:setTile(0, 1, replacement), false)
    end)
end)
