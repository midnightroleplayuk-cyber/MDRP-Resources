local active = {}

local function nearestPoint(st, pos)
    local pts = (st.alarm and #st.alarm.speakers > 0) and st.alarm.speakers or { st.duty }
    local best
    for _, p in ipairs(pts) do
        local d = #(pos - vec3(p.x, p.y, p.z))
        if not best or d < best then best = d end
    end
    return best
end

RegisterNetEvent('rsvx_fire:client:turnout', function(d)
    local st = Config.Stations[d.station]
    if not st or active[d.station] then return end
    active[d.station] = true
    local A = Config.Alarms
    local started = GetGameTimer()
    local lights = (st.alarm and #st.alarm.lights > 0) and st.alarm.lights or { st.duty }
    local col = A.lightColour

    CreateThread(function()
        while GetGameTimer() - started < A.seconds * 1000 do
            local on = (GetGameTimer() // 350) % 2 == 0
            if on and #(GetEntityCoords(cache.ped) - st.duty) < A.hearDistance + 60.0 then
                for _, l in ipairs(lights) do DrawLightWithRangeAndShadow(l.x, l.y, l.z, col[1], col[2], col[3], 9.0, 18.0, 4.0) end
            end
            Wait(0)
        end
    end)

    CreateThread(function()
        while GetGameTimer() - started < A.seconds * 1000 do
            local dist = nearestPoint(st, GetEntityCoords(cache.ped))
            local vol = dist < A.hearDistance and (1 - dist / A.hearDistance) or 0
            FR.Nui({ type = 'turnout', priority = d.priority, volume = vol })
            Wait(1000)
        end
        FR.Nui({ type = 'turnout', stop = true })
        active[d.station] = nil
    end)
end)
