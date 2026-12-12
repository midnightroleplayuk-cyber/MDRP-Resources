local incidentBlips = {}
local streetSent = {}

local function blipFor(inc)
    local b = incidentBlips[inc.id]
    if not b then
        b = AddBlipForCoord(inc.coords.x, inc.coords.y, inc.coords.z)
        SetBlipSprite(b, inc.kind == 'rtc' and 380 or inc.kind == 'rescue' and 305 or Config.Dispatch.blipSprite)
        SetBlipColour(b, Config.Dispatch.blipColour)
        SetBlipScale(b, 1.0)
        SetBlipAsShortRange(b, false)
        incidentBlips[inc.id] = b
    end
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(('%s - %s'):format(inc.ref, inc.label))
    EndTextCommandSetBlipName(b)
    return b
end

RegisterNetEvent('rsvx_fire:client:incidents', function(list)
    FR.incidents = list
    local seen = {}
    for _, inc in ipairs(list) do
        seen[inc.id] = true
        blipFor(inc)
        if not inc.street and not streetSent[inc.id] then
            streetSent[inc.id] = true
            TriggerServerEvent('rsvx_fire:server:street', inc.id, FR.Street(inc.coords))
        end
    end
    for id, b in pairs(incidentBlips) do
        if not seen[id] then RemoveBlip(b) incidentBlips[id] = nil end
    end
    if FR.attached and not seen[FR.attached] then FR.attached = nil end
    FR.PushMDT('incidents', list)
end)

RegisterNetEvent('rsvx_fire:client:dispatch', function(d)
    local street = FR.Street(d.coords)
    PlaySoundFrontend(-1, 'Event_Message_Purple', 'GTAO_FM_Events_Soundset', false)
    lib.notify({
        id = 'rsvx_fire_dispatch_' .. d.id,
        title = ('P%d  %s'):format(d.priority, d.ref),
        description = ('%s\n%s%s\nOpen the MDT (%s) to attach.'):format(d.label, street, d.description and ('\n' .. d.description) or '', Config.Keys.mdt),
        type = d.priority <= 1 and 'error' or 'warning',
        duration = 12000,
        icon = 'fire',
    })
    local b = blipFor({ id = d.id, coords = d.coords, ref = d.ref, label = d.label, kind = Config.IncidentTypes[d.type] and Config.IncidentTypes[d.type].kind })
    SetBlipFlashes(b, true)
    SetTimeout(20000, function() if DoesBlipExist(b) then SetBlipFlashes(b, false) end end)
    if not streetSent[d.id] then
        streetSent[d.id] = true
        TriggerServerEvent('rsvx_fire:server:street', d.id, street)
    end
end)

RegisterNetEvent('rsvx_fire:client:attached', function(id, coords)
    FR.attached = id
    SetNewWaypoint(coords.x, coords.y)
    FR.Notify(L('incident_attached', '#' .. id), 'success')
end)

RegisterCommand('fattach', function(_, args)
    if not FR.onDuty then return end
    local id = tonumber(args[1])
    if not id then
        local best, bd
        for _, inc in ipairs(FR.incidents) do
            local d = #(GetEntityCoords(cache.ped) - vec3(inc.coords.x, inc.coords.y, inc.coords.z))
            if not bd or d < bd then best, bd = inc.id, d end
        end
        id = best
    end
    if not id then return FR.Notify('No active incidents.', 'error') end
    lib.callback.await('rsvx_fire:mdt', false, 'attach', { id = id })
end, false)

AddEventHandler('rsvx_fire:client:offDuty', function()
    for _, b in pairs(incidentBlips) do RemoveBlip(b) end
    incidentBlips, FR.incidents, FR.attached = {}, {}, nil
end)
