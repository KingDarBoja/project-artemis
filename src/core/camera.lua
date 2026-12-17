--- @class Camera 2D world camera supporting WASD panning and screen/world transforms.
--- @field x number Horizontal camera offset in world pixels.
--- @field y number Vertical camera offset in world pixels.
--- @field speed number Camera panning speed in pixels per second.
local Camera = {}

--- Create a new `Camera` instance.
--- @param x? number Initial horizontal offset in pixels (default `0`).
--- @param y? number Initial vertical offset in pixels (default `0`).
--- @param speed? number Panning speed in pixels per second (default `200`).
--- @return Camera # The newly created camera instance.
function Camera:new(x, y, speed)
    local this = {
        x = x or 0,
        y = y or 0,
        speed = speed or 200,
    }

    setmetatable(this, self)
    self.__index = self

    return this
end

--- Update camera position from WASD keyboard input.
--- @param dt number Time elapsed since the previous frame in seconds.
function Camera:update(dt)
    if love.keyboard.isDown("a") then
        self.x = self.x - self.speed * dt
    elseif love.keyboard.isDown("d") then
        self.x = self.x + self.speed * dt
    end

    if love.keyboard.isDown("w") then
        self.y = self.y - self.speed * dt
    elseif love.keyboard.isDown("s") then
        self.y = self.y + self.speed * dt
    end
end

--- Push the graphics transform stack and apply the camera translation.
function Camera:attach()
    love.graphics.push()
    love.graphics.translate(-self.x, -self.y)
end

--- Restore the graphics transform stack after world rendering.
function Camera:detach()
    love.graphics.pop()
end

--- Convert screen coordinates to world coordinates.
--- @param screenX number Screen X coordinate in pixels.
--- @param screenY number Screen Y coordinate in pixels.
--- @return number worldX # World X coordinate in pixels.
--- @return number worldY # World Y coordinate in pixels.
function Camera:screenToWorld(screenX, screenY)
    return screenX + self.x, screenY + self.y
end

--- Convert world coordinates to screen coordinates.
--- @param worldX number World X coordinate in pixels.
--- @param worldY number World Y coordinate in pixels.
--- @return number screenX # Screen X coordinate in pixels.
--- @return number screenY # Screen Y coordinate in pixels.
function Camera:worldToScreen(worldX, worldY)
    return worldX - self.x, worldY - self.y
end

return Camera
