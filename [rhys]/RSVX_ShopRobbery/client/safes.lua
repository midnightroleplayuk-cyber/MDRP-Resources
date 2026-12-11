local targets, props = {}, {}
local busy = false
local keypad

local function collect(id, index, safe, token, openDuration, collectDuration)
    local c = safe.coords
    TaskTurnPedToFaceCoord(cache.ped, c.x, c.y, c.z, 600)
    Wait(600)
    local ok = true
    if openDuration and openDuration > 0 then
        local a = Config.Safe.openAnim
        ok = lib.progressBar({
            duration = openDuration, label = locale('opening_safe'), canCancel = true,
            disable = { move = true, car = true, combat = true },
            anim = { dict = a.dict, clip = a.clip, flag = a.flag },
        })
    end
    if ok then
        local a = Config.Safe.collectAnim
        ok = lib.progressBar({
            duration = collectDuration, label = locale('collecting_safe'), canCancel = true,
            disable = { move = true, car = true, combat = true },
            anim = { dict = a.dict, clip = a.clip, flag = a.flag },
        })
    end
    ClearPedTasks(cache.ped)
    if ok and lib.callback.await('rsvx_sr:safeCollect', false, token) then
        PlaySoundFrontend(-1, 'ROBBERY_MONEY_TOTAL', 'HUD_FRONTEND_CUSTOM_SOUNDSET', false)
    elseif not ok then
        TriggerServerEvent('rsvx_sr:safeCancel', id, index)
    end
    busy = false
end

local function closeKeypad()
    keypad = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'keypad', show = false })
end

local function use(id, index, safe)
    if busy then return end
    busy = true
    local res, err = lib.callback.await('rsvx_sr:safeAccess', false, id, index)
    if not res then
        if type(err) == 'string' then Bridge.notify(err, 'error') end
        busy = false
        return
    end
    if res.opened then
        return collect(id, index, safe, res.token, 0, res.duration)
    end
    keypad = { id = id, index = index, safe = safe }
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'keypad', show = true, length = res.length, attemptsLeft = res.attemptsLeft,
        labels = { title = locale('keypad_title'), locked = locale('keypad_locked'), prompt = locale('keypad_prompt'), clear = locale('keypad_clear'), enter = locale('keypad_enter') },
    })
end

RegisterNUICallback('keypadSubmit', function(data, cb)
    if not keypad then return cb({ ok = false }) end
    local k = keypad
    local res = lib.callback.await('rsvx_sr:safeSubmit', false, k.id, k.index, tostring(data.code or ''))
    cb(res or { ok = false })
    if res and res.ok then
        SetTimeout(700, function()
            closeKeypad()
            collect(k.id, k.index, k.safe, res.token, res.openDuration, res.collectDuration)
        end)
    elseif res and res.lockout then
        Bridge.notify(locale('safe_lockout', res.lockout), 'error')
        SetTimeout(900, function()
            closeKeypad()
            busy = false
        end)
    end
end)

RegisterNUICallback('keypadClose', function(_, cb)
    cb(true)
    if keypad then
        closeKeypad()
        busy = false
    end
end)

Client.onEnter(function(id, loc)
    targets[id], props[id] = {}, {}
    for i, safe in ipairs(loc.safes) do
        if safe.spawn and safe.model then props[id][#props[id] + 1] = Props.spawn(safe.model, safe.coords) end
        targets[id][#targets[id] + 1] = exports.ox_target:addSphereZone({
            coords = Utils.vec3(safe.coords),
            radius = 0.7,
            debug = Config.Debug,
            options = {
                {
                    name = ('rsvx_sr_safe_%s_%d'):format(id, i),
                    icon = 'fas fa-vault',
                    label = locale('target_safe'),
                    distance = Config.Security.interactDistance,
                    canInteract = function()
                        local s = Client.state(id)
                        local st = s.safes and s.safes[i]
                        return not busy and s.state == States.ROBBERY_ACTIVE and st and not st.looted and not Client.blockedJob()
                    end,
                    onSelect = function() use(id, i, safe) end,
                },
            },
        })
    end
end)

Client.onExit(function(id)
    if keypad and keypad.id == id then
        closeKeypad()
        busy = false
    end
    for _, t in ipairs(targets[id] or {}) do exports.ox_target:removeZone(t) end
    for _, p in ipairs(props[id] or {}) do if DoesEntityExist(p) then DeleteEntity(p) end end
    targets[id], props[id] = nil, nil
end)
