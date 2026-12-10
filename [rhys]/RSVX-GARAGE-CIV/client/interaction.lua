Interaction = { garages = {}, perms = {} }

local blips = {}
local zones = {}        -- target zones we created, so they can be removed again
local near              -- closest garage in range, refreshed by the slow loop
local drawing = false

local system = Config.Interaction.system
if system == 'ox_target' and GetResourceState('ox_target') ~= 'started' then system = 'textui' end
if system == 'qb-target' and GetResourceState('qb-target') ~= 'started' then system = 'textui' end

-- --------------------------------------------------------------------- blips

local function clearBlips()
    for i = 1, #blips do
        if DoesBlipExist(blips[i]) then RemoveBlip(blips[i]) end
    end
    blips = {}
end

local function blipStyle(g)
    local base
    if g.type == 'impound' then
        base = Config.Blips.impound
    elseif g.kind ~= 'car' then
        base = Config.Blips[g.kind]
    else
        base = Config.Blips[g.type]
    end
    base = base or Config.Blips.public
    local own = type(g.blip) == 'table' and g.blip or {}
    return own.sprite or base.sprite, own.colour or base.colour, own.scale or base.scale
end

local function buildBlips()
    clearBlips()
    if not Config.Blips.enabled then return end
    for _, g in pairs(Interaction.garages) do
        if g.blip ~= false then
            local sprite, colour, scale = blipStyle(g)
            local blip = AddBlipForCoord(g.coords.x + 0.0, g.coords.y + 0.0, g.coords.z + 0.0)
            SetBlipSprite(blip, sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, scale + 0.0)
            SetBlipColour(blip, colour)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(g.label)
            EndTextCommandSetBlipName(blip)
            blips[#blips + 1] = blip
        end
    end
end

-- ------------------------------------------------------------------- targets

local function clearZones()
    for i = 1, #zones do
        local z = zones[i]
        pcall(function()
            if z.system == 'ox_target' then
                exports.ox_target:removeZone(z.id)
            else
                exports['qb-target']:RemoveZone(z.id)
            end
        end)
    end
    zones = {}
end

local function canStoreOnFoot()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return false end
    return GarageUI.nearbyVehicle(ped) ~= 0
end

local function buildZones()
    clearZones()
    if system == 'textui' then return end

    for id, g in pairs(Interaction.garages) do
        local centre = vector3(g.coords.x + 0.0, g.coords.y + 0.0, g.coords.z + 0.0)
        local canStore = g.type ~= 'impound'

        if system == 'ox_target' then
            local options = {
                {
                    name = 'rsvx_garage_open_' .. id,
                    icon = 'fa-solid fa-warehouse',
                    label = L('target_open'),
                    distance = Config.Interaction.distance,
                    onSelect = function() GarageUI.open(g) end,
                },
            }
            if canStore then
                options[#options + 1] = {
                    name = 'rsvx_garage_store_' .. id,
                    icon = 'fa-solid fa-square-parking',
                    label = L('target_store'),
                    distance = Config.Interaction.distance,
                    canInteract = canStoreOnFoot,
                    onSelect = function() GarageUI.storeVehicle(g) end,
                }
            end
            local ok, zoneId = pcall(function()
                return exports.ox_target:addSphereZone({ coords = centre, radius = 1.2, debug = Config.Debug, options = options })
            end)
            if ok then zones[#zones + 1] = { system = system, id = zoneId } end
        else
            local name = 'rsvx_garage_' .. id
            local options = {
                { icon = 'fas fa-warehouse', label = L('target_open'), action = function() GarageUI.open(g) end },
            }
            if canStore then
                options[#options + 1] = {
                    icon = 'fas fa-parking',
                    label = L('target_store'),
                    canInteract = canStoreOnFoot,
                    action = function() GarageUI.storeVehicle(g) end,
                }
            end
            local ok = pcall(function()
                exports['qb-target']:AddCircleZone(name, centre, 1.2, {
                    name = name, debugPoly = Config.Debug, useZ = true,
                }, { options = options, distance = Config.Interaction.distance })
            end)
            if ok then zones[#zones + 1] = { system = system, id = name } end
        end
    end
end

-- ----------------------------------------------------------------- proximity

local function nearest(coords)
    local best, bestDist
    for _, g in pairs(Interaction.garages) do
        local d = #(coords - g.vec)
        if d <= g.reach and (not best or d < bestDist) then
            best, bestDist = g, d
        end
    end
    return best, bestDist
end

local function drawText3D(x, y, z, text)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    SetTextScale(0.34, 0.34)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 235)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(sx, sy)
end

local function helpText(text)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, false, -1)
end

--- Runs only while a garage is in range, and stops by itself when it is not.
local function drawLoop()
    if drawing then return end
    drawing = true
    CreateThread(function()
        local openKey = Config.Interaction.keybinds.open or 'E'
        local storeKey = Config.Interaction.keybinds.store or 'E'
        local marker = Config.Markers

        while near and not GarageUI.isOpen do
            local g = near
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local dist = #(coords - g.vec)
            local vehicle = GetVehiclePedIsIn(ped, false)
            local idle = true

            if vehicle ~= 0 then
                if g.type ~= 'impound' and dist <= g.radius and GetPedInVehicleSeat(vehicle, -1) == ped then
                    helpText(('~b~[%s]~s~ %s'):format(storeKey, L('prompt_store')))
                    idle = false
                end
            elseif system == 'textui' then
                if marker.enabled and dist <= Config.Interaction.drawDistance then
                    DrawMarker(marker.type, g.vec.x, g.vec.y, g.vec.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        marker.scale.x, marker.scale.y, marker.scale.z,
                        marker.colour.r, marker.colour.g, marker.colour.b, marker.colour.a,
                        marker.bob, false, 2, marker.rotate, nil, nil, false)
                    idle = false
                end
                if Config.Interaction.text3d and dist <= 8.0 then
                    local label = dist <= Config.Interaction.distance
                        and ('[%s] %s'):format(openKey, L('prompt_open', g.label))
                        or g.label
                    drawText3D(g.vec.x, g.vec.y, g.vec.z + 0.9, label)
                    idle = false
                end
            end

            Wait(idle and 300 or 0)
        end
        drawing = false
    end)
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        Veh.tick(ped, coords)

        near = nearest(coords)
        if near and not GarageUI.isOpen then drawLoop() end

        Wait(near and 500 or 1000)
    end
end)

