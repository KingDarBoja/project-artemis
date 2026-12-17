local T = require("tests.test_runner")
local IsometricMap = require("src.world.isometric_map")
local Helpers = require("src.world.isometric_math")

T.describe("src.world.isometric_math", function()
    T.it("maps every flat tile center to its 1-based (row, col) coordinates", function()
        local map = IsometricMap:new({
            { 1, 1, 1 },
            { 1, 1, 1 },
            { 1, 1, 1 },
        }, true)
        map:createTiles()

        for row = 1, map.rows do
            for col = 1, map.columns do
                local tile = map:getTile(row, col)
                T.assertTrue(tile ~= nil)
                local cx = tile.sx + map.tileWidth * 0.5
                local cy = tile.sy + map.tileHeight * 0.5
                local pickedRow, pickedCol = Helpers.toGridCoordinate(map, cx, cy, 0, 0)
                T.assertEq(pickedRow, row, string.format("row mismatch at [%d,%d]", row, col))
                T.assertEq(pickedCol, col, string.format("col mismatch at [%d,%d]", row, col))
            end
        end
    end)

    T.it("accounts for cameraX and cameraY offsets in flat mode", function()
        local map = IsometricMap:new({ { 1, 1 }, { 1, 1 } }, true)
        map:createTiles()

        local tile = map:getTile(2, 1)
        T.assertTrue(tile ~= nil)
        local camX, camY = 120, -45
        local screenX = (tile.sx + map.tileWidth * 0.5) - camX
        local screenY = (tile.sy + map.tileHeight * 0.5) - camY

        local row, col = Helpers.toGridCoordinate(map, screenX, screenY, camX, camY)
        T.assertEq(row, 2)
        T.assertEq(col, 1)
    end)

    T.it("accounts for oz height offset and returns (-1, -1) outside grid in height mode", function()
        -- Tile ID 7 -> sprite index 8 (80px tall -> oz = 0)
        -- Tile ID 10 -> sprite index 11 (58px tall -> oz = 22)
        local map = IsometricMap:new({
            { 10, 7 },
            { 7, 10 },
        }, false)
        map:createTiles()

        local tile = map:getTile(1, 1)
        T.assertTrue(tile ~= nil)
        local cx = tile.sx + map.tileWidth * 0.5
        local cy = tile.sy + map.tileHeight * 0.5 + tile.oz

        local row, col = Helpers.toGridCoordinate(map, cx, cy, 0, 0)
        T.assertEq(row, 1)
        T.assertEq(col, 1)

        local missRow, missCol = Helpers.toGridCoordinate(map, -500, -500, 0, 0)
        T.assertEq(missRow, -1)
        T.assertEq(missCol, -1)
    end)
end)
