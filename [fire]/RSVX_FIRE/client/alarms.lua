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
    local mine = FR.onDuty and FR.station == d.station or (FR.onDuty and #(GetEntityCoords(cache.ped) - st.duty) < 80.0)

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

    if not mine then return end
    PlaySoundFrontend(-1, 'Event_Message_Purple', 'GTAO_FM_Events_Soundset', false)
    CreateThread(function()
        local t0 = GetGameTimer()
        while GetGameTimer() - t0 < 180000 and FR.onDuty do
            local secs = (GetGameTimer() - t0) // 1000
            if #(GetEntityCoords(cache.ped) - st.duty) > 120.0 then break end
            lib.showTextUI(('**TURNOUT  %s**  \n%s%s  \n%d:%02d'):format(d.ref, d.label, d.street and ('  \n' .. d.street) or '', secs // 60, secs % 60), { position = 'top-center', icon = 'bell' })
            Wait(1000)
        end
        lib.hideTextUI()
    end)
end)
