require "states.BaseState"
require "classes.Arrow"
require "classes.MarginBox"
local DrawCoverImage = require "utilities.draw-cover-image"

CountDownState = BaseState:extend()

function CountDownState:enter()
    self.IsCounting = true
    self.counts = 3
    self.countdownElapsed = 0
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
            self.counts = self.counts - 1

            if self.counts == 0 then
                self.IsCounting = false
                GStateMachine:change('play')
                return
            end
        end
    end
    -- ArrowsButtonBox:update(dt)
end

function CountDownState:render()
    DrawCoverImage(self.background)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf(tostring(self.counts), 0, VIRTUAL_HEIGHT / 2 - 16, VIRTUAL_WIDTH, "center")
    ArrowsButtonBox:render()
end
