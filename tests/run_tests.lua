local TestRunner = require("tests.test_runner")
local Textures = require("src.core.assets")

--- Minimal headless LÖVE graphics mock so unit tests run without a window/GPU.
local function setupHeadlessMocks()
    if not love.graphics then
        love.graphics = {}
    end

    love.graphics.getWidth = love.graphics.getWidth or function()
        return 1280
    end
    love.graphics.getHeight = love.graphics.getHeight or function()
        return 720
    end
    love.graphics.setLineWidth = love.graphics.setLineWidth or function() end
    love.graphics.setColor = love.graphics.setColor or function() end
    love.graphics.line = love.graphics.line or function() end
    love.graphics.print = love.graphics.print or function() end
    love.graphics.newImage = love.graphics.newImage
        or function()
            return {
                getDimensions = function()
                    return 700, 400
                end,
            }
        end
    love.graphics.newQuad = love.graphics.newQuad
        or function(x, y, w, h)
            return {
                getViewport = function()
                    return x, y, w, h
                end,
            }
        end
    love.graphics.newSpriteBatch = love.graphics.newSpriteBatch
        or function()
            return {
                clear = function() end,
                add = function() end,
            }
        end

    -- Populate mock atlas & quads with realistic heights (65px, 80px, 58px).
    Textures.TileAtlas = {}
    Textures.TileAtlasQuads = {}
    local heights = {
        [8] = 80,
        [9] = 80,
        [10] = 80,
        [11] = 58,
        [12] = 58,
        [14] = 58,
        [15] = 58,
        [16] = 58,
        [20] = 58,
        [22] = 58,
        [24] = 58,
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

-- Core module tests
require("tests.core.test_constants")
require("tests.core.test_assets")
require("tests.core.test_camera")

-- World module tests
require("tests.world.test_isometric_tile")
require("tests.world.test_isometric_map")
require("tests.world.test_isometric_math")
require("tests.world.test_maps")

-- UI module tests
require("tests.ui.test_debug_overlay")

return TestRunner.summary()
