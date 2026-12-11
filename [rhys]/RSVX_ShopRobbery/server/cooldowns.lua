Cooldowns = {}

function Cooldowns.start(id, seconds)
    local rt, loc = Runtime[id], Locations[id]
    if not rt then return end
    if rt.test or loc.test then
        Robbery.resetLocation(id)
        return
    end
    rt.cooldownEnds = os.time() + seconds
    DB.setCooldown(id, rt.cooldownEnds)
    States.set(id, States.COOLDOWN, true)
end

function Cooldowns.reserve(id)
    local loc = Locations[id]
    if loc.test then return end
    DB.setCooldown(id, os.time() + loc.settings.cooldown + loc.settings.robberyDuration)
end

function Cooldowns.clear(id)
    DB.clearCooldown(id)
    local rt = Runtime[id]
    if rt then rt.cooldownEnds = 0 end
end

function Cooldowns.remaining(id)
    local rt = Runtime[id]
    if not rt or rt.state ~= States.COOLDOWN then return 0 end
    return math.max(0, rt.cooldownEnds - os.time())
end

function Cooldowns.restore(list)
    for id, endsAt in pairs(list) do
        local rt = Runtime[id]
        if rt and rt.state ~= States.DISABLED then
            rt.cooldownEnds = endsAt
            rt.state = States.COOLDOWN
            States.publish(id)
        end
    end
end

CreateThread(function()
    while true do
        Wait(5000)
        local now = os.time()
        for id, rt in pairs(Runtime) do
            if rt.state == States.COOLDOWN and rt.cooldownEnds <= now then
                DB.clearCooldown(id)
                Robbery.resetLocation(id)
            end
        end
    end
end)
