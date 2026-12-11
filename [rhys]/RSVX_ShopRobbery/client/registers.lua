Props = {}

function Props.spawn(model, coords)
    local hash = Client.model(model)
    if not hash or not IsModelValid(hash) then return nil end
    lib.requestModel(hash, 5000)
    local obj = CreateObjectNoOffset(hash, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(obj, coords.w or 0.0)
    FreezeEntityPosition(obj, true)
    SetModelAsNoLongerNeeded(hash)
    return obj
end

function Props.attach(entry, spawned, option)
    local ent = spawned
    if not ent and entry.model then
        local hash = Client.model(entry.model)
        local c = entry.coords
        local found = GetClosestObjectOfType(c.x, c.y, c.z, 1.5, hash, false, false, false)
        if found ~= 0 then ent = found end
    end
    if ent and DoesEntityExist(ent) then
        exports.ox_target:addLocalEntity(ent, { option })
        return { entity = ent, name = option.name }
    end
    local c = entry.coords
    return { zone = exports.ox_target:addSphereZone({
        coords = vec3(c.x, c.y, c.z + 0.5), radius = 1.0, debug = Config.Debug, options = { option },
    }) }
end

function Props.detach(t)
    if t.zone then
        exports.ox_target:removeZone(t.zone)
    elseif DoesEntityExist(t.entity) then
        exports.ox_target:removeLocalEntity(t.entity, t.name)
    end
end

local targets, props = {}, {}
local busy = false

local function rob(id, index, reg)
    if busy then return end
    busy = true
    local token, duration = lib.callback.await('rsvx_sr:registerStart', false, id, index)
    if not token then
        if duration then Bridge.notify(duration, 'error') end
        busy = false
        return
    end
    local c = reg.coords
    TaskTurnPedToFaceCoord(cache.ped, c.x, c.y, c.z, 600)
    Wait(600)
    local open = Config.Register.openAnim
    if open then
        lib.requestAnimDict(open.dict)
        TaskPlayAnim(cache.ped, open.dict, open.clip, 4.0, -4.0, open.duration, 0, 0, false, false, false)
        Wait(open.duration)
    end
    local a = Config.Register.anim
    local done = lib.progressBar({
        duration = duration,
        label = locale('robbing_register'),
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = a.dict, clip = a.clip, flag = a.flag },
    })
    if done then
        if lib.callback.await('rsvx_sr:registerFinish', false, token) then
            PlaySoundFrontend(-1, 'ROBBERY_MONEY_TOTAL', 'HUD_FRONTEND_CUSTOM_SOUNDSET', false)
        else
            Bridge.notify(locale('not_available'), 'error')
        end
    else
        TriggerServerEvent('rsvx_sr:registerCancel', id, index)
    end
    ClearPedTasks(cache.ped)
    busy = false
end

Client.onEnter(function(id, loc)
    targets[id], props[id] = {}, {}
    for i, reg in ipairs(loc.registers) do
        local obj = reg.spawn and reg.model and Props.spawn(reg.model, reg.coords) or nil
        if obj then props[id][#props[id] + 1] = obj end
        targets[id][#targets[id] + 1] = Props.attach(reg, obj, {
                    name = ('rsvx_sr_reg_%s_%d'):format(id, i),
                    icon = 'fas fa-cash-register',
                    label = locale('target_register'),
                    distance = Config.Security.interactDistance,
                    canInteract = function()
                        local s = Client.state(id)
                        return not busy and s.state == States.ROBBERY_ACTIVE and s.registers and s.registers[i] == false and not Client.blockedJob()
                    end,
                    onSelect = function() rob(id, i, reg) end,
        })
    end
end)

Client.onExit(function(id)
    for _, t in ipairs(targets[id] or {}) do Props.detach(t) end
    for _, p in ipairs(props[id] or {}) do if DoesEntityExist(p) then DeleteEntity(p) end end
    targets[id], props[id] = nil, nil
end)

