local active, pos, heading, blip = false, nil, 0.0, nil

local BLOCK = { 10, 11, 19, 21, 26, 29, 38, 44, 45, 47, 172, 173, 174, 175, 191, 194 }

local function v3() return ('vector3(%.2f, %.2f, %.2f)'):format(pos.x, pos.y, pos.z) end
local function v4() return ('vector4(%.2f, %.2f, %.2f, %.2f)'):format(pos.x, pos.y, pos.z, heading) end

local function notify(msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

local function push()
    SendNUIMessage({ action = 'update', v3 = v3(), v4 = v4() })
    if blip then SetBlipCoords(blip, pos.x, pos.y, pos.z) end
end

local function copy(text)
    SendNUIMessage({ action = 'copy', text = text })
    print('[RSVX_VectorTool] ' .. text)
    notify('Copied ~p~' .. text)
end

local function reset()
    local ped = PlayerPedId()
    pos = GetEntityCoords(ped)
    heading = GetEntityHeading(ped)
end

local function toggleBlip()
    if blip then
        RemoveBlip(blip)
        blip = nil
        return
    end
    blip = AddBlipForCoord(pos.x, pos.y, pos.z)
    SetBlipSprite(blip, Config.BlipSprite)
    SetBlipColour(blip, Config.BlipColour)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName('Vector tool')
    EndTextCommandSetBlipName(blip)
end

local function stop()
    active = false
    if blip then RemoveBlip(blip) blip = nil end
    SendNUIMessage({ action = 'hide' })
end

local function start()
    reset()
    active = true
    SendNUIMessage({ action = 'show' })
    push()

    CreateThread(function()
        while active do
            for i = 1, #BLOCK do DisableControlAction(0, BLOCK[i], true) end

            local dt = GetFrameTime()
            local speed = Config.Speed
            if IsDisabledControlPressed(0, 21) then speed = Config.FastSpeed
            elseif IsDisabledControlPressed(0, 19) then speed = Config.FineSpeed end

            -- movement follows the camera so "up" is always away from you
            local cam = math.rad(GetGameplayCamRot(2).z)
            local fwd = vector3(-math.sin(cam), math.cos(cam), 0.0)
            local right = vector3(math.cos(cam), math.sin(cam), 0.0)
            local move = vector3(0.0, 0.0, 0.0)

            if IsDisabledControlPressed(0, 172) then move = move + fwd end
            if IsDisabledControlPressed(0, 173) then move = move - fwd end
            if IsDisabledControlPressed(0, 175) then move = move + right end
            if IsDisabledControlPressed(0, 174) then move = move - right end
            if IsDisabledControlPressed(0, 10) then move = move + vector3(0.0, 0.0, 1.0) end
            if IsDisabledControlPressed(0, 11) then move = move - vector3(0.0, 0.0, 1.0) end

            local turn = 0.0
            if IsDisabledControlPressed(0, 44) then turn = turn + 1.0 end
            if IsDisabledControlPressed(0, 38) then turn = turn - 1.0 end

            local changed = false
            if #move > 0.0 then
                pos = pos + move * speed * dt
                changed = true
            end
            if turn ~= 0.0 then
                heading = (heading + turn * Config.TurnSpeed * (speed / Config.Speed) * dt) % 360.0
                changed = true
            end

            if IsDisabledControlJustPressed(0, 47) then
                local ok, gz = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 2.0, false)
                if ok then pos = vector3(pos.x, pos.y, gz) changed = true else notify('No ground found below') end
            end
            if IsDisabledControlJustPressed(0, 45) then reset() changed = true end
            if IsDisabledControlJustPressed(0, 29) then toggleBlip() end
            if IsDisabledControlJustPressed(0, 191) then copy(v4()) end
            if IsDisabledControlJustPressed(0, 26) then copy(v3()) end
            if IsDisabledControlJustPressed(0, 194) then stop() end

            if changed then push() end

            local h = math.rad(heading)
            local dir = vector3(-math.sin(h), math.cos(h), 0.0)
            DrawMarker(28, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.12, 0.12, 0.12, 139, 92, 246, 220, false, false, 2, false, nil, nil, false)
            DrawLine(pos.x, pos.y, pos.z, pos.x + dir.x, pos.y + dir.y, pos.z, 255, 255, 255, 255)
            DrawLine(pos.x, pos.y, pos.z, pos.x, pos.y, pos.z - 1.0, 139, 92, 246, 255)

            Wait(0)
        end
    end)
end

RegisterCommand(Config.Command, function()
    if active then stop() else start() end
end, Config.Restricted)

RegisterKeyMapping(Config.Command, 'Toggle RSVX vector tool', 'keyboard', Config.Key)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and active then stop() end
end)
