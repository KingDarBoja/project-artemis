local T = require("tests.test_runner")
local Camera = require("src.core.camera")

T.describe("src.core.camera", function()
    T.it("initializes with default position (0, 0), speed 200, and zoom 1", function()
        local cam = Camera:new()
        T.assertEq(cam.x, 0, "default x should be 0")
        T.assertEq(cam.y, 0, "default y should be 0")
        T.assertEq(cam.speed, 200, "default speed should be 200")
        T.assertEq(cam.zoom, 1, "default zoom should be 1")
    end)

    T.it("initializes with custom position, speed, and clamped zoom", function()
        local cam = Camera:new(50, -30, 350, 10, 0.5, 3)
        T.assertEq(cam.x, 50, "custom x should match")
        T.assertEq(cam.y, -30, "custom y should match")
        T.assertEq(cam.speed, 350, "custom speed should match")
        T.assertEq(cam.zoom, 3, "initial zoom should clamp to maxZoom")
    end)

    T.it("converts between screen and world coordinates with pan and zoom", function()
        local cam = Camera:new(100, -50, 200, 2)
        local wx, wy = cam:screenToWorld(200, 100)
        -- 200 / 2 + 100 = 200, 100 / 2 + (-50) = 0
        T.assertEq(wx, 200, "worldX should divide by zoom and add camera.x")
        T.assertEq(wy, 0, "worldY should divide by zoom and add camera.y")

        local sx, sy = cam:worldToScreen(wx, wy)
        T.assertEq(sx, 200, "screenX should round-trip")
        T.assertEq(sy, 100, "screenY should round-trip")
    end)

    T.it("zooms around a focus point and clamps to minZoom/maxZoom", function()
        local cam = Camera:new(0, 0, 200, 1, 0.5, 2)
        local focusX, focusY = 400, 300
        local worldBeforeX, worldBeforeY = cam:screenToWorld(focusX, focusY)

        cam:zoomBy(3, focusX, focusY)
        T.assertTrue(cam.zoom > 1 and cam.zoom <= 2, "zoom should increase within bounds")
        local worldAfterX, worldAfterY = cam:screenToWorld(focusX, focusY)
        T.assertTrue(math.abs(worldAfterX - worldBeforeX) < 1e-6, "focus worldX should stay anchored")
        T.assertTrue(math.abs(worldAfterY - worldBeforeY) < 1e-6, "focus worldY should stay anchored")

        cam:zoomBy(-100)
        T.assertEq(cam.zoom, 0.5, "zoom should clamp to minZoom")
        cam:zoomBy(100)
        T.assertEq(cam.zoom, 2, "zoom should clamp to maxZoom")
    end)

    T.it("pans along WASD and clamps to configured world bounds", function()
        local prevKeyboard = love.keyboard
        local pressed = {}
        love.keyboard = {
            isDown = function(key)
                return pressed[key] == true
            end,
        }

        local cam = Camera:new(0, 0, 100)
        cam:setBounds(-40, -40, 40, 40)

        pressed = { d = true, s = true }
        cam:update(1.0)
        T.assertEq(cam.x, 40, "x should clamp to maxX")
        T.assertEq(cam.y, 40, "y should clamp to maxY")

        pressed = { a = true, w = true }
        cam:update(2.0)
        T.assertEq(cam.x, -40, "x should clamp to minX")
        T.assertEq(cam.y, -40, "y should clamp to minY")

        cam:clearBounds()
        cam:update(1.0)
        T.assertEq(cam.x, -140, "x should pan freely after clearBounds")

        love.keyboard = prevKeyboard
    end)

    T.it("resets position and zoom to initial centered view via reset()", function()
        local cam = Camera:new(150, -80, 200, 2)
        cam:reset()
        T.assertEq(cam.x, 0, "reset should restore x to 0")
        T.assertEq(cam.y, 0, "reset should restore y to 0")
        T.assertEq(cam.zoom, 1, "reset should restore zoom to 1")
    end)

    T.it("pans via middle-mouse drag scaled by zoom and respects bounds", function()
        local cam = Camera:new(0, 0, 200, 2)
        cam:setBounds(-100, -100, 100, 100)

        -- Non-middle button does not drag
        cam:mousepressed(0, 0, 1)
        cam:mousemoved(40, 20)
        T.assertEq(cam.x, 0)
        T.assertEq(cam.y, 0)

        -- Middle mouse (button 3) drags inversely by delta / zoom
        cam:mousepressed(0, 0, 3)
        cam:mousemoved(-40, 20)
        T.assertEq(cam.x, 20, "dx = -40 at zoom 2 should pan +20")
        T.assertEq(cam.y, -10, "dy = +20 at zoom 2 should pan -10")

        cam:mousereleased(0, 0, 3)
        cam:mousemoved(100, 100)
        T.assertEq(cam.x, 20, "should stop panning after mousereleased")
    end)
end)
