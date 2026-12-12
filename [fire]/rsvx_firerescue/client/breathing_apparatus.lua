local saved = nil
local baProp = nil
local distress = false
local distressBlips = {}

local function gender()
    return GetEntityModel(cache.ped) == joaat('mp_f_freemode_01') and 'female' or 'male'
end

local function applyKit(on)
    local ped = cache.ped
    FR.DeleteProp(baProp)
    baProp = on and FR.AttachProp('ba') or nil
    if on then
        saved = {}
        for _, c in ipairs(Config.BA.clothing[gender()]) do
            saved[#saved + 1] = { component = c.component, drawable = GetPedDrawableVariation(ped, c.component), texture = GetPedTextureVariation(ped, c.component) }
            SetPedComponentVariation(ped, c.component, c.drawable, c.texture, 0)
        end
    elseif saved then
        for _, c in ipairs(saved) do SetPedComponentVariation(ped, c.component, c.drawable, c.texture, 0) end
        saved = nil
    end
end

function FR.ToggleBA(slot)
    if not FR.Progress(FR.ba and 'Removing BA set' or 'Donning BA set', 5, { 'clothingtie', 'try_tie_positive_a' }) then return end
    local ok, wearing = lib.callback.await('rsvx_fire:ba:toggle', false, slot)
    if not ok then return wearing and FR.Notify(wearing, 'error') end
    if not wearing then
        applyKit(false)
        FR.Notify('BA set removed.')
    end
end

local function setDistress(on)
    if distress == on then return end
    distress = on
    TriggerServerEvent('rsvx_fire:server:distress', on)
    FR.Nui({ type = 'distress', active = on, self = true })
end

RegisterNetEvent('rsvx_fire:client:ba', function(data)
    local was = FR.ba ~= nil
    FR.ba = data
    if data and not was then
        applyKit(true)
        FR.Notify(('BA started up - set %s, %d bar.'):format(data.serial, data.pressure), 'success')
    elseif not data then
        applyKit(false)
        FR.baCommitted = {}
        setDistress(false)
    end
    FR.Nui({ type = 'ba', show = data ~= nil, pressure = data and data.pressure, capacity = Config.BA.capacity, whistle = Config.BA.whistle, serial = data and data.serial })
    if data and not was then
        CreateThread(function()
            local still, pos = 0, GetEntityCoords(cache.ped)
            while FR.ba do
                Wait(1000)
                if not FR.ba then break end -- taken off during the wait
                local now = GetEntityCoords(cache.ped)
                local committed = next(FR.baCommitted) ~= nil
                if committed and #(now - pos) < 0.2 and not distress then
                    still = still + 1
                    if still == Config.BA.autoDistressSeconds - 10 then FR.Notify('ADSU pre-alarm - move to cancel.', 'warning') FR.Nui({ type = 'prealarm' }) end
                    if still >= Config.BA.autoDistressSeconds then setDistress(true) end
                else
                    still = 0
                end
                pos = now
                if FR.ba.pressure <= 0 and not IsPedDeadOrDying(cache.ped, true) then
                    ApplyDamageToPed(cache.ped, 4, false)
                end
            end
        end)
    end
end)

RegisterNetEvent('rsvx_fire:client:baPressure', function(p, warn)
    if not FR.ba then return end
    FR.ba.pressure = p
    FR.Nui({ type = 'ba', show = true, pressure = p, capacity = Config.BA.capacity, whistle = Config.BA.whistle, serial = FR.ba.serial, warn = warn })
end)

RegisterNetEvent('rsvx_fire:client:baCommitted', function(incId, on)
    FR.baCommitted[incId] = on or nil
    FR.Notify(on and 'Tally handed in - you are committed.' or 'Tally collected - you are withdrawn.', 'inform')
end)

lib.addKeybind({
    name = 'rsvx_fire_distress',
    description = 'Fire & Rescue: BA distress signal',
    defaultKey = Config.Keys.distress,
    onPressed = function()
        if FR.ba then setDistress(not distress) end
    end,
})

RegisterNetEvent('rsvx_fire:client:distress', function(src, name, coords, on)
    if distressBlips[src] then RemoveBlip(distressBlips[src]) distressBlips[src] = nil end
    if on then
        local b = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(b, 303)
        SetBlipColour(b, 1)
        SetBlipFlashes(b, true)
        SetBlipScale(b, 1.1)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString('BA distress: ' .. name)
        EndTextCommandSetBlipName(b)
        distressBlips[src] = b
        if src ~= cache.serverId then
            FR.Notify(L('ba_distress', name), 'error', 12000)
            FR.Nui({ type = 'distress', active = true, self = false })
        end
    end
end)

RegisterNetEvent('rsvx_fire:client:evacuate', function(ref)
    FR.Notify(L('evacuate') .. ' (' .. ref .. ')', 'error', 15000)
    FR.Nui({ type = 'evacuate' })
end)

-- Entry control point targets are created per scene in rescue.lua.
function FR.EcoOptions(scene)
    return {
        {
            name = 'rsvx_fire_tally_in', icon = 'fa-solid fa-id-badge', label = 'Hand in BA tally (go under air)', distance = 3.0,
            canInteract = function() return FR.ba ~= nil and not FR.baCommitted[scene.id] end,
            onSelect = function()
                local ok, err = lib.callback.await('rsvx_fire:ba:tallyIn', false, scene.id)
                if not ok then FR.Notify(err or 'Unable', 'error') end
            end,
        },
        {
            name = 'rsvx_fire_tally_out', icon = 'fa-solid fa-person-walking-arrow-right', label = 'Collect BA tally (withdraw)', distance = 3.0,
            canInteract = function() return FR.baCommitted[scene.id] == true end,
            onSelect = function()
                local ok, err = lib.callback.await('rsvx_fire:ba:tallyOut', false, scene.id)
                if not ok then FR.Notify(err or 'Unable', 'error') end
            end,
        },
        {
            name = 'rsvx_fire_board', icon = 'fa-solid fa-clipboard-list', label = 'View entry control board', distance = 3.0,
            canInteract = function() return FR.onDuty end,
            onSelect = function() FR.OpenMDT({ view = 'incident', id = scene.id, tab = 'ba' }) end,
        },
    }
end

AddEventHandler('rsvx_fire:client:offDuty', function()
    for _, b in pairs(distressBlips) do RemoveBlip(b) end
    distressBlips = {}
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and FR.ba then applyKit(false) end
end)
