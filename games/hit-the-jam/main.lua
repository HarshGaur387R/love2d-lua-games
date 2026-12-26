local push = require("libs.push")
require "src.dependencies"

local pixelFont
local BASE_VIRTUAL_HEIGHT = VIRTUAL_HEIGHT
local PUSH_SETTINGS = {
    upscale = "normal",
    canvas = false
}

local function getVirtualHeight(width, height)
    if love.system.getOS() == "Android" and width > 0 and height > 0 then
        return math.max(1, math.floor(VIRTUAL_WIDTH * height / width + 0.5))
    end

    return BASE_VIRTUAL_HEIGHT
end

local function setupVirtualScreen(width, height)
    if width <= 0 or height <= 0 then
        return
    end

    local virtualHeight = getVirtualHeight(width, height)
    local viewportChanged = virtualHeight ~= VIRTUAL_HEIGHT

    VIRTUAL_HEIGHT = virtualHeight

    if viewportChanged then
        push.setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, PUSH_SETTINGS)
    else
        push.resize(width, height)
    end

    if viewportChanged and GStateMachine
        and GStateMachine.current
        and GStateMachine.current.resize then
        GStateMachine.current:resize()
    end
end

function love.load()
    print("[gfx]", love.graphics.getRendererInfo())
    love.graphics.setDefaultFilter("nearest", "nearest")
    pixelFont = love.graphics.newFont("assets/fonts/font.ttf", 32)

    local screenWidth, screenHeight = love.graphics.getDimensions()
    VIRTUAL_HEIGHT = getVirtualHeight(screenWidth, screenHeight)
    push.setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, PUSH_SETTINGS)

    CurrentChapter = CHAPTERS[1] -- This is temp. Change it from level selection state.
    CurrentLevel = 1

    GSprites = {
        ["Arrows"] = love.graphics.newImage("assets/images/arrow-buttons.png"),
        ["Drag"] = love.graphics.newImage("assets/images/arrow-drag.png"),
        ["HUD"] = love.graphics.newImage("assets/images/HitTheJamHUD.png")
    }
    local beepContents, beepReadError = love.filesystem.read("assets/sfx/beep.mp3")
    assert(beepContents, string.format("Unable to read sound asset 'assets/sfx/beep.mp3': %s", beepReadError))
    GSounds = {
        ["Select"] = love.audio.newSource("assets/sfx/select-sound.mp3", "static"),
        ["Beep"] = love.audio.newSource(
            love.filesystem.newFileData(beepContents, "beep.wav"),
            "static"
        ),
        ["confirm"] = love.audio.newSource("assets/sfx/confirm-sound.mp3", "static")
    }
    GStateMachine = StateMachine {
        ["play"] = function() return PlayState() end,
        ["countDown"] = function() return CountDownState() end,
        ["levelSelectorState"] = function() return LevelSelectorState() end
    }

    SCORE = 0

    GStateMachine:change("levelSelectorState")

    love.keyboard.keysPressed = {}
    love.keyboard.keysReleased = {}
    love.touch.pressedTouches = {}
    love.touch.releasedTouches = {}
end

function love.resize(width, height)
    setupVirtualScreen(width, height)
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
