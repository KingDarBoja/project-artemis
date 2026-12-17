local TestRunner = require("tests.test_runner")
local Textures = require("src.core.assets")

--- Minimal headless LÖVE graphics mock so unit tests run without a window/GPU.
local function setupHeadlessMocks()
    if not love.graphics then
        love.graphics = {}
    end

    love.graphics.getWidth = love.graphics.getWidth or function() return 1280 end
    love.graphics.getHeight = love.graphics.getHeight or function() return 720 end
    love.graphics.newSpriteBatch = love.graphics.newSpriteBatch or function()
        return {
            clear = function() end,
            add = function() end,
        }
    end

    -- Populate mock atlas & quads with realistic heights (65px, 80px, 58px).
    Textures.TileAtlas = {}
    Textures.TileAtlasQuads = {}
    local heights = {
        [8] = 80, [9] = 80, [10] = 80,
        [11] = 58, [12] = 58, [14] = 58, [15] = 58, [16] = 58, [20] = 58, [22] = 58, [24] = 58,
    }
    for i = 1, 35 do
        local h = heights[i] or 65
        Textures.TileAtlasQuads[i] = {
            getViewport = function()
                return 0, 0, 100, h
            end,
        }
    end
end

setupHeadlessMocks()

require("tests.test_isometric_map")
require("tests.test_isometric_math")
require("tests.test_camera_and_maps")

return TestRunner.summary()
