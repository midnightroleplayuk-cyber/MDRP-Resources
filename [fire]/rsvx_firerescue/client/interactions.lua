function FR.RotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local c = math.abs(math.cos(x))
    return vec3(-math.sin(z) * c, math.cos(z) * c, math.sin(x))
end

function FR.Raycast(from, dir, range, ignore)
    local to = from + dir * range
    local h = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, -1, ignore or 0, 7)
    local _, hit, coords = GetShapeTestResult(h)
    if hit == 1 then return coords end
    local found, gz = GetGroundZFor_3dCoord(to.x, to.y, to.z + 2.0, false)
    return vec3(to.x, to.y, found and gz or to.z)
end

function FR.RequestControl(entity, ms)
    if NetworkHasControlOfEntity(entity) then return true end
    local timeout = GetGameTimer() + (ms or 2000)
    NetworkRequestControlOfEntity(entity)
    while not NetworkHasControlOfEntity(entity) and GetGameTimer() < timeout do
        Wait(50)
        NetworkRequestControlOfEntity(entity)
    end
    return NetworkHasControlOfEntity(entity)
end

function FR.OwnsEntity(entity)
    return DoesEntityExist(entity) and NetworkGetEntityOwner(entity) == PlayerId()
end

function FR.NetEntity(net)
    if not net or not NetworkDoesNetworkIdExist(net) then return 0 end
    return NetworkGetEntityFromNetworkId(net)
end

function FR.NearestIncident(maxDist)
    local pos = GetEntityCoords(cache.ped)
    local best, bd
    for id, s in pairs(FR.scenes) do
        local d = #(pos - vec3(s.coords.x, s.coords.y, s.coords.z))
        if d < (maxDist or 150.0) and (not bd or d < bd) then best, bd = id, d end
    end
    return best and FR.scenes[best], bd
end

lib.addKeybind({
    name = 'rsvx_fire_mdt',
    description = 'Fire & Rescue: open MDT',
    defaultKey = Config.Keys.mdt,
    onPressed = function()
        if FR.data.fire then FR.OpenMDT() end
    end,
})

lib.addKeybind({
    name = 'rsvx_fire_status',
    description = 'Fire & Rescue: set unit status',
    defaultKey = Config.Keys.status,
    onPressed = function()
        if not FR.onDuty then return end
        local opts = {}
        for key, s in pairs(Config.Dispatch.statuses) do
            opts[#opts + 1] = {
                title = s.label,
                onSelect = function()
                    if lib.callback.await('rsvx_fire:status:set', false, key) then FR.Notify('Status: ' .. s.label, 'success') end
                end,
            }
        end
        table.sort(opts, function(a, b) return a.title < b.title end)
        lib.registerContext({ id = 'rsvx_fire_status', title = 'Unit status', options = opts })
        lib.showContext('rsvx_fire_status')
    end,
})
