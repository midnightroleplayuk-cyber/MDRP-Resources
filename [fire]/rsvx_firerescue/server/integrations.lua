Integrations = {}

-- Frozen world prop from Config.Props. Returns nil when no model is configured.
function SpawnWorldProp(key, coords, heading)
    local model = Utils.PropModel(key)
    if not model then return nil end
    local e = CreateObjectNoOffset(joaat(model), coords.x, coords.y, coords.z, true, true, false)
    local timeout = GetGameTimer() + 3000
    while not DoesEntityExist(e) and GetGameTimer() < timeout do Wait(25) end
    if not DoesEntityExist(e) then return nil end
    FreezeEntityPosition(e, true)
    SetEntityRotation(e, 0.0, 0.0, heading or 0.0, 2, false)
    return e
end

-- Notifies another department's on-duty players. Always also fires an event so
-- external resources (control room, MDTs) can pick it up.
-- Sends a Vinewood Dispatch alert to the other service. Returns how many of them are on duty.
function Integrations.Notify(dept, title, message, coords, ref)
    local def = Config.Integrations[dept]
    if not def then return 0 end
    TriggerEvent('rsvx_fire:server:crossNotify', dept, { title = title, message = message, coords = coords, ref = ref })
    if not coords then return VW.OnDuty(def.service) end
    return VW.Request(def.service, title, message, coords, 2)
end

function Integrations.Available(dept)
    local def = Config.Integrations[dept]
    return def ~= nil and VW.OnDuty(def.service) > 0
end

function Integrations.Broadcast(event, incident)
    local summary = incident and Incidents.Summary(incident) or nil
    TriggerEvent('rsvx_fire:server:incident', event, summary)
    local ok, err = pcall(Config.Integrations.onIncident, event, summary)
    if not ok then print(('[rsvx_fire] onIncident hook error: %s'):format(err)) end
end
