if not Config.Debug then return end

local editing = false

RegisterCommand('idpropedit', function(_, args)
    if editing then return end
    local dept = Config.Departments[args[1] or 'mpd']
    local cfg = dept and Anim.resolveProp(dept.animation.prop)
    if not cfg then return lib.notify({ description = 'No prop model available for that department.', type = 'error' }) end
    editing = true

    local hold = dept.animation.hold
    lib.requestAnimDict(hold.dict)
    TaskPlayAnim(cache.ped, hold.dict, hold.clip, 4.0, 4.0, -1, 49, 0.0, false, false, false)
    Anim.freeze(hold, function() return editing end)
    local model = lib.requestModel(cfg.model)
    local coords = GetEntityCoords(cache.ped)
    local obj = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityCollision(obj, false, false)
    local pos, rot = cfg.pos, cfg.rot
    local bone = GetPedBoneIndex(cache.ped, cfg.bone)

    local function attach()
        AttachEntityToEntity(obj, cache.ped, bone, pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, false, 1, true)
    end
    attach()
    lib.showTextUI(('%s  \nArrows / PgUp / PgDn: move  \nHold Shift: rotate  \nEnter: copy  \nBackspace: exit'):format(cfg.model))

    while editing do
        DisableControlAction(0, 172, true) DisableControlAction(0, 173, true)
        DisableControlAction(0, 174, true) DisableControlAction(0, 175, true)
        DisableControlAction(0, 10, true) DisableControlAction(0, 11, true)
        local shift = IsControlPressed(0, 21)
        local d = vec3(
            (IsDisabledControlPressed(0, 175) and 1 or 0) - (IsDisabledControlPressed(0, 174) and 1 or 0),
            (IsDisabledControlPressed(0, 172) and 1 or 0) - (IsDisabledControlPressed(0, 173) and 1 or 0),
            (IsDisabledControlPressed(0, 10) and 1 or 0) - (IsDisabledControlPressed(0, 11) and 1 or 0))
        if d ~= vec3(0, 0, 0) then
            if shift then rot = rot + d * 1.0 else pos = pos + d * 0.002 end
            attach()
        end
        if IsControlJustPressed(0, 191) then
            local line = ('pos = vec3(%.3f, %.3f, %.3f),\nrot = vec3(%.1f, %.1f, %.1f),'):format(pos.x, pos.y, pos.z, rot.x, rot.y, rot.z)
            print(line)
            lib.setClipboard(line)
            lib.notify({ description = 'Offsets copied to clipboard and printed in F8.', type = 'success' })
        end
        if IsControlJustPressed(0, 194) then editing = false end
        Wait(0)
    end

    lib.hideTextUI()
    DeleteEntity(obj)
    StopAnimTask(cache.ped, hold.dict, hold.clip, 2.0)
end, false)
