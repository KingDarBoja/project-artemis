local T = require("tests.test_runner")
local DebugOverlay = require("src.ui.debug_overlay")
local IsometricMap = require("src.world.isometric_map")
local Constants = require("src.core.constants")

T.describe("src.ui.debug_overlay", function()
    T.it("draws X, Y, and Z axis lines and labels relative to tile [1, 1] oz offset", function()
        local linesDrawn = {}
        local printsDrawn = {}

        local origLine = love.graphics.line
        local origPrint = love.graphics.print
        love.graphics.line = function(x1, y1, x2, y2)
            table.insert(linesDrawn, { x1 = x1, y1 = y1, x2 = x2, y2 = y2 })
        end
        love.graphics.print = function(text, x, y)
            table.insert(printsDrawn, { text = text, x = x, y = y })
        end

        -- Tile ID 7 -> sprite index 8 (80px tall -> oz = 0)
        -- Tile ID 0 -> sprite index 1 (65px tall -> oz = 15)
        local map = IsometricMap:new({ { 0, 1 }, { 1, 0 } }, false)
        map:createTiles()

        DebugOverlay.drawAxes(map, 40)

        T.assertEq(#linesDrawn, 3, "should draw 3 axis lines (X, Y, Z)")
        T.assertEq(#printsDrawn, 3, "should draw 3 axis labels")

        local expectedOx = map.ox + Constants.MAP_TILE_WIDTH * 0.5
        local expectedOy = map.oy + 15
        T.assertEq(linesDrawn[1].x1, expectedOx, "X axis should start at map ox center")
        T.assertEq(linesDrawn[1].y1, expectedOy, "X axis should include tile [1, 1] oz offset")
        T.assertEq(printsDrawn[1].text, "X (col)")
        T.assertEq(printsDrawn[2].text, "Y (row)")
        T.assertEq(printsDrawn[3].text, "Z")

        love.graphics.line = origLine
        love.graphics.print = origPrint
    end)
end)
