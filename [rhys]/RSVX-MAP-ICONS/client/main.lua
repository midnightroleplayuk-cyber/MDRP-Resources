-- Native blips, so they show on the pause menu map and the minimap like any GTA blip.
-- The custom pictures come from stream/minimap.ytd replacing each icon's sprite slot.
local blips = {}
local own = {}
local saved = {}
local hiddenSprites = {}
local hiddenBlips = {}
local nearest = {}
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

local function applyHidden()
    for blip, was in pairs(hiddenBlips) do
        -- a handle that changed sprite or became ours was reused, so its old display is not ours to restore
        if not DoesBlipExist(blip) or own[blip] or GetBlipSprite(blip) ~= was.sprite then
            hiddenBlips[blip] = nil
        elseif not hiddenSprites[was.sprite] then
            SetBlipDisplay(blip, was.display)
            hiddenBlips[blip] = nil
        end
    end
    for sprite in pairs(hiddenSprites) do
        others(sprite, function(blip)
            if not hiddenBlips[blip] then
                hiddenBlips[blip] = { sprite = sprite, display = GetBlipInfoIdDisplay(blip) }
            end
            SetBlipDisplay(blip, 0)
        end)
    end
end

local function menuData()
    local pos, rows = GetEntityCoords(PlayerPedId()), {}
    nearest = {}
    for sprite = 0, 1023 do
        if sprite ~= 7 and sprite ~= 8 then -- the north marker and the waypoint
            local count, best = 0, nil
            others(sprite, function(blip)
                count = count + 1
                local at = GetBlipInfoIdCoord(blip)
                local dist = #(pos - at)
                if not best or dist < best then best, nearest[sprite] = dist, at end
            end)
            if count > 0 or hiddenSprites[sprite] then
                local at = nearest[sprite]
                rows[#rows + 1] = {
                    sprite = sprite,
                    count = count,
                    hidden = hiddenSprites[sprite] == true,
                    distance = best and math.floor(best),
                    street = at and GetStreetNameFromHashKey((GetStreetNameAtCoord(at.x, at.y, at.z))),
                }
            end
        end
    end
    local icons = {}
    for name, style in pairs(Config.Icons) do icons[#icons + 1] = { name = name, label = style.label } end
    table.sort(icons, function(a, b) return a.label < b.label end)
    return { action = 'open', blips = rows, icons = icons, placed = saved }
end

RegisterNetEvent('rsvx_mapicons:client:sync', function(list, sprites)
    if type(list) ~= 'table' then return end
    saved = list
    build()
    hiddenSprites = {}
    for _, sprite in ipairs(sprites or {}) do hiddenSprites[sprite] = true end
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
    TriggerServerEvent('rsvx_mapicons:server:add', data.icon, data.label)
    cb({})
end)

RegisterNUICallback('remove', function(data, cb)
    TriggerServerEvent('rsvx_mapicons:server:remove', data.id)
    cb({})
end)

RegisterNUICallback('find', function(data, cb)
    local at = nearest[data.sprite]
    if at then SetNewWaypoint(at.x, at.y) end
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
