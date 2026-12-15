return function(image, alpha)
    if not image then
        return
    end

    local oldRed, oldGreen, oldBlue, oldAlpha = love.graphics.getColor()
    alpha = alpha or 1
    local imageWidth, imageHeight = image:getDimensions()
    local scale = math.max(
        VIRTUAL_WIDTH / imageWidth,
        VIRTUAL_HEIGHT / imageHeight
    )
    local x = (VIRTUAL_WIDTH - imageWidth * scale) / 2
    local y = (VIRTUAL_HEIGHT - imageHeight * scale) / 2

    love.graphics.setColor(1, 1, 1, alpha)
    love.graphics.draw(image, x, y, 0, scale, scale)
    love.graphics.setColor(oldRed, oldGreen, oldBlue, oldAlpha)
end
