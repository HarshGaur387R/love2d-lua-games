require "states.BaseState"
require "classes.Button"

local LEVEL_BUTTON_WIDTH = 176
local LEVEL_BUTTON_HEIGHT = 132
local NAV_BUTTON_SCALE = 1.5
local PLAY_BUTTON_WIDTH = 128
local PLAY_BUTTON_HEIGHT = 52
local CHAPTER_FADE_DURATION = 0.4
local LEVEL_FADE_DURATION = 0.32

LevelSelectorState = BaseState:extend()

function LevelSelectorState:enter()
    self.chapterIndex = 1
    self.levelIndex = CurrentLevel or 1
    self.chapterImages = {}
    self.levelButton = nil
    self.font = love.graphics.newFont("assets/fonts/font.ttf", 28)
    self.hintFont = love.graphics.newFont("assets/fonts/font.ttf", 15)

    for chapterIndex, chapter in ipairs(CHAPTERS) do
        if chapter == CurrentChapter then
            self.chapterIndex = chapterIndex
            break
        end
    end

    for chapterIndex, chapter in ipairs(CHAPTERS) do
        local thumbnailPath = chapter.thumbnail
        if thumbnailPath and thumbnailPath ~= "" then
            self.chapterImages[chapterIndex] = love.graphics.newImage(thumbnailPath)
        end
    end

    local leftQuads = GetHUDQuads("move-left")
    local _, _, leftWidth, leftHeight = leftQuads.default:getViewport()
    self.leftButton = Button({
        x = 0,
        y = 0,
        width = leftWidth * NAV_BUTTON_SCALE,
        height = leftHeight * NAV_BUTTON_SCALE,
        image = GSprites["HUD"],
        quad = leftQuads.default,
        pressedQuad = leftQuads.pressed,
        onClick = function()
            self:moveSelection(-1)
        end
    })

    local rightQuads = GetHUDQuads("move-right")
    local _, _, rightWidth, rightHeight = rightQuads.default:getViewport()
    self.rightButton = Button({
        x = 0,
        y = 0,
        width = rightWidth * NAV_BUTTON_SCALE,
        height = rightHeight * NAV_BUTTON_SCALE,
        image = GSprites["HUD"],
        quad = rightQuads.default,
        pressedQuad = rightQuads.pressed,
        onClick = function()
            self:moveSelection(1)
        end
    })

    self.playButton = Button({
        x = 0,
        y = 0,
        width = PLAY_BUTTON_WIDTH,
        height = PLAY_BUTTON_HEIGHT,
        text = "PLAY",
        font = love.graphics.newFont("assets/fonts/font.ttf", 20),
        textColor = THEME_COLORS.white,
        bgColor = THEME_COLORS.darkPink,
        borderColor = THEME_COLORS.white,
        borderWidth = 2,
        onClick = function()
            self:startSelectedLevel()
        end
    })

    self.levelButton = Button({
        x = 0,
        y = 0,
        width = LEVEL_BUTTON_WIDTH,
        height = LEVEL_BUTTON_HEIGHT,
        font = self.font,
        bgColor = { 0, 0, 0, 0 },
        borderWidth = 0,
        onClick = function()
            self:startSelectedLevel()
        end
    })

    self:layout()
    self:updateLevelButton()
    self:updateNavigationButtons()
end

function LevelSelectorState:layout()
    self.screenArea = {
        x = 0,
        y = 0,
        width = VIRTUAL_WIDTH,
        height = VIRTUAL_HEIGHT
    }

    local centerX = self.screenArea.x
        + (self.screenArea.width - LEVEL_BUTTON_WIDTH) / 2
    local levelY = self.screenArea.y
        + (self.screenArea.height - LEVEL_BUTTON_HEIGHT) / 2

    self.levelButton.x = centerX
    self.levelButton.y = levelY

    self.playButton.x = self.screenArea.x
        + (self.screenArea.width - PLAY_BUTTON_WIDTH) / 2
    self.playButton.y = self.screenArea.y + self.screenArea.height
        - PLAY_BUTTON_HEIGHT - 76

    self.leftButton.x = self.screenArea.x + 6
    self.rightButton.x = self.screenArea.x + self.screenArea.width
        - self.rightButton.width - 6
    self.leftButton.y = self.screenArea.y
        + (self.screenArea.height - self.leftButton.height) / 2
    self.rightButton.y = self.screenArea.y
        + (self.screenArea.height - self.rightButton.height) / 2
