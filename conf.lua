--- Setup some configuration options before the LÖVE modules are loaded.
--- @param t LoveConfig Default configuration table.
function love.conf(t)
    t.window.title = "Project Artemis"

    t.console = true

    t.window.width = 1280
    t.window.height = 720

    t.window.resizable = true
    t.window.fullscreen = false
    t.window.fullscreentype = "desktop"

    -- Disable window/audio modules when running headless tests (`love . --test`).
    for _, v in ipairs(arg or {}) do
        if v == "--test" then
            t.window = false
            t.modules.window = false
            t.modules.graphics = false
            t.modules.audio = false
            t.modules.sound = false
            break
        end
    end
end

