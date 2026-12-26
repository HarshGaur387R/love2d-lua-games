local HUD_QUAD_DEFINITIONS = {
    pause = {
        default = { 2, 2, 58, 54 },
        pressed = { 62, 2, 58, 54 }
    },
    ["move-left"] = {
        default = { 123, 2, 32, 58 },
        pressed = { 157, 2, 32, 58 }
    },
    ["move-right"] = {
        default = { 293, 2, 32, 58 },
        pressed = { 327, 2, 32, 58 }
    },
    ["back-button"] = {
        default = { 192, 2, 48, 50 },
        pressed = { 242, 2, 48, 50 }
    },
    settings = {
        default = { 362, 2, 51, 51 },
        pressed = { 412, 2, 55, 51 }
    },
    star = {
        default = { 2, 66, 52, 48 },
        pressed = { 56, 66, 52, 48 }
    },
    ["text-button"] = {
        default = { 193, 66, 80, 38 },
        pressed = { 275, 66, 80, 38 }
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
