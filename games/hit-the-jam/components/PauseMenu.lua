require "classes.Button"

PauseMenu = Object:extend()

local BUTTON_WIDTH = 210
local BUTTON_HEIGHT = 58
local BUTTON_GAP = 18
local PALETTE = {
    black = { 0, 0, 0, 1 },
    lightPink = { 254 / 255, 201 / 255, 237 / 255, 1 },
    darkPink = { 230 / 255, 0, 122 / 255, 1 },
    brightPink = { 253 / 255, 107 / 255, 214 / 255, 1 },
    white = { 1, 1, 1, 1 },
    gray = { 209 / 255, 209 / 255, 209 / 255, 1 }
}

function PauseMenu:new(onResume)
    assert(type(onResume) == "function", "PauseMenu requires an onResume callback")

    self.onResume = onResume
    self.selectedIndex = 1
    self.font = love.graphics.newFont("assets/fonts/font.ttf", 28)
    self.titleFont = love.graphics.newFont("assets/fonts/font.ttf", 36)

    local buttonX = (VIRTUAL_WIDTH - BUTTON_WIDTH) / 2
    local firstButtonY = VIRTUAL_HEIGHT / 2

    self.buttons = {
        Button({
            x = buttonX,
            y = firstButtonY,
            width = BUTTON_WIDTH,
            height = BUTTON_HEIGHT,
            text = "Resume",
            font = self.font,
            bgColor = PALETTE.darkPink,
            borderColor = PALETTE.gray,
            textColor = PALETTE.white,
            borderWidth = 2,
            onClick = function()
                self.onResume()
            end
        }),
        Button({
            x = buttonX,
            y = firstButtonY + BUTTON_HEIGHT + BUTTON_GAP,
            width = BUTTON_WIDTH,
            height = BUTTON_HEIGHT,
            text = "Quit",
            font = self.font,
            bgColor = PALETTE.darkPink,
            borderColor = PALETTE.gray,
            textColor = PALETTE.white,
            borderWidth = 2,
            onClick = function()
                love.event.quit()
            end
        })
    }

    self:updateSelection()
end

function PauseMenu:updateSelection()
    for index, button in ipairs(self.buttons) do
        button.active = index == self.selectedIndex
        if button.active then
            button.bgColor = PALETTE.lightPink
            button.borderColor = PALETTE.brightPink
            button.textColor = PALETTE.black
        else
            button.bgColor = PALETTE.darkPink
            button.borderColor = PALETTE.gray
            button.textColor = PALETTE.white
        end
    end
end

function PauseMenu:update()
    for _, button in ipairs(self.buttons) do
        if button:update() then
            return
        end
    end

    if love.keyboard.wasPressed("up") then
        self.selectedIndex = (self.selectedIndex - 2) % #self.buttons + 1
        self:updateSelection()
    elseif love.keyboard.wasPressed("down") then
        self.selectedIndex = self.selectedIndex % #self.buttons + 1
        self:updateSelection()
    elseif love.keyboard.wasPressed("return")
        or love.keyboard.wasPressed("kpenter")
        or love.keyboard.wasPressed("space") then
        self.buttons[self.selectedIndex]:click()
    end
end

function PauseMenu:render()
    local oldRed, oldGreen, oldBlue, oldAlpha = love.graphics.getColor()
    local oldFont = love.graphics.getFont()

    love.graphics.setColor(PALETTE.black[1], PALETTE.black[2], PALETTE.black[3], 0.82)
    love.graphics.rectangle("fill", 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)

    love.graphics.setColor(
        PALETTE.lightPink[1],
        PALETTE.lightPink[2],
        PALETTE.lightPink[3],
        PALETTE.lightPink[4]
    )
    love.graphics.setFont(self.titleFont)
    love.graphics.printf("Paused", 0, VIRTUAL_HEIGHT / 2 - 112, VIRTUAL_WIDTH, "center")

    for _, button in ipairs(self.buttons) do
        button:render()
    end

    love.graphics.setColor(oldRed, oldGreen, oldBlue, oldAlpha)
    love.graphics.setFont(oldFont)
end

return PauseMenu