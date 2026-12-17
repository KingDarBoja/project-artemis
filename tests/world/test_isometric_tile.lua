local T = require("tests.test_runner")
local MapTile = require("src.world.isometric_tile")
local Constants = require("src.core.constants")

T.describe("src.world.isometric_tile", function()
    T.it("computes 1-based isometric screen coordinates and oz height offset", function()
        -- Sprite index 1 has height 65 -> oz = 80 - 65 = 15
        local tile = MapTile:new({ row = 1, col = 2 }, { x = 500, y = 100 }, 1)

        T.assertEq(tile.pos.row, 1)
        T.assertEq(tile.pos.col, 2)
        T.assertEq(tile.tValue, 1)
        T.assertEq(tile.oz, Constants.MAX_MAP_TILE_HEIGHT - 65)
        -- (col-1) - (row-1) = 1 - 0 = 1 -> sx = 500 + 50 = 550
        T.assertEq(tile.sx, 550, "col advances down-right (+X)")
        -- (col-1) + (row-1) = 1 + 0 = 1 -> sy = 100 + 25 = 125
        T.assertEq(tile.sy, 125, "sy should step down by half tileHeight")
        T.assertEq(tile.highlighted, false)
    end)

    T.it("errors on out-of-range sprite indices in new() and updateValue()", function()
        T.assertError(function()
            MapTile:new({ row = 1, col = 1 }, { x = 0, y = 0 }, 0)
        end, "sprite index 0 should be rejected")

        T.assertError(function()
            MapTile:new({ row = 1, col = 1 }, { x = 0, y = 0 }, 999)
        end, "sprite index 999 should be rejected")

        local tile = MapTile:new({ row = 1, col = 1 }, { x = 0, y = 0 }, 1)
        T.assertError(function()
            tile:updateValue(-1)
        end, "updateValue(-1) should be rejected")
    end)

    T.it("updates quad, tValue, and oz when updateValue() is called", function()
        local tile = MapTile:new({ row = 1, col = 1 }, { x = 0, y = 0 }, 1)
        T.assertEq(tile.oz, 15, "initial oz for 65px tile should be 15")

        -- Sprite index 8 has height 80 -> oz = 0
        tile:updateValue(8)
        T.assertEq(tile.tValue, 8)
        T.assertEq(tile.oz, 0, "updated oz for 80px tile should be 0")
    end)

    T.it("sets explicit highlight state via setHighlight(enabled)", function()
        local tile = MapTile:new({ row = 1, col = 1 }, { x = 0, y = 0 }, 1)
        tile:setHighlight(true)
        T.assertEq(tile.highlighted, true)
        tile:setHighlight(true)
        T.assertEq(tile.highlighted, true, "calling setHighlight(true) twice remains true")
        tile:setHighlight(false)
        T.assertEq(tile.highlighted, false)
    end)
end)
