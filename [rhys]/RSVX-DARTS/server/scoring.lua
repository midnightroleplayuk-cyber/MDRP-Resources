Scoring = {}

local ORDER = { 20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5 }

local R = {
    bull = 6.35 / 170,
    outer = 15.9 / 170,
    trebleIn = 99 / 170,
    trebleOut = 107 / 170,
    doubleIn = 162 / 170,
}

local function gaussian()
    local u1 = math.max(math.random(), 1e-9)
    local u2 = math.random()
    return math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2)
end

function Scoring.Scatter(x, y, sigma)
    return x + gaussian() * sigma, y + gaussian() * sigma
end

function Scoring.At(x, y)
    local r = math.sqrt(x * x + y * y)
    if r <= R.bull then return 25, 2, 50, 'BULL' end
    if r <= R.outer then return 25, 1, 25, '25' end
    if r > 1.0 then return 0, 0, 0, 'MISS' end

    local ang = math.deg(math.atan(x, y))
    if ang < 0 then ang = ang + 360 end
    local n = ORDER[math.floor(((ang + 9) % 360) / 18) + 1]

    local mult, prefix = 1, 'S'
    if r >= R.trebleIn and r <= R.trebleOut then
        mult, prefix = 3, 'T'
    elseif r >= R.doubleIn then
        mult, prefix = 2, 'D'
    end

    return n, mult, n * mult, prefix .. n
end
