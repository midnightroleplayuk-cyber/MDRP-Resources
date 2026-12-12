local isOpen = false

function FR.OpenMDT(route)
    if isOpen or not FR.data.fire then return end
    isOpen = true
    SetNuiFocus(true, true)
    FR.Nui({ type = 'open', route = route })
end

function FR.PushMDT(kind, payload)
    if isOpen then FR.Nui({ type = 'push', kind = kind, data = payload }) end
end

local function close()
    isOpen = false
    SetNuiFocus(false, false)
end

RegisterNUICallback('close', function(_, cb)
    close()
    cb(true)
end)

RegisterNUICallback('req', function(body, cb)
    local data = body.data or {}
    if body.action == 'createIncident' then
        if data.where == 'here' then
            data.street = FR.Street(GetEntityCoords(cache.ped))
        elseif data.where == 'waypoint' then
            local blip = GetFirstBlipInfoId(8)
            if not DoesBlipExist(blip) then return cb({ ok = false, err = 'Set a waypoint first.' }) end
            local c = GetBlipInfoIdCoord(blip)
            local found, gz = GetGroundZFor_3dCoord(c.x, c.y, 1000.0, false)
            data.coords = { x = c.x, y = c.y, z = found and gz or c.z }
            data.street = FR.Street(vec3(c.x, c.y, c.z))
        end
    end
    local res, err = lib.callback.await('rsvx_fire:mdt', false, body.action, data)
    cb({ ok = res ~= nil and res ~= false, data = res, err = err })
end)

RegisterNUICallback('waypoint', function(c, cb)
    if c and c.x then SetNewWaypoint(c.x + 0.0, c.y + 0.0) end
    cb(true)
end)

RegisterNUICallback('quizSubmit', function(body, cb)
    local res = lib.callback.await('rsvx_fire:training:submit', false, body.answers)
    SetNuiFocus(false, false)
    cb(res or false)
end)

RegisterNetEvent('rsvx_fire:client:quiz', function(quiz)
    SetNuiFocus(true, true)
    FR.Nui({ type = 'quiz', quiz = quiz })
end)

RegisterCommand('firemdt', function() FR.OpenMDT() end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and isOpen then SetNuiFocus(false, false) end
end)