end

function LevelSelectorState:resize()
    self:layout()
end

function LevelSelectorState:updateLevelButton()
    local chapter = CHAPTERS[self.chapterIndex]
    local button = self.levelButton
    button.text = chapter.available and ("Level " .. self.levelIndex) or "Coming\nSoon"
    button.active = true
    button.bgColor = { 0, 0, 0, 0 }
    button.borderWidth = 0
    button.textColor = THEME_COLORS.white
end

function LevelSelectorState:renderLevelButton(button, alpha)
    local text = button.text
    local font = button.font
    alpha = alpha or 1
    local lineCount = 1
    for _ in text:gmatch("\n") do
        lineCount = lineCount + 1
    end
    local textY = button.y + (button.height - font:getHeight() * lineCount) / 2

    love.graphics.setFont(font)
    love.graphics.setColor(0, 0, 0, 0.9 * alpha)
    love.graphics.printf(text, button.x + 2, textY + 2, button.width, "center")
    love.graphics.setColor(
        THEME_COLORS.white[1],
        THEME_COLORS.white[2],
        THEME_COLORS.white[3],
        alpha
    )
    love.graphics.printf(text, button.x, textY, button.width, "center")
end

function LevelSelectorState:canMove(direction)
    if direction < 0 then
        return self.chapterIndex > 1 or self.levelIndex > 1
    end

    local chapter = CHAPTERS[self.chapterIndex]
    return self.chapterIndex < #CHAPTERS or self.levelIndex < #chapter.levels
end

function LevelSelectorState:updateNavigationButtons()
    local canNavigate = self.levelTransition == nil and self.chapterFadeElapsed == nil
    self.leftButton.enabled = canNavigate and self:canMove(-1)
    self.rightButton.enabled = canNavigate and self:canMove(1)
    self.playButton.enabled = canNavigate and CHAPTERS[self.chapterIndex].available
end

function LevelSelectorState:moveSelection(direction)
    if self.levelTransition or self.chapterFadeElapsed or not self:canMove(direction) then
        return
    end

    local previousChapterIndex = self.chapterIndex
    local chapter = CHAPTERS[self.chapterIndex]
    local nextLevel = self.levelIndex + direction

    if nextLevel > #chapter.levels then
        self.chapterIndex = self.chapterIndex + 1
        self.levelIndex = 1
    elseif nextLevel < 1 then
        self.chapterIndex = self.chapterIndex - 1
        self.levelIndex = #CHAPTERS[self.chapterIndex].levels
    else
        self.levelIndex = nextLevel
    end

    local centerX = self.screenArea.x
        + (self.screenArea.width - LEVEL_BUTTON_WIDTH) / 2
    local levelY = self.screenArea.y
        + (self.screenArea.height - LEVEL_BUTTON_HEIGHT) / 2
    local outgoingButton = Button({
        x = centerX,
        y = levelY,
        width = LEVEL_BUTTON_WIDTH,
        height = LEVEL_BUTTON_HEIGHT,
        text = self.levelButton.text,
        font = self.levelButton.font,
        textColor = self.levelButton.textColor,
        bgColor = self.levelButton.bgColor,
        borderColor = self.levelButton.borderColor,
        borderWidth = self.levelButton.borderWidth,
        enabled = false
    })

    if self.chapterIndex ~= previousChapterIndex then
        self.previousChapterIndex = previousChapterIndex
        self.previousChapterImage = self.chapterImages[previousChapterIndex]
        self.chapterFadeElapsed = 0
    end

    self:updateLevelButton()
    self.levelTransition = {
        outgoing = outgoingButton,
        elapsed = 0
    }
    self.levelButton.enabled = false
    self:layout()
    self:updateNavigationButtons()
end

function LevelSelectorState:startSelectedLevel()
    if self.levelTransition or self.chapterFadeElapsed then
        return
    end

    local chapter = CHAPTERS[self.chapterIndex]
    if not chapter.available then
        return
    end

    CurrentChapter = chapter
    CurrentLevel = self.levelIndex
    GStateMachine:change("countDown")
