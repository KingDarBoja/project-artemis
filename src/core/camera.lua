--- @class CameraBounds
--- @field minX number Minimum allowed camera X offset in world pixels.
--- @field minY number Minimum allowed camera Y offset in world pixels.
--- @field maxX number Maximum allowed camera X offset in world pixels.
--- @field maxY number Maximum allowed camera Y offset in world pixels.

--- @class Camera 2D world camera supporting WASD/middle-mouse panning, zoom, world bounds, and transforms.
--- @field x number Horizontal camera offset in world pixels.
--- @field y number Vertical camera offset in world pixels.
--- @field speed number Camera panning speed in pixels per second.
--- @field zoom number Current zoom factor (1.0 = 100%).
--- @field minZoom number Minimum allowed zoom factor.
--- @field maxZoom number Maximum allowed zoom factor.
--- @field bounds CameraBounds? Optional world-space clamping bounds for `(x, y)`.
--- @field isDragging boolean Whether middle-mouse drag panning is active.
local Camera = {}

--- Create a new `Camera` instance.
--- @param x? number Initial horizontal offset in pixels (default `0`).
--- @param y? number Initial vertical offset in pixels (default `0`).
--- @param speed? number Panning speed in pixels per second (default `200`).
--- @param zoom? number Initial zoom factor (default `1`).
--- @param minZoom? number Minimum zoom factor (default `0.5`).
--- @param maxZoom? number Maximum zoom factor (default `3`).
--- @return Camera # The newly created camera instance.
function Camera:new(x, y, speed, zoom, minZoom, maxZoom)
    local lo = minZoom or 0.5
    local hi = maxZoom or 3
    local initialZoom = math.max(lo, math.min(hi, zoom or 1))

    local this = {
        x = x or 0,
        y = y or 0,
        speed = speed or 200,
        zoom = initialZoom,
        minZoom = lo,
        maxZoom = hi,
        bounds = nil,
        isDragging = false,
    }

    setmetatable(this, self)
    self.__index = self

    return this
end

--- Set world-space bounds for clamping camera `(x, y)` and immediately clamp.
--- @param minX number Minimum allowed camera X offset.
--- @param minY number Minimum allowed camera Y offset.
--- @param maxX number Maximum allowed camera X offset.
--- @param maxY number Maximum allowed camera Y offset.
function Camera:setBounds(minX, minY, maxX, maxY)
    self.bounds = {
        minX = minX,
        minY = minY,
        maxX = math.max(minX, maxX),
        maxY = math.max(minY, maxY),
    }
    self:clamp()
end

--- Remove camera world-space bounds.
function Camera:clearBounds()
    self.bounds = nil
end

--- Reset camera position and zoom back to the initial centered view (`0, 0`, zoom `1`).
function Camera:reset()
    self.x = 0
    self.y = 0
    self.zoom = math.max(self.minZoom, math.min(self.maxZoom, 1))
    self:clamp()
end

--- Clamp `(self.x, self.y)` to `self.bounds` if configured.
function Camera:clamp()
    if not self.bounds then
        return
    end
    self.x = math.max(self.bounds.minX, math.min(self.bounds.maxX, self.x))
    self.y = math.max(self.bounds.minY, math.min(self.bounds.maxY, self.y))
end

--- Adjust zoom by wheel/step delta, optionally anchoring at a screen point.
--- @param delta number Zoom steps (positive zooms in, negative zooms out).
--- @param focusScreenX? number Optional screen X coordinate to keep anchored.
--- @param focusScreenY? number Optional screen Y coordinate to keep anchored.
function Camera:zoomBy(delta, focusScreenX, focusScreenY)
    if delta == 0 then
        return
    end

    local newZoom = math.max(self.minZoom, math.min(self.maxZoom, self.zoom * (1.1 ^ delta)))
    if newZoom == self.zoom then
        return
    end

    if focusScreenX and focusScreenY then
        local worldX, worldY = self:screenToWorld(focusScreenX, focusScreenY)
        self.zoom = newZoom
        self.x = worldX - focusScreenX / newZoom
        self.y = worldY - focusScreenY / newZoom
    else
        self.zoom = newZoom
    end

    self:clamp()
end

--- Update camera position from WASD keyboard input.
--- @param dt number Time elapsed since the previous frame in seconds.
function Camera:update(dt)
    local step = (self.speed * dt) / self.zoom

    if love.keyboard.isDown("a") then
        self.x = self.x - step
    elseif love.keyboard.isDown("d") then
        self.x = self.x + step
    end

    if love.keyboard.isDown("w") then
        self.y = self.y - step
    elseif love.keyboard.isDown("s") then
        self.y = self.y + step
    end

    self:clamp()
end

--- Begin middle-mouse drag panning when button 3 is pressed.
--- @param _x number Mouse X coordinate (unused).
--- @param _y number Mouse Y coordinate (unused).
--- @param button integer Mouse button index (`3` = middle mouse).
function Camera:mousepressed(_x, _y, button)
    if button == 3 then
        self.isDragging = true
    end
end

--- End middle-mouse drag panning when button 3 is released.
--- @param _x number Mouse X coordinate (unused).
--- @param _y number Mouse Y coordinate (unused).
--- @param button integer Mouse button index (`3` = middle mouse).
function Camera:mousereleased(_x, _y, button)
    if button == 3 then
        self.isDragging = false
    end
end

--- Pan camera by screen-space mouse delta while middle-mouse dragging.
--- @param dx number Horizontal mouse delta in screen pixels.
--- @param dy number Vertical mouse delta in screen pixels.
function Camera:mousemoved(dx, dy)
    if not self.isDragging then
        return
    end

    self.x = self.x - dx / self.zoom
    self.y = self.y - dy / self.zoom
    self:clamp()
end

--- Push the graphics transform stack and apply camera scale and translation.
function Camera:attach()
    love.graphics.push()
    love.graphics.scale(self.zoom, self.zoom)
    love.graphics.translate(-self.x, -self.y)
end

--- Restore the graphics transform stack after world rendering.
function Camera.detach()
    love.graphics.pop()
end

--- Convert screen coordinates to world coordinates, accounting for pan and zoom.
--- @param screenX number Screen X coordinate in pixels.
--- @param screenY number Screen Y coordinate in pixels.
--- @return number worldX # World X coordinate in pixels.
--- @return number worldY # World Y coordinate in pixels.
function Camera:screenToWorld(screenX, screenY)
    return screenX / self.zoom + self.x, screenY / self.zoom + self.y
end

--- Convert world coordinates to screen coordinates, accounting for pan and zoom.
--- @param worldX number World X coordinate in pixels.
--- @param worldY number World Y coordinate in pixels.
--- @return number screenX # Screen X coordinate in pixels.
--- @return number screenY # Screen Y coordinate in pixels.
function Camera:worldToScreen(worldX, worldY)
    return (worldX - self.x) * self.zoom, (worldY - self.y) * self.zoom
end

return Camera
