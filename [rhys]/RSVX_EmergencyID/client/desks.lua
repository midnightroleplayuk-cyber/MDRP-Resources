local spawned = {}

local function applyAppearance(ped, raw)
    local ok, look = pcall(json.decode, raw or '')
    if not ok or type(look) ~= 'table' then return end
    if look.kind == 'illenium' and GetResourceState('illenium-appearance') == 'started' then
        exports['illenium-appearance']:setPedAppearance(ped, look.data)
        return
    end
    local m = GetEntityModel(ped)
    if m == `mp_m_freemode_01` or m == `mp_f_freemode_01` then
        SetPedHeadBlendData(ped, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.0, false)
    end
    for _, c in ipairs(look.comps or {}) do
        SetPedComponentVariation(ped, c[1], c[2], c[3], c[4] or 0)
    end
    for _, p in ipairs(look.props or {}) do
        if p[2] == -1 then ClearPedProp(ped, p[1]) else SetPedPropIndex(ped, p[1], p[2], p[3], true) end
    end
    if look.hair then SetPedHairColor(ped, look.hair[1], look.hair[2]) end
end

local function captureAppearance()
    local ped = cache.ped
    if GetResourceState('illenium-appearance') == 'started' then
        return { kind = 'illenium', data = exports['illenium-appearance']:getPedAppearance(ped) }
    end
    local comps, props = {}, {}
    for i = 0, 11 do
        comps[#comps + 1] = { i, GetPedDrawableVariation(ped, i), GetPedTextureVariation(ped, i), GetPedPaletteVariation(ped, i) }
    end
    for i = 0, 7 do
        props[#props + 1] = { i, GetPedPropIndex(ped, i), GetPedPropTextureIndex(ped, i) }
    end
    return { kind = 'basic', comps = comps, props = props, hair = { GetPedHairColor(ped), GetPedHairHighlightColor(ped) } }
end

local function despawnAll()
    for _, s in pairs(spawned) do
        s.point:remove()
        if s.ped and DoesEntityExist(s.ped) then
            exports.ox_target:removeLocalEntity(s.ped, 'rsvx_emergencyid_issue')
            DeletePed(s.ped)
        end
    end
    spawned = {}
end

local function spawnDesk(desk)
    local s = {}
    s.point = lib.points.new({
        coords = desk.coords.xyz,
        distance = 40.0,
        onEnter = function()
            local ok, model = pcall(lib.requestModel, tonumber(desk.model) or desk.model, 5000)
            if not ok then return end
            local ped = CreatePed(4, model, desk.coords.x, desk.coords.y, desk.coords.z - 1.0, desk.coords.w, false, true)
            SetModelAsNoLongerNeeded(model)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            if desk.appearance then applyAppearance(ped, desk.appearance) else SetPedDefaultComponentVariation(ped) end
            TaskStartScenarioInPlace(ped, Config.IssuePhoto.scenario, 0, true)
            exports.ox_target:addLocalEntity(ped, {
                {
                    name = 'rsvx_emergencyid_issue',
                    label = desk.label,
                    icon = 'fa-solid fa-camera',
                    distance = 2.5,
                    onSelect = function() StartIssue(desk.id, ped) end,
                },
            })
            s.ped = ped
        end,
        onExit = function()
            if s.ped and DoesEntityExist(s.ped) then
                exports.ox_target:removeLocalEntity(s.ped, 'rsvx_emergencyid_issue')
                DeletePed(s.ped)
            end
            s.ped = nil
        end,
    })
    spawned[desk.id] = s
end

local function setDesks(list)
    despawnAll()
    for _, desk in ipairs(list or {}) do spawnDesk(desk) end
end

RegisterNetEvent('RSVX_EmergencyID:client:desks', function(list)
    if GetInvokingResource() then return end
    setDesks(list)
end)

CreateThread(function()
    setDesks(lib.callback.await('RSVX_EmergencyID:desks:list', false))
end)

local function action(name, data)
    TriggerServerEvent('RSVX_EmergencyID:server:deskAction', name, data)
end

local function street(c)
    local s = GetStreetNameAtCoord(c.x, c.y, c.z)
    return GetStreetNameFromHashKey(s)
end

local openMenu

local function deskMenu(desk)
    lib.registerContext({
        id = 'rsvx_id_desk',
        title = desk.label,
        menu = 'rsvx_id_desks',
        options = {
            { title = 'Move here', description = 'Place the ped where you are standing, facing your direction', icon = 'location-dot',
              onSelect = function() action('move', { id = desk.id }) end },
            { title = 'Copy my clothing', description = 'The ped takes your current model and outfit', icon = 'shirt',
              onSelect = function() action('outfit', { id = desk.id, model = GetEntityModel(cache.ped), appearance = captureAppearance() }) end },
            { title = 'Reset clothing', description = 'Back to the default department ped', icon = 'rotate-left',
              onSelect = function() action('resetOutfit', { id = desk.id }) end },
            { title = 'Rename', icon = 'pen',
              onSelect = function()
                  local input = lib.inputDialog('Rename desk', { { type = 'input', label = 'Label', default = desk.label, max = 64 } })
                  if input then action('rename', { id = desk.id, label = input[1] }) end
              end },
            { title = 'Teleport to desk', icon = 'person-walking-arrow-right',
              onSelect = function() SetEntityCoords(cache.ped, desk.coords.x, desk.coords.y, desk.coords.z, false, false, false, false) end },
            { title = 'Delete desk', icon = 'trash', iconColor = '#c8102e',
              onSelect = function()
                  if lib.alertDialog({ header = 'Delete desk', content = ('Delete **%s**?'):format(desk.label), centered = true, cancel = true }) == 'confirm' then
                      action('delete', { id = desk.id })
                  end
              end },
        },
    })
    lib.showContext('rsvx_id_desk')
end

openMenu = function(list)
    local options = {}
    for _, key in ipairs({ 'mpd', 'mhs', 'mfr' }) do
        local dept = Config.Departments[key]
        if dept then
            options[#options + 1] = {
                title = ('Add %s desk here'):format(dept.short),
                description = dept.label,
                icon = 'plus',
                onSelect = function()
                    local input = lib.inputDialog(('New %s desk'):format(dept.short), { { type = 'input', label = 'Label', default = dept.short .. ' ID desk', max = 64 } })
                    if input then action('add', { dept = key, label = input[1] }) end
                end,
            }
            for _, desk in ipairs(list) do
                if desk.dept == key then
                    options[#options + 1] = {
                        title = ('%s · %s'):format(dept.short, desk.label),
                        description = street(desk.coords) .. (desk.appearance and ' · custom outfit' or ''),
                        icon = 'camera',
                        arrow = true,
                        onSelect = function() deskMenu(desk) end,
                    }
                end
            end
        end
    end
    lib.registerContext({ id = 'rsvx_id_desks', title = 'ID issue desks', options = options })
    lib.showContext('rsvx_id_desks')
end

RegisterNetEvent('RSVX_EmergencyID:client:deskMenu', function(list)
    if GetInvokingResource() then return end
    openMenu(list or {})
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then despawnAll() end
end)
