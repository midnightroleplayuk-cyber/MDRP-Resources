lib.locale()

Client = {
    locations = {},
    zones = {},
    blips = {},
    current = nil,
    combos = {},
}

local enterHandlers, exitHandlers = {}, {}

function Client.onEnter(fn) enterHandlers[#enterHandlers + 1] = fn end
function Client.onExit(fn) exitHandlers[#exitHandlers + 1] = fn end

function Client.state(id)
    return GlobalState['rsvx_sr:' .. id] or {}
end

function Client.model(m)
    if not m then return nil end
    if type(m) == 'number' then return m end
    return tonumber(m) or joaat(m)
end

function Client.ped(id)
    local net = Client.state(id).pedNet
    if net and NetworkDoesNetworkIdExist(net) then
        local ped = NetToPed(net)
        if ped ~= 0 and DoesEntityExist(ped) then return ped end
    end
    return nil
end

function Client.blockedJob()
    local job = Bridge.job()
    return job and lib.table.contains(Config.Participants.allowedJobsBlocked, job.name)
end

function Client.weaponAllowed(hash, loc)
    if hash == `WEAPON_UNARMED` then return false end
    for _, name in ipairs(Config.Weapons.blacklist) do if joaat(name) == hash then return false end end
    for _, name in ipairs(Config.Weapons.whitelist) do if joaat(name) == hash then return true end end
    local group = WeaponHashGroups[hash]
    if not group then
        for name, g in pairs(Config.Weapons.addonGroups) do if joaat(name) == hash then group = g break end end
    end
    if not group then return false end
    if loc.weaponGroups and #loc.weaponGroups > 0 then return lib.table.contains(loc.weaponGroups, group) end
    return Config.Weapons.groups[group] == true
end

function Client.subtitle(text, ms)
    BeginTextCommandPrint('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandPrint(ms or 5000, true)
end

local function enter(id)
    if Client.current == id then return end
    Client.current = id
    for _, fn in ipairs(enterHandlers) do fn(id, Client.locations[id]) end
end

local function exit(id)
    if Client.current ~= id then return end
    for _, fn in ipairs(exitHandlers) do fn(id, Client.locations[id]) end
    Client.current = nil
end

local function clear()
    if Client.current then exit(Client.current) end
    for _, z in pairs(Client.zones) do z:remove() end
    for _, b in pairs(Client.blips) do RemoveBlip(b) end
    Client.zones, Client.blips = {}, {}
end

local function buildZone(loc)
    local z = loc.zone
    local opts = {
        debug = Config.Debug,
        onEnter = function() enter(loc.id) end,
        onExit = function() exit(loc.id) end,
    }
    if z.type == 'sphere' then
        opts.coords, opts.radius = Utils.vec3(z.coords), z.radius
        return lib.zones.sphere(opts)
    elseif z.type == 'poly' then
        local pts = {}
        for i, p in ipairs(z.points) do pts[i] = Utils.vec3(p) end
        opts.points, opts.thickness = pts, z.thickness
        return lib.zones.poly(opts)
    end
    opts.coords = Utils.vec3(z.coords)
    opts.size = vec3(z.size.x, z.size.y, z.size.z)
    opts.rotation = z.rotation
    return lib.zones.box(opts)
end

function Client.build(list)
    clear()
    local me = GetPlayerServerId(PlayerId())
    Client.locations = {}
    for id, loc in pairs(list or {}) do
        if not loc.test or loc.testAdmin == me then
            Client.locations[id] = loc
            Client.zones[id] = buildZone(loc)
            if loc.blip and loc.blip.enabled then
                local c = loc.ped.coords
                local blip = AddBlipForCoord(c.x, c.y, c.z)
                SetBlipSprite(blip, loc.blip.sprite)
                SetBlipColour(blip, loc.blip.colour)
                SetBlipScale(blip, loc.blip.scale)
                SetBlipAsShortRange(blip, true)
                BeginTextCommandSetBlipName('STRING')
                AddTextComponentSubstringPlayerName(loc.label)
                EndTextCommandSetBlipName(blip)
                Client.blips[id] = blip
            end
        end
    end
    local pos = GetEntityCoords(cache.ped)
    for id, loc in pairs(Client.locations) do
        if Utils.inZone(loc.zone, pos) then enter(id) break end
    end
end

RegisterNetEvent('rsvx_sr:syncLocations', function(list)
    Client.build(list)
end)

CreateThread(function()
    while not LocalPlayer.state.isLoggedIn and not NetworkIsPlayerActive(PlayerId()) do Wait(500) end
    Client.build(lib.callback.await('rsvx_sr:getLocations', false))
    SendNUIMessage({ action = 'branding', data = Config.Branding })
end)

RegisterNetEvent('rsvx_sr:subtitle', function(_, text)
    Client.subtitle(text, 4000)
end)

RegisterNetEvent('rsvx_sr:combination', function(id, list)
    Client.combos[id] = list
    local parts = {}
    for _, c in ipairs(list) do
        parts[#parts + 1] = #list > 1 and ('%s #%d: %s'):format(locale('safe'), c.index, c.code) or c.code
    end
    local text = locale('combo_reveal', table.concat(parts, '  |  '))
    local method = Config.Shopkeeper.revealMethod
    if method == 'subtitle' or method == 'both' then Client.subtitle(text, 10000) end
    if method == 'notify' or method == 'both' then Bridge.notify(text, 'success', 20000) end
    SendNUIMessage({ action = 'combo', codes = list })
end)

RegisterNetEvent('rsvx_sr:robberyEnded', function(id, outcome)
    Client.combos[id] = nil
    SendNUIMessage({ action = 'meter', show = false })
end)

local alertBlips = {}
RegisterNetEvent('rsvx_sr:policeAlert', function(data)
    local c = data.coords
    Bridge.notify(('%s %s\n%s'):format(data.code, data.title, data.message), data.type == 'update' and 'inform' or 'warning', 12000)
    if data.type == 'update' then return end
    PlaySoundFrontend(-1, 'Lose_1st', 'GTAO_FM_Events_Soundset', false)
    if alertBlips[data.id] then RemoveBlip(alertBlips[data.id]) end
    local blip = AddBlipForCoord(c.x, c.y, c.z)
    local cfg = Config.Dispatch.blip
    SetBlipSprite(blip, cfg.sprite)
    SetBlipColour(blip, cfg.colour)
    SetBlipScale(blip, cfg.scale)
    SetBlipFlashes(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(('%s %s'):format(data.code, data.title))
    EndTextCommandSetBlipName(blip)
    alertBlips[data.id] = blip
    SetTimeout(cfg.time * 1000, function()
        if alertBlips[data.id] == blip then
            RemoveBlip(blip)
            alertBlips[data.id] = nil
        end
    end)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= RESOURCE then return end
    clear()
    for _, b in pairs(alertBlips) do RemoveBlip(b) end
end)
