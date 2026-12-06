local push = require("libs.push")

---@class Button:Object
Button = Object:extend()

---@param options {
---  x:number, y:number, width:number, height:number, scale?:number,
---  text?:string, font?:Font, textColor?:table, textAlign?:string,
---  textOffsetX?:number, textOffsetY?:number,
---  bgColor?:table, borderColor?:table, borderWidth?:number,
---  image?:Image, activeImage?:Image, inactiveImage?:Image,
---  quad?:Quad, activeQuad?:Quad, inactiveQuad?:Quad, pressedQuad?:Quad,
---  active?:boolean, enabled?:boolean, onClick?:function, pressed?:boolean,
---  pressedImage?:Image
---}
function Button:new(options)
    assert(type(options) == "table", "Button.new expects an options table")
    assert(type(options.x) == "number" and type(options.y) == "number",
        "Button requires numeric x and y")
    assert(type(options.width) == "number" and options.width > 0,
        "Button requires a positive width")
    assert(type(options.height) == "number" and options.height > 0,
        "Button requires a positive height")

    self.x = options.x
    self.y = options.y
    self.width = options.width
    self.height = options.height
    self.scale = options.scale or 1
    assert(type(self.scale) == "number" and self.scale > 0,
        "Button scale must be a positive number")

    self.text = options.text or ""
    self.font = options.font
    self.textColor = options.textColor or { 1, 1, 1, 1 }
    self.textAlign = options.textAlign or "center"
    self.textOffsetX = options.textOffsetX or 0
    self.textOffsetY = options.textOffsetY or 0

    self.bgColor = options.bgColor or { 0.15, 0.15, 0.15, 1 }
    self.borderColor = options.borderColor or { 1, 1, 1, 1 }
    self.borderWidth = options.borderWidth or 0

    self.image = options.image
    self.activeImage = options.activeImage
    self.inactiveImage = options.inactiveImage
    self.quad = options.quad
    self.activeQuad = options.activeQuad
    self.inactiveQuad = options.inactiveQuad
    self.active = options.active or false
    self.enabled = options.enabled ~= false
    self.pressed = options.pressed
    self.pressedImage = options.pressedImage
    self.pressedQuad = options.pressedQuad
    self.pressedTouchId = nil
    self.onClick = options.onClick
    assert(self.onClick == nil or type(self.onClick) == "function",
        "Button onClick must be a function")
end

---Handles at most one touch per update and consumes it so other controls can ignore it.
---@return boolean clicked
function Button:update()
    if not self.enabled then
        self.pressed = false
        self.pressedTouchId = nil
        return false
    end

    self.pressed = false
    if self.pressedTouchId then
        for _, touchId in ipairs(love.touch.getTouches()) do
            if touchId == self.pressedTouchId then
                local screenX, screenY = love.touch.getPosition(touchId)
                local x, y = push.toGame(screenX, screenY)
                local width = self.width * self.scale
                local height = self.height * self.scale

                self.pressed = type(x) == "number" and type(y) == "number"
                    and x >= self.x and x <= self.x + width
                    and y >= self.y and y <= self.y + height
                break
            end
        end

        if not self.pressed then
            self.pressedTouchId = nil
        end
    end

    for _, touch in ipairs(love.touch.pressedTouches) do
        if not touch.consumed
            and type(touch.x) == "number"
            and type(touch.y) == "number" then
            local x, y = push.toGame(touch.x, touch.y)
            local width = self.width * self.scale
            local height = self.height * self.scale

            if type(x) == "number" and type(y) == "number"
                and x >= self.x and x <= self.x + width
                and y >= self.y and y <= self.y + height then
                touch.consumed = true
                self.pressed = true
                self.pressedTouchId = touch.id
                self:click()
                return true
            end
        end
    end

    return false
end

function Button:click()
    if not self.enabled then
        return false
    end

    self.pressed = true
    if self.onClick then
        self.onClick(self)
    end
    return true
end

function Button:render()
    local oldRed, oldGreen, oldBlue, oldAlpha = love.graphics.getColor()
    local oldFont = love.graphics.getFont()
    local oldLineWidth = love.graphics.getLineWidth()
    local width = self.width * self.scale
    local height = self.height * self.scale

    local image
    local quad
    if self.pressed and (self.pressedQuad or self.pressedImage) then
        image = self.pressedImage or self.image
        quad = self.pressedQuad
    elseif self.active then
        image = self.activeImage or self.image
        quad = self.activeQuad or self.quad
    else
        image = self.inactiveImage or self.image
        quad = self.inactiveQuad or self.quad
    end

    if image then
        love.graphics.setColor(1, 1, 1, 1)
        if quad then
            local _, _, quadWidth, quadHeight = quad:getViewport()
            love.graphics.draw(image, quad, self.x, self.y, 0,
                width / quadWidth, height / quadHeight)
        else
            love.graphics.draw(
                image,
                self.x,
                self.y,
                0,
                width / image:getWidth(),
                height / image:getHeight()
            )
        end
    else
        love.graphics.setColor(
            self.bgColor[1],
            self.bgColor[2],
            self.bgColor[3],
            self.bgColor[4] or 1
        )
        love.graphics.rectangle("fill", self.x, self.y, width, height)
    end

    if self.borderWidth > 0 then
        love.graphics.setColor(
            self.borderColor[1],
            self.borderColor[2],
            self.borderColor[3],
            self.borderColor[4] or 1
        )
        love.graphics.setLineWidth(self.borderWidth)
        love.graphics.rectangle("line", self.x, self.y, width, height)
    end

    if self.text ~= "" then
        local font = self.font or oldFont
        love.graphics.setFont(font)
        love.graphics.setColor(
            self.textColor[1],
            self.textColor[2],
            self.textColor[3],
            self.textColor[4] or 1
        )
        love.graphics.printf(
            self.text,
            self.x + self.textOffsetX,
            self.y + (height - font:getHeight()) / 2 + self.textOffsetY,
            width,
            self.textAlign
        )
    end

    love.graphics.setColor(oldRed, oldGreen, oldBlue, oldAlpha)
    love.graphics.setFont(oldFont)
    love.graphics.setLineWidth(oldLineWidth)
end
