-- Framework bridge (client): notifications, "is the player downed", anim dicts and the E-to-interact zones.

function Bridge.Notify(text, ntype, ms)
    ntype = ntype or 'info'
    if Bridge.Framework() == 'kv' then
        exports['kv-notify']:Notify(text, ntype, ms or 4500, 'Recycling')
    else
        local map = { info = 'primary', warning = 'primary' }
        Bridge.Core().Functions.Notify(text, map[ntype] or ntype, ms or 4500)
    end
end

function Bridge.IsDown()
    if IsPedDeadOrDying(PlayerPedId(), true) then return true end
    if Bridge.Framework() == 'kv' then
        local ok, r = pcall(function() return exports['kv-ambulance']:IsDowned() end)   -- optional: kv-ambulance death screen
        return ok and r or false
    end
    local ok, r = pcall(function()
        local pd = Bridge.Core().Functions.GetPlayerData()
        local md = pd and pd.metadata
        return md and (md.isdead or md.inlaststand) or false
    end)
    return ok and r and true or false
end

function Bridge.LoadAnimDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local t = GetGameTimer()
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() - t > 5000 then return false end
        Wait(0)
    end
    return true
end

-- ---------------------------------------------------------------------------
-- Interaction zones. Same call shape as kv-notify's AddZone:
--   Bridge.AddZone(id, { coords = vec3, radius = n, text = '...', canShow = fn, onSelect = 'event-name' })
-- 'kv-notify'  = the kv-notify "!" + E box (only on kv).
-- 'builtin'    = no dependency: a GTA help prompt "Press E <text>" while you stand in the zone (used on QBCore).
-- Config.Interact = 'auto' | 'kv-notify' | 'builtin'
-- When the zone fires, TriggerEvent(onSelect, id) runs, exactly like kv-notify does.
-- ---------------------------------------------------------------------------
local provider
local function zoneProvider()
    if provider then return provider end
    local want = Config.Interact or 'auto'
    if want == 'auto' then want = (Bridge.Framework() == 'kv') and 'kv-notify' or 'builtin' end
    provider = want
    return provider
end

local zones = {}

function Bridge.AddZone(id, def)
    if zoneProvider() == 'kv-notify' then
        return exports['kv-notify']:AddZone(id, def)
    end
    zones[id] = def
end

function Bridge.RemoveZone(id)
    if zoneProvider() == 'kv-notify' then
        return exports['kv-notify']:RemoveZone(id)
    end
    zones[id] = nil
end

-- the resource whose restart wipes the zones (nil for builtin zones, they live in this resource)
function Bridge.ZoneResource()
    return zoneProvider() == 'kv-notify' and 'kv-notify' or nil
end

-- blocks until zones can be registered
function Bridge.WaitZones()
    if zoneProvider() == 'kv-notify' then
        while GetResourceState('kv-notify') ~= 'started' do Wait(250) end
    end
end

local lastText
local function help(text)
    if text ~= lastText then
        lastText = text
        AddTextEntry('KV_RECYCLE_HELP', '~INPUT_CONTEXT~ ' .. text)
    end
    BeginTextCommandDisplayHelp('KV_RECYCLE_HELP')
    EndTextCommandDisplayHelp(0, false, true, -1)
end

CreateThread(function()
    while true do
        local wait = 500
        if provider == 'builtin' and next(zones) then
            local pos = GetEntityCoords(PlayerPedId())
            local best, bestId, bestDist
            for id, z in pairs(zones) do
                local d = #(pos - z.coords)
                if d < 25.0 then wait = math.min(wait, 150) end
                if d <= (z.radius or 2.0) and (not bestDist or d < bestDist) then
                    local ok, show = true, true
                    if z.canShow then ok, show = pcall(z.canShow) end
                    if ok and show then best, bestId, bestDist = z, id, d end
                end
            end
            if best then
                wait = 0
                help(best.text or 'Interact')
                if IsControlJustReleased(0, 38) then   -- E
                    TriggerEvent(best.onSelect, bestId)
                end
            end
        end
        Wait(wait)
    end
end)
