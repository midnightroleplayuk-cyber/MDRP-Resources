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
        if reg.spawn and reg.model then props[id][#props[id] + 1] = Props.spawn(reg.model, reg.coords) end
        targets[id][#targets[id] + 1] = exports.ox_target:addSphereZone({
            coords = Utils.vec3(reg.coords),
            radius = 0.6,
            debug = Config.Debug,
            options = {
                {
                    name = ('rsvx_sr_reg_%s_%d'):format(id, i),
                    icon = 'fas fa-cash-register',
                    label = locale('target_register'),
                    distance = Config.Security.interactDistance,
                    canInteract = function()
                        local s = Client.state(id)
                        return not busy and s.state == States.ROBBERY_ACTIVE and s.registers and s.registers[i] == false and not Client.blockedJob()
                    end,
                    onSelect = function() rob(id, i, reg) end,
                },
            },
        })
    end
end)

Client.onExit(function(id)
    for _, t in ipairs(targets[id] or {}) do exports.ox_target:removeZone(t) end
    for _, p in ipairs(props[id] or {}) do if DoesEntityExist(p) then DeleteEntity(p) end end
    targets[id], props[id] = nil, nil
end)

