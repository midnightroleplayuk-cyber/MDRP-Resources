-- Native blips, so they show on the pause menu map and the minimap like any GTA blip.
-- The custom pictures come from stream/minimap.ytd replacing each icon's sprite slot.
local blips = {}
local own = {}
local saved = {}
local hiddenSprites = {}
local hiddenSpots = {}
local hiddenBlips = {}
local menuOpen = false

local function clear()
    for i = 1, #blips do
        if DoesBlipExist(blips[i]) then RemoveBlip(blips[i]) end
    end
    blips = {}
    own = {}
end

local function add(icon, label, x, y, z, colour)
    -- a saved icon is either a Config.Icons name or a plain sprite number
    local style = Config.Icons[icon] or (tonumber(icon) and { sprite = tonumber(icon), colour = colour or 0, scale = 0.85 })
    if not style then return end
    local blip = AddBlipForCoord(x + 0.0, y + 0.0, z + 0.0)
    SetBlipSprite(blip, style.sprite)
    SetBlipColour(blip, style.colour)
    SetBlipScale(blip, style.scale + 0.0)
    SetBlipAsShortRange(blip, style.shortRange ~= false)
    SetBlipDisplay(blip, 4)
    -- same-name blips group into one legend entry on the pause map
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label or style.label)
    EndTextCommandSetBlipName(blip)
    blips[#blips + 1] = blip
    own[blip] = true
end

local function build()
    clear()
    for i = 1, #Config.Locations do
        local l = Config.Locations[i]
        add(l.icon, l.label, l.coords.x, l.coords.y, l.coords.z)
    end
    for i = 1, #saved do
        local l = saved[i]
        add(l.icon, l.label, l.x, l.y, l.z, l.colour)
    end
end

-- Every blip of a sprite that other scripts placed, never ours or the player's own arrow.
local function others(sprite, fn)
    local me = GetMainPlayerBlipId()
    local blip = GetFirstBlipInfoId(sprite)
    while DoesBlipExist(blip) do
        if not own[blip] and blip ~= me then fn(blip) end
        blip = GetNextBlipInfoId(sprite)
    end
end

-- A single hidden blip is remembered by sprite and position, the only thing every client agrees on.
local function spotAt(sprite, at)
    for _, spot in ipairs(hiddenSpots[sprite] or {}) do
        if (at.x - spot.x) ^ 2 + (at.y - spot.y) ^ 2 < 9.0 then return spot end
    end
end

local function applyHidden()
    local want = {}
    for sprite in pairs(hiddenSprites) do
        others(sprite, function(blip) want[blip] = sprite end)
    end
    for sprite in pairs(hiddenSpots) do
        if not hiddenSprites[sprite] then
            others(sprite, function(blip)
                if spotAt(sprite, GetBlipInfoIdCoord(blip)) then want[blip] = sprite end
            end)
        end
    end
    for blip, was in pairs(hiddenBlips) do
        -- a handle that changed sprite or became ours was reused, so its old display is not ours to restore
        if not DoesBlipExist(blip) or own[blip] or GetBlipSprite(blip) ~= was.sprite then
            hiddenBlips[blip] = nil
        elseif not want[blip] then
            SetBlipDisplay(blip, was.display)
            hiddenBlips[blip] = nil
        end
    end
    for blip, sprite in pairs(want) do
        if not hiddenBlips[blip] then
            hiddenBlips[blip] = { sprite = sprite, display = GetBlipInfoIdDisplay(blip) }
        end
        SetBlipDisplay(blip, 0)
    end
end

local function menuData()
    local pos, groups, bySprite, seen = GetEntityCoords(PlayerPedId()), {}, {}, {}
    local function group(sprite)
        if not bySprite[sprite] then
            bySprite[sprite] = { sprite = sprite, hidden = hiddenSprites[sprite] == true, blips = {} }
            groups[#groups + 1] = bySprite[sprite]
        end
        return bySprite[sprite].blips
    end
    for sprite = 0, 1023 do
        if sprite ~= 7 and sprite ~= 8 then -- the north marker and the waypoint
            if hiddenSprites[sprite] then group(sprite) end
            others(sprite, function(blip)
                local at, list = GetBlipInfoIdCoord(blip), group(sprite)
                local spot = spotAt(sprite, at)
                if spot then seen[spot.id] = true end
                list[#list + 1] = {
                    x = at.x, y = at.y,
                    spot = spot and spot.id,
                    distance = math.floor(#(pos - at)),
                    street = GetStreetNameFromHashKey((GetStreetNameAtCoord(at.x, at.y, at.z))),
                }
            end)
        end
    end
    -- hidden blips this client can't see right now (another job's, say) still need a way back
    for sprite, spots in pairs(hiddenSpots) do
        for _, spot in ipairs(spots) do
            if not seen[spot.id] then
                local list = group(sprite)
                list[#list + 1] = { x = spot.x, y = spot.y, spot = spot.id }
            end
        end
    end
    table.sort(groups, function(a, b) return a.sprite < b.sprite end)
    for _, g in ipairs(groups) do
        table.sort(g.blips, function(a, b) return (a.distance or math.huge) < (b.distance or math.huge) end)
    end
    local icons = {}
    for name, style in pairs(Config.Icons) do icons[#icons + 1] = { name = name, label = style.label } end
    table.sort(icons, function(a, b) return a.label < b.label end)
    return { action = 'open', groups = groups, icons = icons, placed = saved }
end

RegisterNetEvent('rsvx_mapicons:client:sync', function(list, sprites, spots)
    if type(list) ~= 'table' then return end
    saved = list
    build()
    hiddenSprites, hiddenSpots = {}, {}
    for _, sprite in ipairs(sprites or {}) do hiddenSprites[sprite] = true end
    for _, spot in ipairs(spots or {}) do
        hiddenSpots[spot.sprite] = hiddenSpots[spot.sprite] or {}
        table.insert(hiddenSpots[spot.sprite], spot)
    end
    applyHidden()
    if menuOpen then SendNUIMessage(menuData()) end
end)

RegisterNetEvent('rsvx_mapicons:client:open', function()
    menuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage(menuData())
end)

RegisterNUICallback('close', function(_, cb)
    menuOpen = false
    SetNuiFocus(false, false)
    cb({})
end)

RegisterNUICallback('setHidden', function(data, cb)
    TriggerServerEvent('rsvx_mapicons:server:setHidden', data.sprite, data.hidden)
    cb({})
end)

RegisterNUICallback('add', function(data, cb)
    TriggerServerEvent('rsvx_mapicons:server:add', data.icon, data.label, data.colour)
    cb({})
end)

RegisterNUICallback('edit', function(data, cb)
    TriggerServerEvent('rsvx_mapicons:server:edit', data.id, data.icon, data.label, data.colour, data.move)
    cb({})
end)

RegisterNUICallback('remove', function(data, cb)
    TriggerServerEvent('rsvx_mapicons:server:remove', data.id)
    cb({})
end)

RegisterNUICallback('hideBlip', function(data, cb)
    TriggerServerEvent('rsvx_mapicons:server:hideBlip', data.sprite, data.x, data.y)
    cb({})
end)

RegisterNUICallback('showBlip', function(data, cb)
    TriggerServerEvent('rsvx_mapicons:server:showBlip', data.spot)
    cb({})
end)

RegisterNUICallback('find', function(data, cb)
    if type(data.x) == 'number' and type(data.y) == 'number' then SetNewWaypoint(data.x + 0.0, data.y + 0.0) end
    cb({})
end)

CreateThread(function()
    build()
    TriggerServerEvent('rsvx_mapicons:server:request')
    -- other scripts keep adding blips, so hidden sprites are swept again every couple of seconds
    while true do
        applyHidden()
        Wait(2000)
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    clear()
    for blip, was in pairs(hiddenBlips) do
        if DoesBlipExist(blip) then SetBlipDisplay(blip, was.display) end
    end
    if menuOpen then SetNuiFocus(false, false) end
end)
