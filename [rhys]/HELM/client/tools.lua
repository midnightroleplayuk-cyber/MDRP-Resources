local function notice(title, message) TriggerEvent('helm:client:staffNotice', title, message) end

local esp = false

local function text3d(c, text)
    SetDrawOrigin(c.x, c.y, c.z, 0)
    SetTextFont(4)
    SetTextScale(0.0, 0.32)
    SetTextColour(255, 255, 255, 235)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

function HelmEspOn() return esp end

function HelmToggleEsp()
    esp = not esp
    notice('Player ESP', esp and 'ESP on: names, IDs, health and distance for players near you.' or 'ESP off.')
    if not esp then return end
    CreateThread(function()
        while esp do
            local me = PlayerId()
            local mine = GetEntityCoords(PlayerPedId())
            for _, p in ipairs(GetActivePlayers()) do
                if p ~= me then
                    local ped = GetPlayerPed(p)
                    local c = GetEntityCoords(ped)
                    local dist = #(c - mine)
                    if ped ~= 0 and dist < 450.0 then
                        local hp = math.max(0, GetEntityHealth(ped) - 100)
                        text3d(vector3(c.x, c.y, c.z + 1.15), ('[%d] %s~n~%d hp  %d m'):format(GetPlayerServerId(p), GetPlayerName(p) or '?', hp, math.floor(dist)))
                        DrawLine(mine.x, mine.y, mine.z, c.x, c.y, c.z, 125, 0, 253, 140)
                    end
                end
            end
            Wait(0)
        end
    end)
end

local caps, capsAt, asked = nil, 0, 0
local holding = false
local selected = nil

RegisterNetEvent('helm:client:entityCaps', function(c)
    caps = type(c) == 'table' and c or { use = false }
    capsAt = GetGameTimer()
end)

local function aimedEntity()
    local cam = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(rz) * math.cos(rx), math.cos(rz) * math.cos(rx), math.sin(rx))
    local to = cam + dir * 250.0
    local probe = StartExpensiveSynchronousShapeTestLosProbe(cam.x, cam.y, cam.z, to.x, to.y, to.z, 31, PlayerPedId(), 4)
    local _, hit, _, _, entity = GetShapeTestResult(probe)
    if not hit or hit == 0 or not entity or entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) == 0 then return nil end
    return entity
end

local KIND = { [1] = 'Ped', [2] = 'Vehicle', [3] = 'Prop' }

