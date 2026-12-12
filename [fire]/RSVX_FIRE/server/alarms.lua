-- Station turnout: the station nearest the incident gets the alarm, and the turnout time is logged.
Alarms = {}

local function nearest(inc)
    local best, bd
    for id, st in pairs(Config.Stations) do
        if st.department == inc.department or not Config.Departments[st.department] then
            local d = Utils.dist2d(st.duty, inc.coords)
            if not bd or d < bd then best, bd = id, d end
        end
    end
    return best
end

function Alarms.Turnout(inc)
    local id = nearest(inc)
    if not id then return end
    local st = Config.Stations[id]
    inc.station, inc.alertedAt, inc.turnout = id, os.time(), nil
    Incidents.Log(inc, ('Turnout: %s'):format(st.label), 'Control')
    VW.Note(inc, ('Turnout: %s'):format(st.label), 'Fire Control')
    if Config.Alarms.enabled then
        TriggerClientEvent('rsvx_fire:client:turnout', -1, { station = id, id = inc.id, ref = inc.ref, label = inc.label, priority = inc.priority, street = inc.street })
    end
end

CreateThread(function()
    while true do
        Wait(2000)
        for _, inc in pairs(Incidents.active) do
            local st = inc.alertedAt and not inc.turnout and Config.Stations[inc.station]
            if st then
                for _, ap in pairs(Appliances.spawned) do
                    if DoesEntityExist(ap.entity) and ap.driver and inc.attending[(Framework.GetData(ap.driver) or {}).citizenid or ''] then
                        if #(GetEntityCoords(ap.entity) - st.garage.returnPoint) > st.garage.returnRadius + 15.0 then
                            local secs = os.time() - inc.alertedAt
                            inc.turnout = secs
                            local txt = ('Turnout time %d:%02d (%s, target %d:%02d)'):format(secs // 60, secs % 60, ap.callsign, Config.Alarms.turnoutTarget // 60, Config.Alarms.turnoutTarget % 60)
                            Incidents.Log(inc, txt)
                            VW.Note(inc, ('%s mobile'):format(ap.callsign), 'Fire Control')
                            break
                        end
                    end
                end
            end
        end
    end
end)
