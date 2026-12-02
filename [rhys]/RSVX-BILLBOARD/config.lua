Config = {}

Config.Debug = false

Config.Command = 'billboards'

Config.Admin = {
    ace = 'rsvx.billboards',
    -- Qbox permission groups that may use the editor
    groups = { 'god', 'admin' },
}

Config.Streaming = {
    -- How many billboards can show a custom design at once. Each one is a browser texture.
    maxActive = 8,
    -- Texture size of each browser slot. 1024 is sharp enough for any vanilla board.
    resolution = 1024,
    tick = 500,
    defaultDistance = 250.0,
    -- The game can swap replaced textures back when streaming; this re-applies them.
    reapplyEvery = 5000,
    -- How long the old texture stays up while a board loads into a new slot
    swapDelay = 600,
    -- Distance LOD: boards past their own view distance (or past maxActive) drop to a small,
    -- static version from a second pool. Slides, tickers and video only run on near boards.
    lod = {
        enabled = true,
        distance = 700.0,
        maxActive = 12,
        resolution = 256,
    },
}

Config.Overlay = {
    -- Pushes the drawn design off the wall so it doesn't flicker into it
    surfaceOffset = 0.03,
    -- Brightness (0-255) at night for boards that aren't marked as lit
    nightBrightness = 110,
    frameColour = { 14, 14, 16 },
    -- Light thrown by boards with glow switched on, at night, near boards only
    glow = { colour = { 235, 225, 255 }, intensity = 1.5, range = 1.2, offset = 1.5 },
}

Config.Placer = {
    maxDistance = 150.0,
    defaultWidth = 8.0,
    defaultHeight = 4.0,
    minSize = 0.25,
    maxSize = 60.0,
}

Config.Design = {
    width = 1024,
    maxLayers = 40,
    -- Slides per scrolling board
    maxSlides = 8,
    maxTextLength = 500,
    -- Leave empty to allow images from any https host
    allowedImageHosts = {},
}

Config.Fonts = {
    'Bahnschrift',
    'Anton',
    'Bebas Neue',
    'Oswald',
    'Montserrat',
    'Archivo Black',
    'Playfair Display',
    'Permanent Marker',
    'Courier Prime',
    'Impact',
    'Arial',
    'Georgia',
}
