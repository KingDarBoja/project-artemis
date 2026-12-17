local T = require("tests.test_runner")
local Camera = require("src.core.camera")

T.describe("src.core.camera", function()
    T.it("initializes with default position (0, 0) and speed 200", function()
        local cam = Camera:new()
        T.assertEq(cam.x, 0, "default x should be 0")
        T.assertEq(cam.y, 0, "default y should be 0")
        T.assertEq(cam.speed, 200, "default speed should be 200")
    end)

    T.it("initializes with custom position and speed", function()
        local cam = Camera:new(50, -30, 350)
        T.assertEq(cam.x, 50, "custom x should match")
        T.assertEq(cam.y, -30, "custom y should match")
        T.assertEq(cam.speed, 350, "custom speed should match")
    end)

    T.it("converts between screen and world coordinates bidirectionally", function()
        local cam = Camera:new(100, -50, 200)
        local wx, wy = cam:screenToWorld(25, 75)
        T.assertEq(wx, 125, "worldX should add camera.x")
        T.assertEq(wy, 25, "worldY should add camera.y")

        local sx, sy = cam:worldToScreen(wx, wy)
        T.assertEq(sx, 25, "screenX should round-trip")
        T.assertEq(sy, 75, "screenY should round-trip")
    end)

    T.it("pans along all four WASD directions scaled by dt and speed", function()
        local prevKeyboard = love.keyboard
        local pressed = {}
        love.keyboard = {
            isDown = function(key)
                return pressed[key] == true
            end,
        }

        local cam = Camera:new(0, 0, 100)

        pressed = { d = true, s = true }
        cam:update(0.5)
        T.assertEq(cam.x, 50, "holding D for 0.5s at speed 100 should move +50px")
        T.assertEq(cam.y, 50, "holding S for 0.5s at speed 100 should move +50px")

        pressed = { a = true, w = true }
        cam:update(0.25)
        T.assertEq(cam.x, 25, "holding A for 0.25s at speed 100 should move -25px")
        T.assertEq(cam.y, 25, "holding W for 0.25s at speed 100 should move -25px")

        love.keyboard = prevKeyboard
    end)
end)
