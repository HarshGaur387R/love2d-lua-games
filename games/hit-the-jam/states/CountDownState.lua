require "states.BaseState"
require "classes.Arrow"
require "classes.MarginBox"
local DrawCoverImage = require "utilities.draw-cover-image"

CountDownState = BaseState:extend()

function CountDownState:enter()
    self.IsCounting = true
    self.countdownImage = love.graphics.newImage("assets/images/countdown-sprite.png")
    self.countdownQuads = {
        love.graphics.newQuad(46, 13, 120, 183, self.countdownImage),
        love.graphics.newQuad(367, 13, 149, 183, self.countdownImage),
        love.graphics.newQuad(703, 13, 149, 183, self.countdownImage),
        love.graphics.newQuad(988, 20, 251, 169, self.countdownImage)
    }
    self.countdownIndex = 1
    self.countdownElapsed = 0
    GSounds["Select"]:play()
    local backgroundPath = CurrentChapter["background"]
    if backgroundPath and backgroundPath ~= "" then
        self.background = love.graphics.newImage(backgroundPath)
    end

    local arrowButtonY = VIRTUAL_HEIGHT - ARROW_HEIGHT + 30

    -- Assigning Arrow Buttons
    LeftArrow = Arrow(10, arrowButtonY, GetArrowQuads("left"), false, "left",
        function() end)
    DownArrow = Arrow(90, arrowButtonY, GetArrowQuads("down"), false, "down",
        function() end)
    UpArrow = Arrow(180, arrowButtonY, GetArrowQuads("up"), false, "up",
        function() end)
    RightArrow = Arrow(270, arrowButtonY, GetArrowQuads("right"), false, "right",
        function() end)

    self.arrowButtons = { LeftArrow, DownArrow, UpArrow, RightArrow }
    ArrowsButtonBox = MarginBox("bottom-horizontal",
        { leftPad = 10, rightPad = 10, bottomPad = 0, topPad = 0 },
        20,
        self.arrowButtons
    )
end

function CountDownState:resize()
    local arrowButtonY = VIRTUAL_HEIGHT - ARROW_HEIGHT + 30
    for _, button in ipairs(self.arrowButtons) do
        button.y = arrowButtonY
    end
end

function CountDownState:update(dt)
    if self.IsCounting then
        self.countdownElapsed = self.countdownElapsed + dt

        while self.countdownElapsed >= 1 do
            self.countdownElapsed = self.countdownElapsed - 1
            self.countdownIndex = self.countdownIndex + 1

            if self.countdownIndex > #self.countdownQuads then
                self.IsCounting = false
                GStateMachine:change("play")
                return
            elseif self.countdownIndex == #self.countdownQuads then
                GSounds["Beep"]:play()
            else
                GSounds["Select"]:play()
            end
        end
    end
    -- ArrowsButtonBox:update(dt)
end

function CountDownState:render()
    DrawCoverImage(self.background)
    love.graphics.setColor(1, 1, 1, 1)
    local quad = self.countdownQuads[self.countdownIndex]
    local _, _, width, height = quad:getViewport()
    local scale = 0.8
    love.graphics.draw(
        self.countdownImage,
        quad,
        (VIRTUAL_WIDTH - width * scale) / 2,
        (VIRTUAL_HEIGHT - height * scale) / 2,
        0,
        scale,
        scale
    )
    ArrowsButtonBox:render()
end
