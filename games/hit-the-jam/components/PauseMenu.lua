require "classes.Button"

PauseMenu = Object:extend()

local BUTTON_WIDTH = 210
local BUTTON_HEIGHT = 58
local BUTTON_GAP = 18

function PauseMenu:new(onResume)
    assert(type(onResume) == "function", "PauseMenu requires an onResume callback")

    self.onResume = onResume
    self.selectedIndex = 1
    self.font = love.graphics.newFont("assets/fonts/font.ttf", 28)
    self.titleFont = love.graphics.newFont("assets/fonts/font.ttf", 36)
    self.confirmingQuit = false

    local buttonX = (VIRTUAL_WIDTH - BUTTON_WIDTH) / 2
    local firstButtonY = VIRTUAL_HEIGHT / 2

    self.menuButtons = {
        Button({
            x = buttonX,
            y = firstButtonY,
            width = BUTTON_WIDTH,
            height = BUTTON_HEIGHT,
            text = "Resume",
            font = self.font,
            bgColor = THEME_COLORS.darkPink,
            borderColor = THEME_COLORS.gray,
            textColor = THEME_COLORS.white,
            borderWidth = 2,
            onClick = function()
                GSounds["confirm"]:play()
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
            bgColor = THEME_COLORS.darkPink,
            borderColor = THEME_COLORS.gray,
            textColor = THEME_COLORS.white,
            borderWidth = 2,
            onClick = function()
                GSounds["confirm"]:play()
                self.confirmingQuit = true
                self.selectedIndex = 1
                self.buttons = self.confirmButtons
                self:updateSelection()
            end
        })
    }

    self.confirmButtons = {
        Button({
            x = buttonX,
            y = firstButtonY,
            width = BUTTON_WIDTH,
            height = BUTTON_HEIGHT,
            text = "Cancel",
            font = self.font,
            bgColor = THEME_COLORS.darkPink,
            borderColor = THEME_COLORS.gray,
            textColor = THEME_COLORS.white,
            borderWidth = 2,
            onClick = function()
                GSounds["confirm"]:play()
                self.confirmingQuit = false
                self.selectedIndex = 2
                self.buttons = self.menuButtons
                self:updateSelection()
            end
        }),
        Button({
            x = buttonX,
            y = firstButtonY + BUTTON_HEIGHT + BUTTON_GAP,
            width = BUTTON_WIDTH,
            height = BUTTON_HEIGHT,
            text = "Quit",
            font = self.font,
            bgColor = THEME_COLORS.darkPink,
            borderColor = THEME_COLORS.gray,
            textColor = THEME_COLORS.white,
            borderWidth = 2,
            onClick = function()
                GSounds["confirm"]:play()
                love.event.quit()
            end
        })
    }

    self.buttons = self.menuButtons
    self:resize()
    self:updateSelection()
end

function PauseMenu:resize()
    local buttonX = (VIRTUAL_WIDTH - BUTTON_WIDTH) / 2
    local firstButtonY = VIRTUAL_HEIGHT / 2

    for _, buttons in ipairs({ self.menuButtons, self.confirmButtons }) do
        buttons[1].x = buttonX
        buttons[1].y = firstButtonY
        buttons[2].x = buttonX
        buttons[2].y = firstButtonY + BUTTON_HEIGHT + BUTTON_GAP
    end
end

function PauseMenu:updateSelection()
    for index, button in ipairs(self.buttons) do
        button.active = index == self.selectedIndex
        if button.active then
            button.bgColor = THEME_COLORS.lightPink
            button.borderColor = THEME_COLORS.brightPink
            button.textColor = THEME_COLORS.black
        else
            button.bgColor = THEME_COLORS.darkPink
            button.borderColor = THEME_COLORS.gray
            button.textColor = THEME_COLORS.white
        end
    end
end

function PauseMenu:update()
    for _, button in ipairs(self.buttons) do
        if button:update() then
            return
        end
    end

    if self.confirmingQuit and love.keyboard.wasPressed("escape") then
        self.confirmButtons[1]:click()
    elseif love.keyboard.wasPressed("up") then
        self.selectedIndex = (self.selectedIndex - 2) % #self.buttons + 1
        self:updateSelection()
        GSounds["Select"]:play()
    elseif love.keyboard.wasPressed("down") then
        self.selectedIndex = self.selectedIndex % #self.buttons + 1
        self:updateSelection()
        GSounds["Select"]:play()
    elseif love.keyboard.wasPressed("return")
        or love.keyboard.wasPressed("kpenter")
        or love.keyboard.wasPressed("space") then
        self.buttons[self.selectedIndex]:click()
    end
end

function PauseMenu:render()
    local oldRed, oldGreen, oldBlue, oldAlpha = love.graphics.getColor()
    local oldFont = love.graphics.getFont()

    love.graphics.setColor(THEME_COLORS.black[1], THEME_COLORS.black[2], THEME_COLORS.black[3], 0.82)
    love.graphics.rectangle("fill", 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)

    love.graphics.setColor(
        THEME_COLORS.lightPink[1],
        THEME_COLORS.lightPink[2],
        THEME_COLORS.lightPink[3],
        1
    )
    love.graphics.setFont(self.titleFont)
    local title = self.confirmingQuit and "Quit game?" or "Paused"
    love.graphics.printf(title, 0, VIRTUAL_HEIGHT / 2 - 112, VIRTUAL_WIDTH, "center")

    for _, button in ipairs(self.buttons) do
        button:render()
    end

    love.graphics.setColor(oldRed, oldGreen, oldBlue, oldAlpha)
    love.graphics.setFont(oldFont)
end

return PauseMenu