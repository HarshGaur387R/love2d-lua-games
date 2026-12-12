local push = require("libs.push")
require "src.dependencies"

local pixelFont

function love.load()
    print("[gfx]", love.graphics.getRendererInfo())
    love.graphics.setDefaultFilter("nearest", "nearest")
    pixelFont = love.graphics.newFont("assets/fonts/font.ttf", 32)

    push.setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, {
        upscale = "normal",
        canvas = false
    })

    CurrentChapter = CHAPTERS[1] -- This is temp. Change it from level selection state.
    CurrentLevel = 1

    GSprites = {
        ["Arrows"] = love.graphics.newImage("assets/images/arrow-buttons.png"),
        ["Drag"] = love.graphics.newImage("assets/images/arrow-drag.png"),
        ["HUD"] = love.graphics.newImage("assets/images/HitTheJamHUD.png")
    }
    GStateMachine = StateMachine {
        ["play"] = function() return PlayState() end,
        ["countDown"] = function() return CountDownState() end
    }

    SCORE = 0

    GStateMachine:change("countDown")

    love.keyboard.keysPressed = {}
    love.keyboard.keysReleased = {}
    love.touch.pressedTouches = {}
    love.touch.releasedTouches = {}
end

function love.resize(width, height)
    push.resize(width, height)
end

function love.keypressed(key)
    love.keyboard.keysPressed[key] = true
end

function love.keyreleased(key)
    love.keyboard.keysReleased[key] = true
end

function love.keyboard.wasPressed(key)
    if love.keyboard.keysPressed[key] then
        return true
    else
        return false
    end
end

function love.keyboard.wasReleased(key)
    if love.keyboard.keysReleased[key] then
        return true
    else
        return false
    end
end

function love.touchpressed(id, x, y)
    table.insert(love.touch.pressedTouches, { id = id, x = x, y = y })
end

function love.touchreleased(id, x, y)
    table.insert(love.touch.releasedTouches, { id = id, x = x, y = y })
end

function love.update(dt)
    if love.keyboard.wasPressed("escape") then
        love.event.quit()
    end

    GStateMachine:update(dt)

    love.keyboard.keysPressed = {}
    love.keyboard.keysReleased = {}
    love.touch.pressedTouches = {}
    love.touch.releasedTouches = {}
end

function love.draw()
    -- love.graphics.clear(0, 1, 0, 1) -- green, background color testing only

    push.start()
    -- love.graphics.clear(1, 0, 0, 1) -- red, canvas color, testing only
    love.graphics.setFont(pixelFont)

    GStateMachine:render()
    -- love.graphics.setColor(0, 1, 0, 1)
    -- love.graphics.print('FPS: ' .. tostring(love.timer.getFPS()), 6, 50)
    push.finish()
end