end

function LevelSelectorState:updateChapterFade(dt)
    if self.chapterFadeElapsed then
        self.chapterFadeElapsed = math.min(
            self.chapterFadeElapsed + dt,
            CHAPTER_FADE_DURATION
        )
        if self.chapterFadeElapsed >= CHAPTER_FADE_DURATION then
            self.chapterFadeElapsed = nil
            self.previousChapterImage = nil
            self.previousChapterIndex = nil
            self:updateNavigationButtons()
        end
    end
end

function LevelSelectorState:updateLevelTransition(dt)
    if not self.levelTransition then
        return
    end

    self.levelTransition.elapsed = math.min(
        self.levelTransition.elapsed + dt,
        LEVEL_FADE_DURATION
    )
    if self.levelTransition.elapsed >= LEVEL_FADE_DURATION then
        self.levelTransition = nil
        self.levelButton.enabled = true
    end
    self:layout()
    self:updateNavigationButtons()
end

function LevelSelectorState:update(dt)
    self:updateChapterFade(dt)
    self:updateLevelTransition(dt)

    local leftClicked = self.leftButton:update()
    local rightClicked = self.rightButton:update()

    if self.playButton:update() then
        return
    end

    if self.levelButton:update() then
        return
    end

    if leftClicked or rightClicked then
        return
    elseif love.keyboard.wasPressed("left") then
        self:moveSelection(-1)
    elseif love.keyboard.wasPressed("right") then
        self:moveSelection(1)
    elseif love.keyboard.wasPressed("return")
        or love.keyboard.wasPressed("kpenter")
        or love.keyboard.wasPressed("space") then
        if not self.levelTransition and not self.chapterFadeElapsed then
            self:startSelectedLevel()
        end
    end
end

function LevelSelectorState:render()
    local oldRed, oldGreen, oldBlue, oldAlpha = love.graphics.getColor()
    local oldFont = love.graphics.getFont()
    local chapter = CHAPTERS[self.chapterIndex]

    local function drawChapterCover(image, alpha)
        if not image then
            return
        end

        local imageWidth, imageHeight = image:getDimensions()
        local scale = math.max(
            self.screenArea.width / imageWidth,
            self.screenArea.height / imageHeight
        )
        local x = self.screenArea.x + (self.screenArea.width - imageWidth * scale) / 2
        local y = self.screenArea.y + (self.screenArea.height - imageHeight * scale) / 2

        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.draw(image, x, y, 0, scale, scale)
    end

    if self.previousChapterImage and self.chapterFadeElapsed then
        local progress = self.chapterFadeElapsed / CHAPTER_FADE_DURATION
        progress = progress * progress * (3 - 2 * progress)
        drawChapterCover(self.previousChapterImage, 1)
        drawChapterCover(self.chapterImages[self.chapterIndex], progress)
    else
        drawChapterCover(self.chapterImages[self.chapterIndex], 1)
    end

    if self.levelTransition then
        local progress = self.levelTransition.elapsed / LEVEL_FADE_DURATION
        self:renderLevelButton(self.levelTransition.outgoing, 1 - progress)
        self:renderLevelButton(self.levelButton, progress)
    else
        self:renderLevelButton(self.levelButton)
    end
    self.leftButton:render()
    self.rightButton:render()
    self.playButton:render()

    local hintPanelX = self.screenArea.x + 12
    local hintPanelY = self.screenArea.y + self.screenArea.height - 60
    local hintPanelWidth = self.screenArea.width - 24
    local hintPanelHeight = 52

    love.graphics.setFont(self.hintFont)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf(
        "Tap arrows to browse",
        hintPanelX,
        hintPanelY + 7,
        hintPanelWidth,
        "center"
    )

    love.graphics.printf(
        "PLAY / Enter to start",
        hintPanelX,
        hintPanelY + 27,
        hintPanelWidth,
        "center"
    )
    love.graphics.setColor(oldRed, oldGreen, oldBlue, oldAlpha)
    love.graphics.setFont(oldFont)
end

return LevelSelectorState
