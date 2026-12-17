local T = require("tests.test_runner")
local Constants = require("src.core.constants")

T.describe("src.core.constants", function()
    T.it("defines positive isometric tile dimensions and max tile height", function()
        T.assertEq(Constants.MAP_TILE_WIDTH, 100, "MAP_TILE_WIDTH should be 100px")
        T.assertEq(Constants.MAP_TILE_HEIGHT, 50, "MAP_TILE_HEIGHT should be 50px")
        T.assertEq(Constants.MAX_MAP_TILE_HEIGHT, 80, "MAX_MAP_TILE_HEIGHT should be 80px")
        T.assertTrue(
            Constants.MAX_MAP_TILE_HEIGHT >= Constants.MAP_TILE_HEIGHT,
            "MAX_MAP_TILE_HEIGHT should be at least MAP_TILE_HEIGHT"
        )
    end)
end)
