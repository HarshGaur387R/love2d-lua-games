require "states.BaseState"
require "classes.Button"

local LEVEL_BUTTON_WIDTH = 176
local LEVEL_BUTTON_HEIGHT = 132
local CHAPTER_FADE_DURATION = 0.4
local LEVEL_FADE_DURATION = 0.32
local SELECTOR_FRAME_PATH = "assets/images/level-selector-screen.png"
local SELECTOR_SCREEN_BOUNDS = {
    left = 78,
    top = 72,
    right = 467,
    bottom = 503
}

LevelSelectorState = BaseState:extend()

function LevelSelectorState:enter()
    self.chapterIndex = 1
    self.levelIndex = CurrentLevel or 1
    self.chapterImages = {}
    self.levelButton = nil
    self.selectorFrame = love.graphics.newImage(SELECTOR_FRAME_PATH)
    self.font = love.graphics.newFont("assets/fonts/font.ttf", 28)
    self.chapterFont = love.graphics.newFont("assets/fonts/font.ttf", 28)
    self.hintFont = love.graphics.newFont("assets/fonts/font.ttf", 13)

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
        width = leftWidth,
        height = leftHeight,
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
        width = rightWidth,
        height = rightHeight,
        image = GSprites["HUD"],
        quad = rightQuads.default,
        pressedQuad = rightQuads.pressed,
        onClick = function()
            self:moveSelection(1)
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
    local frameWidth, frameHeight = self.selectorFrame:getDimensions()
    self.frameScale = math.min(
        VIRTUAL_WIDTH / frameWidth,
        VIRTUAL_HEIGHT / frameHeight
    )
    self.frameX = (VIRTUAL_WIDTH - frameWidth * self.frameScale) / 2
    self.frameY = (VIRTUAL_HEIGHT - frameHeight * self.frameScale) / 2
    self.screenArea = {
        x = self.frameX + SELECTOR_SCREEN_BOUNDS.left * self.frameScale,
        y = self.frameY + SELECTOR_SCREEN_BOUNDS.top * self.frameScale,
        width = (SELECTOR_SCREEN_BOUNDS.right - SELECTOR_SCREEN_BOUNDS.left)
            * self.frameScale,
        height = (SELECTOR_SCREEN_BOUNDS.bottom - SELECTOR_SCREEN_BOUNDS.top)
            * self.frameScale
    }

    local centerX = self.screenArea.x
        + (self.screenArea.width - LEVEL_BUTTON_WIDTH) / 2
    local levelY = self.screenArea.y
        + (self.screenArea.height - LEVEL_BUTTON_HEIGHT) / 2

    self.levelButton.x = centerX
    self.levelButton.y = levelY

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

    love.graphics.setColor(
        THEME_COLORS.black[1],
        THEME_COLORS.black[2],
        THEME_COLORS.black[3],
        1
    )
    love.graphics.rectangle("fill", 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(
        self.selectorFrame,
        self.frameX,
        self.frameY,
        0,
        self.frameScale,
        self.frameScale
    )

    love.graphics.stencil(function()
        love.graphics.rectangle(
            "fill",
            self.screenArea.x,
            self.screenArea.y,
            self.screenArea.width,
            self.screenArea.height
        )
    end, "replace", 1)
    love.graphics.setStencilTest("equal", 1)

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
    love.graphics.setColor(0, 0, 0, 0.24)
    love.graphics.rectangle(
        "fill",
        self.screenArea.x,
        self.screenArea.y,
        self.screenArea.width,
        self.screenArea.height
    )
    love.graphics.setStencilTest()

    love.graphics.setFont(self.chapterFont)
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.printf(
        chapter.name,
        self.screenArea.x + 2,
        self.screenArea.y + 12,
        self.screenArea.width,
        "center"
    )
    love.graphics.setColor(
        THEME_COLORS.lightPink[1],
        THEME_COLORS.lightPink[2],
        THEME_COLORS.lightPink[3],
        1
    )
    love.graphics.printf(
        chapter.name,
        self.screenArea.x,
        self.screenArea.y + 10,
        self.screenArea.width,
        "center"
    )

    if self.levelTransition then
        local progress = self.levelTransition.elapsed / LEVEL_FADE_DURATION
        self:renderLevelButton(self.levelTransition.outgoing, 1 - progress)
        self:renderLevelButton(self.levelButton, progress)
    else
        self:renderLevelButton(self.levelButton)
    end
    self.leftButton:render()
    self.rightButton:render()

    love.graphics.setFont(self.hintFont)
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.printf(
        chapter.available and "Choose a level" or "Coming soon",
        self.screenArea.x + 1,
        self.screenArea.y + self.screenArea.height - 41,
        self.screenArea.width,
        "center"
    )
    love.graphics.printf(
        "Left / Right to browse   Enter to play",
        self.screenArea.x + 1,
        self.screenArea.y + self.screenArea.height - 21,
        self.screenArea.width,
        "center"
    )
    love.graphics.setColor(
        THEME_COLORS.gray[1],
        THEME_COLORS.gray[2],
        THEME_COLORS.gray[3],
        1
    )
    love.graphics.printf(
        chapter.available and "Choose a level" or "Coming soon",
        self.screenArea.x,
        self.screenArea.y + self.screenArea.height - 42,
        self.screenArea.width,
        "center"
    )
    love.graphics.printf(
        "Left / Right to browse   Enter to play",
        self.screenArea.x,
        self.screenArea.y + self.screenArea.height - 22,
        self.screenArea.width,
        "center"
    )

    love.graphics.setColor(oldRed, oldGreen, oldBlue, oldAlpha)
    love.graphics.setFont(oldFont)
end

return LevelSelectorState