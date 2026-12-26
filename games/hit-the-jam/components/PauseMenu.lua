require "classes.Button"

PauseMenu = Object:extend()

local BUTTON_WIDTH = 210
local BUTTON_GAP = 18
local TITLE_BUTTON_GAP = 24

function PauseMenu:new(onResume, onMenu)
    assert(type(onResume) == "function", "PauseMenu requires an onResume callback")
    assert(type(onMenu) == "function", "PauseMenu requires an onMenu callback")

    local buttonQuads = GetHUDQuads("text-button")
    local _, _, buttonImageWidth, buttonImageHeight = buttonQuads.default:getViewport()

    self.onResume = onResume
    self.onMenu = onMenu
    self.selectedIndex = 1
    self.font = love.graphics.newFont("assets/fonts/font.ttf", 28)
    self.titleFont = love.graphics.newFont("assets/fonts/font.ttf", 36)
    self.confirmingQuit = false
    self.buttonHeight = BUTTON_WIDTH * buttonImageHeight / buttonImageWidth

    local buttonX = (VIRTUAL_WIDTH - BUTTON_WIDTH) / 2
    local firstButtonY = VIRTUAL_HEIGHT / 2
    local menuFirstButtonY = firstButtonY - self.buttonHeight / 4

    self.menuButtons = {
        Button({
            x = buttonX,
            y = menuFirstButtonY,
            width = BUTTON_WIDTH,
            height = self.buttonHeight,
            text = "Resume",
            font = self.font,
            image = GSprites["HUD"],
            quad = buttonQuads.default,
            pressedQuad = buttonQuads.pressed,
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
            y = menuFirstButtonY + 2 * (self.buttonHeight + BUTTON_GAP),
            width = BUTTON_WIDTH,
            height = self.buttonHeight,
            text = "Menu",
            font = self.font,
            image = GSprites["HUD"],
            quad = buttonQuads.default,
            pressedQuad = buttonQuads.pressed,
            textColor = THEME_COLORS.white,
            borderColor = THEME_COLORS.gray,
            borderWidth = 2,
            onClick = function()
                GSounds["confirm"]:play()
                self.onMenu()
            end
        }),
        Button({
            x = buttonX,
            y = menuFirstButtonY + self.buttonHeight + BUTTON_GAP,
            width = BUTTON_WIDTH,
            height = self.buttonHeight,
            text = "Quit",
            font = self.font,
            image = GSprites["HUD"],
            quad = buttonQuads.default,
            pressedQuad = buttonQuads.pressed,
            bgColor = THEME_COLORS.darkPink,
            borderColor = THEME_COLORS.gray,
            textColor = THEME_COLORS.white,
            borderWidth = 2,
            onClick = function()
                GSounds["confirm"]:play()
                self.confirmingQuit = true
                self.selectedIndex = 1
                self.buttons = self.confirmButtons
                self:resize()
                self:updateSelection()
            end
        }),
    }

    self.confirmButtons = {
        Button({
            x = buttonX,
            y = firstButtonY,
            width = BUTTON_WIDTH,
            height = self.buttonHeight,
            text = "Cancel",
            font = self.font,
            image = GSprites["HUD"],
            quad = buttonQuads.default,
            pressedQuad = buttonQuads.pressed,
            bgColor = THEME_COLORS.darkPink,
            borderColor = THEME_COLORS.gray,
            textColor = THEME_COLORS.white,
            borderWidth = 2,
            onClick = function()
                GSounds["confirm"]:play()
                self.confirmingQuit = false
                self.selectedIndex = 2
                self.buttons = self.menuButtons
                self:resize()
                self:updateSelection()
            end
        }),
        Button({
            x = buttonX,
            y = firstButtonY + self.buttonHeight + BUTTON_GAP,
            width = BUTTON_WIDTH,
            height = self.buttonHeight,
            text = "Quit",
            font = self.font,
            image = GSprites["HUD"],
            quad = buttonQuads.default,
            pressedQuad = buttonQuads.pressed,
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
    local titleHeight = self.titleFont:getHeight()

    for _, buttons in ipairs({ self.menuButtons, self.confirmButtons }) do
        local buttonsHeight = #buttons * self.buttonHeight
            + (#buttons - 1) * BUTTON_GAP
        local titleY = (VIRTUAL_HEIGHT - titleHeight - TITLE_BUTTON_GAP - buttonsHeight) / 2
        local firstButtonY = titleY + titleHeight + TITLE_BUTTON_GAP

        for index, button in ipairs(buttons) do
            button.x = buttonX
            button.y = firstButtonY + (index - 1) * (self.buttonHeight + BUTTON_GAP)
        end

        if buttons == self.buttons then
            self.titleY = titleY
        end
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
    love.graphics.printf(title, 0, self.titleY, VIRTUAL_WIDTH, "center")

    for _, button in ipairs(self.buttons) do
        button:render()
    end

    love.graphics.setColor(oldRed, oldGreen, oldBlue, oldAlpha)
    love.graphics.setFont(oldFont)
end

return PauseMenu