local function describe(entity)
    local c = GetEntityCoords(entity)
    local model = GetEntityModel(entity)
    local etype = GetEntityType(entity)
    local networked = NetworkGetEntityIsNetworked(entity)
    local info = {
        kind = KIND[etype] or 'Entity',
        entityType = etype,
        model = model,
        unsigned = model % 4294967296,
        hex = ('0x%08X'):format(model % 4294967296),
        name = GetEntityArchetypeName(entity),
        coords = ('vector4(%.2f, %.2f, %.2f, %.2f)'):format(c.x, c.y, c.z, GetEntityHeading(entity)),
        health = GetEntityHealth(entity),
        netId = networked and NetworkGetNetworkIdFromEntity(entity) or nil,
        distance = math.floor(#(c - GetEntityCoords(PlayerPedId())) * 10) / 10,
        player = etype == 1 and IsPedAPlayer(entity) or nil,
    }
    if etype == 2 then
        info.plate = (GetVehicleNumberPlateText(entity) or ''):gsub('^%s+', ''):gsub('%s+$', '')
        info.label = GetDisplayNameFromVehicleModel(model)
    end
    return info
end

local function open(entity)
    local info = describe(entity)
    selected = { entity = entity, netId = info.netId, model = info.model, entityType = info.entityType, name = info.name }
    info.canDelete = caps and caps.delete == true and not info.player
    info.canBlock = caps and caps.block == true and not info.player
    SendNUIMessage({ type = 'entity', info = info })
    HelmSetExtraFocus(true)
    if info.netId then TriggerServerEvent('helm:server:entityInfo', info.netId) end
end

RegisterNetEvent('helm:client:entityInfo', function(netId, extra)
    if selected and selected.netId == netId and type(extra) == 'table' then SendNUIMessage({ type = 'entityExtra', extra = extra }) end
end)

local function close()
    selected = nil
    SendNUIMessage({ type = 'entityClose' })
    HelmSetExtraFocus(false)
end

RegisterCommand('+helmentity', function()
    local now = GetGameTimer()
    if not caps or now - capsAt > 300000 then
        if now - asked > 10000 or asked == 0 then
            asked = now
            TriggerServerEvent('helm:server:entityCaps')
        end
        if not caps then return end
    end
    if not caps.use or holding then return end
    holding = true
    CreateThread(function()
        while holding do
            local entity = aimedEntity()
            if entity then
                local c = GetEntityCoords(entity)
                local min, max = GetModelDimensions(GetEntityModel(entity))
                DrawMarker(2, c.x, c.y, c.z + (max.z - min.z) * 0.5 + 0.4, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.25, 0.25, 0.25, 125, 0, 253, 220, true, true, 2, false, nil, nil, false)
            end
            DrawRect(0.5, 0.5, 0.003, 0.005, 125, 0, 253, 255)
            Wait(0)
        end
    end)
end, false)

RegisterCommand('-helmentity', function()
    if not holding then return end
    holding = false
    local entity = aimedEntity()
    if entity then open(entity) else notice('Entity selector', 'Nothing there. Aim at a vehicle, ped or prop, then let go.') end
end, false)

RegisterKeyMapping('+helmentity', 'Helm entity selector (hold, aim, release)', 'MOUSE_BUTTON', 'MOUSE_MIDDLE')

RegisterNUICallback('entityClose', function(_, cb)
    cb({})
    close()
end)

RegisterNUICallback('entityDelete', function(_, cb)
    cb({})
    local s = selected
    close()
    if not s then return end
    if s.netId then
        TriggerServerEvent('helm:server:entityDelete', s.netId)
    elseif DoesEntityExist(s.entity) then
        SetEntityAsMissionEntity(s.entity, true, true)
        DeleteEntity(s.entity)
        notice('Entity selector', DoesEntityExist(s.entity) and 'That entity belongs to the map and can\'t be deleted.' or 'Deleted (it only existed in your game).')
    end
end)

RegisterNUICallback('entityBlock', function(_, cb)
    cb({})
    local s = selected
    close()
    if s then TriggerServerEvent('helm:server:entityBlock', s.model, s.entityType, s.name) end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then esp, holding = false, false end
end)

local uploads = {}
local nextUpload = 0

local function media(kind, cb, url, field, duration)
    if type(url) ~= 'string' or not url:match('^https://') then
        print('[helm] media export: the upload URL must start with https://')
        return false
    end
    nextUpload = nextUpload + 1
    uploads[nextUpload] = cb
    SendNUIMessage({
        type = 'upload', kind = kind, id = nextUpload, url = url,
        field = type(field) == 'string' and field or 'files[]',
        duration = math.max(1000, math.min(tonumber(duration) or 5000, 60000)),
    })
    return true
end

exports('screenshotPlayer', function(cb, url, field) return media('screenshot', cb, url, field) end)
exports('recordPlayer', function(cb, url, field, duration) return media('record', cb, url, field, duration) end)
exports('recordPlayerPast', function(cb, url, field, duration) return media('past', cb, url, field, duration) end)

RegisterNUICallback('uploaded', function(data, cb)
    cb({})
    if type(data) ~= 'table' then return end
    local fn = uploads[data.id]
    uploads[data.id] = nil
    if not data.ok then
        print(('[helm] media export failed: %s'):format(tostring(data.error or 'upload refused')))
        return
    end
    if fn then fn(type(data.response) == 'table' and data.response or {}) end
end)
