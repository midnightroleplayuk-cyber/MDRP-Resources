FR = {
    data = { fire = false },
    onDuty = false,
    station = nil,
    incidents = {},
    scenes = {},
    fires = {},
    attached = nil,
    ba = nil,
    baCommitted = {},
    spray = nil,
    carrying = nil,
    thermal = false,
    uniform = nil,
    ppe = false,
}

function FR.Notify(msg, kind, duration)
    lib.notify({ title = 'Fire & Rescue', description = msg, type = kind or 'inform', duration = duration })
end

function FR.Refresh()
    local data = lib.callback.await('rsvx_fire:init', false)
    FR.data = data or { fire = false }
    FR.onDuty = FR.data.fire and FR.data.onduty or false
    FR.station = FR.data.station
    TriggerEvent('rsvx_fire:client:refreshed', FR.data)
end

function FR.Can(perm)
    local req = Config.Permissions[perm]
    return FR.onDuty and req ~= nil and (FR.data.grade or -1) >= req
end

function FR.JobName()
    local pd = Framework.GetPlayerData()
    return pd and pd.job and pd.job.name
end

function FR.IsAmbulance()
    local job = FR.JobName()
    for _, j in ipairs(Config.Integrations.ambulance.jobs) do
        if j == job then return true end
    end
    return false
end

-- Progress bar that respects the server's Begin/Complete timing.
function FR.Progress(label, seconds, anim, opts)
    opts = opts or {}
    local ok = lib.progressBar({
        duration = math.floor(seconds * 1000),
        label = label,
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = anim and { dict = anim[1], clip = anim[2], flag = 49 } or nil,
        prop = opts.prop,
    })
    if not ok then TriggerServerEvent('rsvx_fire:server:cancelAction') end
    return ok
end

-- Runs a begin/complete callback pair with a progress bar in between.
-- Hand prop table for lib.progressBar, from a Config.Props key.
function FR.PropSpec(key)
    local model, p = Utils.PropModel(key), Config.Props[key]
    if not model then return nil end
    return { model = model, bone = p.bone, pos = p.pos, rot = p.rot }
end

-- Attaches a Config.Props prop to the player. Networked so other players see it.
function FR.AttachProp(key)
    local model, p = Utils.PropModel(key), Config.Props[key]
    if not model then return nil end
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then return nil end
    lib.requestModel(hash)
    local c = GetEntityCoords(cache.ped)
    local prop = CreateObject(hash, c.x, c.y, c.z, true, true, false)
    AttachEntityToEntity(prop, cache.ped, GetPedBoneIndex(cache.ped, p.bone), p.pos.x, p.pos.y, p.pos.z, p.rot.x, p.rot.y, p.rot.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(hash)
    return prop
end

function FR.DeleteProp(prop)
    if prop and DoesEntityExist(prop) then
        DetachEntity(prop, true, false)
        DeleteEntity(prop)
    end
end

-- anim may be { dict, clip } or { anim = { dict, clip }, prop = <Config.Props key> }.
function FR.Timed(beginName, doneName, label, anim, ...)
    local ok, secs, extra = lib.callback.await(beginName, false, ...)
    if not ok then
        if secs then FR.Notify(secs, 'error') end
        return false
    end
    local prop
    if anim and anim.prop then anim, prop = anim.anim, anim.prop end
    if type(extra) == 'table' then anim = extra end
    if not FR.Progress(label, secs, anim, { prop = prop and FR.PropSpec(prop) }) then return false end
    local done, msg = lib.callback.await(doneName, false, ...)
    if not done then FR.Notify(msg or 'Action failed.', 'error') return false end
    return true, msg
end

function FR.Street(c)
    local s1, s2 = GetStreetNameAtCoord(c.x, c.y, c.z)
    local a, b = GetStreetNameFromHashKey(s1), s2 ~= 0 and GetStreetNameFromHashKey(s2) or nil
    return b and b ~= '' and ('%s / %s'):format(a, b) or a
end

function FR.Nui(data)
    SendNUIMessage(data)
end

RegisterNetEvent('rsvx_fire:client:duty', function(state, info)
    FR.onDuty = state
    if state then
        FR.station = info and info.station
        if Config.Radio.enabled and Config.Radio.autoJoin and info and info.radio and GetResourceState(Config.Resources.voice) == 'started' then
            exports[Config.Resources.voice]:setRadioChannel(info.radio)
        end
    else
        FR.station = nil
        if Config.Radio.enabled and GetResourceState(Config.Resources.voice) == 'started' then
            exports[Config.Resources.voice]:setRadioChannel(0)
        end
        TriggerEvent('rsvx_fire:client:offDuty')
    end
    FR.Refresh()
end)

RegisterNetEvent('rsvx_fire:client:reset', function()
    TriggerEvent('rsvx_fire:client:offDuty')
end)

local function boot()
    FR.Refresh()
    TriggerServerEvent('rsvx_fire:server:requestState')
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', boot)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function() FR.Refresh() end)

-- Duty toggled outside our station terminals (Qbox /duty, other duty scripts).
local refreshQueued = false
local function queueRefresh()
    if refreshQueued then return end
    refreshQueued = true
    SetTimeout(500, function() refreshQueued = false FR.Refresh() end)
end
RegisterNetEvent('QBCore:Client:SetDuty', queueRefresh)
RegisterNetEvent('QBCore:Player:SetPlayerData', function(pd)
    local job = pd and pd.job
    if job and (Framework.IsFireJob(job.name) ~= (FR.data.fire == true) or (FR.data.fire and job.onduty ~= FR.onDuty)) then queueRefresh() end
end)
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    FR.data, FR.onDuty = { fire = false }, false
    TriggerEvent('rsvx_fire:client:offDuty')
end)

AddEventHandler('onClientResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    if LocalPlayer.state.isLoggedIn then boot() end
end)

-- ox_inventory item use: items.lua -> client = { export = 'rsvx_firerescue.useItem' }
exports('useItem', function(data, slot)
    local name = data.name
    if Config.Extinguishers[name] then
        FR.ToggleExtinguisher(slot.slot)
    elseif name == Config.BA.item then
        FR.ToggleBA(slot.slot)
    elseif FR.ToolItems[name] then
        FR.ToolMenu()
    elseif name == 'thermal_camera' then
        FR.ToggleThermal()
    elseif name == 'fire_evidence' then
        local m = slot.metadata or {}
        FR.Notify(('%s - %s (collected %s by %s)'):format(m.incident or '?', m.description or '?', m.collected or '?', m.by or '?'), 'inform', 10000)
    end
end)

exports('IsOnDuty', function() return FR.onDuty end)
exports('GetIncidents', function() return FR.incidents end)
