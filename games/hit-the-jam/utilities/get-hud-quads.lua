local HUD_QUAD_DEFINITIONS = {
    pause = {
        default = { 2, 2, 58, 54 },
        pressed = { 62, 2, 58, 54 }
    }
}

---Returns the atlas quads for a HUD button.
---@param buttonName string
---@return {default:Quad, pressed:Quad}
function GetHUDQuads(buttonName)
    local definition = HUD_QUAD_DEFINITIONS[buttonName]
    assert(definition, string.format("Unknown HUD button '%s'", tostring(buttonName)))

    local atlas = GSprites["HUD"]
    assert(atlas, "HUD sprite atlas is not loaded")

    return {
        default = love.graphics.newQuad(
            definition.default[1],
            definition.default[2],
            definition.default[3],
            definition.default[4],
            atlas
        ),
        pressed = love.graphics.newQuad(
            definition.pressed[1],
            definition.pressed[2],
            definition.pressed[3],
            definition.pressed[4],
            atlas
        )
    }
end
