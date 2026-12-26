VIRTUAL_WIDTH = 360
VIRTUAL_HEIGHT = 640

THEME_COLORS = {
    black = { 0, 0, 0 },                              -- #000000
    lightPink = { 254 / 255, 201 / 255, 237 / 255 },  -- #fec9ed
    magenta = { 232 / 255, 21 / 255, 148 / 255 },     -- #e81594
    darkPink = { 230 / 255, 0, 122 / 255 },           -- #e6007a
    brightPink = { 253 / 255, 107 / 255, 214 / 255 }, -- #fd6bd6
    white = { 1, 1, 1 },                              -- #ffffff
    gray = { 209 / 255, 209 / 255, 209 / 255 }        -- #d1d1d1
}

ARROW_HEIGHT = 123
ARROW_WIDTH = 123

DRAG_HEIGHT = 63
DRAG_WIDTH = 65

DRAG_TAIL_HEIGHT = 5
DRAG_TAIL_WIDTH = 65

DRAG_FILLER_HEIGHT = 60 -- this helps to fill the gap between drag bar and arrow

NOTE_LANE_X_CORD = {
    left = 3,
    down = 96.8,
    up = 190.6,
    right = 284.4
}

--[[ NOTE_LANE_X_CORD = {
    left = 10,
    down = 90,
    up = 180,
    right = 270
} ]]


DIRECTIONS = {
    "left",
    "down",
    "up",
    "right",
}

ARROWS_X_COORDINATE = {
    10,
    90,
    180,
    270
}

ARROW_COLORS = {
    ["left"] = "orange",
    ["down"] = "blue",
    ["up"] = "green",
    ["right"] = "red"
}

ARROW_COLOR_VALUES = {
    ["left"] = { 239 / 255, 142 / 255, 58 / 255 },
    ["down"] = { 96 / 255, 129 / 255, 231 / 255 },
    ["up"] = { 101 / 255, 222 / 255, 39 / 255 },
    ["right"] = { 207 / 255, 66 / 255, 66 / 255 }
}

CHAPTERS = {
    {
        ["available"] = true,
        ["name"] = "Arcade City",
        ["loop_music"] = "assets/songs/chapter 1/menu-loop.wav",
        ["thumbnail"] = 'assets/images/chapter-1-cover-art.png',
        ["background"] = 'assets/images/chapter-1-playstate-bg.jpeg',
        ["levels"] = {
            {
                ["song"] = 'assets/songs/chapter 1/level 1/music.ogg',
                ["json_data"] = 'assets/songs/chapter 1/level 1/data.json',
                ["format"] = "ogg",
            },
            {
                ["song"] = 'assets/songs/chapter 1/level 2/music.ogg',
                ["json_data"] = 'assets/songs/chapter 1/level 2/data.json',
                ["format"] = "ogg"
            },
            {
                ["song"] = 'assets/songs/chapter 1/level 3/music.ogg',
                ["json_data"] = 'assets/songs/chapter 1/level 3/data.json',
                ["format"] = "ogg"
            },
        }
    },

    {
        ["available"] = false,
        ["name"] = "Savanna Jam",
        ["loop_music"] = "assets/songs/chapter 2/menu-loop.wav",
        ["thumbnail"] = 'assets/images/chapter-2-cover-art.png',
        ["background"] = 'assets/images/chapter-2-playstate-bg.png',
        ["levels"] = {
            {
                ["song"] = 'assets/songs/chapter 2/level 1/music.ogg',
                ["json_data"] = 'assets/songs/chapter 2/level 1/data.json',
                ["format"] = "ogg",
            },
            {
                ["song"] = 'assets/songs/chapter 2/level 2/music.ogg',
                ["json_data"] = 'assets/songs/chapter 2/level 2/data.json',
                ["format"] = 'ogg'
            },
            {
                ["song"] = 'assets/songs/chapter 2/level 3/music.ogg',
                ["json_data"] = 'assets/songs/chapter 2/level 3/data.json',
                ["format"] = "ogg"
            },
        }
    },

    {
        ["available"] = false,
        ["name"] = "Dessert Jam",
        ["thumbnail"] = '',
        ["background"] = '',
        ["levels"] = {
            {
                ["song"] = '',
                ["json_data"] = '',
                ["format"] = "ogg",
            },
            {
                ["song"] = '',
                ["json_data"] = '',
                ["format"] = "ogg"
            },
            {
                ["song"] = '',
                ["json_data"] = '',
                ["format"] = "ogg"
            },
        }
    },
}