-- ------------------------------------------------------------------- actions

local function tryOpen(feedback)
    if GarageUI.isOpen then return end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return end
    local g, dist = nearest(GetEntityCoords(ped))
    if not g or dist > Config.Interaction.distance + 0.5 then
        if feedback then Framework.notify(L('no_garage_near'), 'error') end
        return
    end
    GarageUI.open(g)
end

local function tryStore(feedback)
    if GarageUI.isOpen then return end
    local ped = PlayerPedId()
    local g, dist = nearest(GetEntityCoords(ped))
    if not g or dist > g.radius or g.type == 'impound' then
        if feedback then Framework.notify(L('no_garage_near'), 'error') end
        return
    end
    -- The key only stores from the driver's seat; the command and target also work on foot.
    if not feedback and GetPedInVehicleSeat(GetVehiclePedIsIn(ped, false), -1) ~= ped then return end
    GarageUI.storeVehicle(g)
end

RegisterCommand('rsvx_garage_open', function() tryOpen(false) end, false)
RegisterCommand('rsvx_garage_store', function() tryStore(false) end, false)
RegisterKeyMapping('rsvx_garage_open', L('key_open'), 'keyboard', Config.Interaction.keybinds.open or 'E')
RegisterKeyMapping('rsvx_garage_store', L('key_store'), 'keyboard', Config.Interaction.keybinds.store or 'E')

if Config.Interaction.commands.open then
    RegisterCommand(Config.Interaction.commands.open, function() tryOpen(true) end, false)
end
if Config.Interaction.commands.store then
    RegisterCommand(Config.Interaction.commands.store, function() tryStore(true) end, false)
end

-- ---------------------------------------------------------------------- sync

RegisterNetEvent(EVT .. ':garages', function(list, perms)
    local garages = {}
    for i = 1, #(list or {}) do
        local g = list[i]
        g.vec = vector3(g.coords.x + 0.0, g.coords.y + 0.0, g.coords.z + 0.0)
        g.reach = math.max(g.radius or 0.0, Config.Interaction.drawDistance)
        garages[g.id] = g
    end
    Interaction.garages = garages
    Interaction.perms = perms or {}
    near = nil
    buildBlips()
    buildZones()
    Utils.debug('received', #(list or {}), 'garages')
end)

function Interaction.cleanup()
    clearBlips()
    clearZones()
    near = nil
end
