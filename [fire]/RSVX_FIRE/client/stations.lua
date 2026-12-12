local savedAppearance = nil

local function appearance()
    local res = Config.Resources.appearance
    return res and GetResourceState(res) == 'started' and res or nil
end

local function applyComponents(list)
    local ped = cache.ped
    for _, c in ipairs(list) do
        if c.prop then
            if c.drawable < 0 then ClearPedProp(ped, c.prop) else SetPedPropIndex(ped, c.prop, c.drawable, c.texture, true) end
        else
            SetPedComponentVariation(ped, c.component, c.drawable, c.texture, 0)
        end
    end
end

local function uniformMenu(stationId)
    local opts = {}
    for key, u in pairs(Config.Uniforms) do
        local locked = (FR.data.grade or 0) < u.minGrade or not FR.HasQual(u.qualification)
        opts[#opts + 1] = {
            title = u.label, icon = locked and 'lock' or 'shirt', disabled = locked,
            onSelect = function()
                local ok, comps = lib.callback.await('rsvx_fire:uniform:set', false, stationId, key)
                if not ok then return FR.Notify(comps or 'Unavailable', 'error') end
                local res = appearance()
                if not savedAppearance then
                    savedAppearance = res and exports[res]:getPedAppearance(cache.ped) or true
                end
                if not FR.Progress('Changing', 4, { 'clothingtie', 'try_tie_positive_a' }) then return end
                applyComponents(comps)
                FR.uniform, FR.ppe = key, u.ppe == true
            end,
        }
    end
    table.sort(opts, function(a, b) return a.title < b.title end)
    opts[#opts + 1] = {
        title = 'Personal clothing', icon = 'user',
        onSelect = function()
            lib.callback.await('rsvx_fire:uniform:set', false, stationId, 'civilian')
            if not FR.Progress('Changing', 4, { 'clothingtie', 'try_tie_positive_a' }) then return end
            local res = appearance()
            if res and type(savedAppearance) == 'table' then
                exports[res]:setPedAppearance(cache.ped, savedAppearance)
            elseif GetResourceState('illenium-appearance') ~= 'started' then
                TriggerServerEvent('qb-clothes:loadPlayerSkin')
            end
            savedAppearance, FR.uniform, FR.ppe = nil, nil, false
        end,
    }
    lib.registerContext({ id = 'rsvx_fire_uniform', title = 'Uniform locker', options = opts })
    lib.showContext('rsvx_fire_uniform')
end

local function lockerMenu(stationId)
    local opts = {}
    for _, e in ipairs(Config.Locker) do
        local locked = (FR.data.grade or 0) < e.minGrade or not FR.HasQual(e.qualification)
        opts[#opts + 1] = {
            title = Config.ItemLabels[e.item] or e.item, icon = locked and 'lock' or 'box', disabled = locked,
            description = e.qualification and Config.Qualifications.list[e.qualification].label or nil,
            onSelect = function()
                local ok, err = lib.callback.await('rsvx_fire:locker:issue', false, stationId, e.item)
                FR.Notify(ok and ('Issued: %s'):format(Config.ItemLabels[e.item] or e.item) or err or 'Unable', ok and 'success' or 'error')
            end,
        }
    end
    opts[#opts + 1] = {
        title = 'Return all fire service equipment', icon = 'rotate-left',
        onSelect = function()
            local ok, n = lib.callback.await('rsvx_fire:locker:return', false, stationId)
            if ok then FR.Notify(('Returned %d items.'):format(n), 'success') end
        end,
    }
    opts[#opts + 1] = {
        title = 'Carry out equipment inspection', icon = 'clipboard-check', disabled = not FR.Can('station.inspect'),
        onSelect = function()
            local ok, secs = lib.callback.await('rsvx_fire:station:inspectBegin', false, stationId)
            if not ok then return FR.Notify(secs or 'Unable', 'error') end
            if not FR.Progress('Inspecting equipment', secs, { 'amb@world_human_clipboard@male@idle_a', 'idle_c' }) then return end
            local input = lib.inputDialog('Inspection result', {
                { type = 'select', label = 'Result', options = { { value = 'pass', label = 'Pass' }, { value = 'defect', label = 'Defect found' } }, required = true },
                { type = 'input', label = 'Notes' },
            })
            local done = lib.callback.await('rsvx_fire:station:inspectDone', false, stationId, input and input[1] or 'pass', input and input[2])
            FR.Notify(done and 'Inspection recorded.' or 'Inspection not recorded.', done and 'success' or 'error')
        end,
    }
    lib.registerContext({ id = 'rsvx_fire_locker', title = 'Equipment locker', options = opts })
    lib.showContext('rsvx_fire_locker')
end

local function noticeMenu(stationId)
    local notices = lib.callback.await('rsvx_fire:station:notices', false, stationId) or {}
    local opts = {}
    if FR.Can('station.notice') then
        opts[#opts + 1] = {
            title = 'Post a notice', icon = 'thumbtack',
            onSelect = function()
                local input = lib.inputDialog('New notice', { { type = 'textarea', label = 'Message', required = true, max = 600 } })
                if not input then return end
                local ok, err = lib.callback.await('rsvx_fire:station:post', false, stationId, input[1])
                FR.Notify(ok and 'Notice posted.' or err or 'Unable', ok and 'success' or 'error')
            end,
        }
    end
    for _, n in ipairs(notices) do
        opts[#opts + 1] = {
            title = n.author, description = n.message, icon = 'note-sticky', metadata = { { label = 'Posted', value = tostring(n.created_at) } },
            onSelect = FR.Can('station.manage') and function()
                if lib.alertDialog({ header = 'Remove notice?', content = n.message, cancel = true }) == 'confirm' then
                    lib.callback.await('rsvx_fire:station:deleteNotice', false, n.id)
                end
            end or nil,
        }
    end
    if #opts == 0 then opts[1] = { title = 'No notices', disabled = true } end
    lib.registerContext({ id = 'rsvx_fire_notices', title = 'Station noticeboard', options = opts })
    lib.showContext('rsvx_fire_notices')
end

local function trainingMenu()
    local quals = {}
    for k, q in pairs(Config.Qualifications.list) do
        if Config.Training.assessments[k] then quals[#quals + 1] = { value = k, label = q.label } end
    end
    table.sort(quals, function(a, b) return a.label < b.label end)
    local input = lib.inputDialog('Start training assessment', {
        { type = 'number', label = 'Trainee server ID', required = true },
        { type = 'select', label = 'Qualification', options = quals, required = true },
    })
    if not input then return end
    local ok, err = lib.callback.await('rsvx_fire:training:start', false, input[1], input[2])
    FR.Notify(ok and 'Assessment sent to the trainee.' or err or 'Unable', ok and 'success' or 'error')
end

local built = { blips = {}, zones = {} }

local function buildStations()
    for _, b in ipairs(built.blips) do RemoveBlip(b) end
    for _, z in ipairs(built.zones) do exports.ox_target:removeZone(z) end
    built = { blips = {}, zones = {} }
    for id, st in pairs(Config.Stations) do
        local b = AddBlipForCoord(st.blip.coords.x, st.blip.coords.y, st.blip.coords.z)
        SetBlipSprite(b, st.blip.sprite)
        SetBlipColour(b, st.blip.colour)
        SetBlipScale(b, st.blip.scale)
        SetBlipAsShortRange(b, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(st.label)
        EndTextCommandSetBlipName(b)
        built.blips[#built.blips + 1] = b

        local function zone(coords, options)
            built.zones[#built.zones + 1] = exports.ox_target:addSphereZone({ coords = coords, radius = 1.2, debug = Config.Debug, options = options })
        end
        local function isFire() return FR.data.fire == true end

        zone(st.duty, { {
            name = 'rsvx_fire_duty', icon = 'fa-solid fa-clock', label = 'Clock in / clock out', canInteract = isFire,
            onSelect = function()
                local ok, err = lib.callback.await('rsvx_fire:duty:toggle', false, id)
                if not ok and err then FR.Notify(err, 'error') end
            end,
        } })
        zone(st.equipment, { { name = 'rsvx_fire_locker', icon = 'fa-solid fa-toolbox', label = 'Equipment locker', canInteract = function() return FR.onDuty end, onSelect = function() lockerMenu(id) end } })
        zone(st.uniform, { { name = 'rsvx_fire_uniform', icon = 'fa-solid fa-shirt', label = 'Uniform locker', canInteract = isFire, onSelect = function() uniformMenu(id) end } })
        zone(st.baService, { {
            name = 'rsvx_fire_baservice', icon = 'fa-solid fa-lungs', label = 'Service BA sets and extinguishers', canInteract = function() return FR.Can('station.maintain') end,
            onSelect = function()
                if not FR.Progress('Servicing equipment', 10, { 'mini@repair', 'fixing_a_ped' }) then return end
                local ok, n = lib.callback.await('rsvx_fire:ba:service', false, id)
                FR.Notify(ok and ('Serviced %d items.'):format(n) or n or 'Unable', ok and 'success' or 'error')
            end,
        } })
        zone(st.training, { {
            name = 'rsvx_fire_training', icon = 'fa-solid fa-graduation-cap', label = 'Training room: start assessment', canInteract = function() return FR.Can('qualification.assess') end,
            onSelect = trainingMenu,
        } })
        zone(st.noticeboard, { { name = 'rsvx_fire_notices', icon = 'fa-solid fa-thumbtack', label = 'Station noticeboard', canInteract = isFire, onSelect = function() noticeMenu(id) end } })
        zone(st.garage.menu, { { name = 'rsvx_fire_garage', icon = 'fa-solid fa-truck-front', label = 'Appliance bay', canInteract = function() return FR.onDuty end, onSelect = function() FR.OpenGarage(id) end } })
    end
end

local function applyStations(plain)
    if plain then Config.Stations = Utils.FromPlain(plain) end
    buildStations()
end

AddStateBagChangeHandler('rsvxFireStations', 'global', function(_, _, value)
    applyStations(value)
end)

CreateThread(function()
    applyStations(GlobalState.rsvxFireStations)
end)

AddEventHandler('rsvx_fire:client:offDuty', function()
    FR.uniform, FR.ppe = nil, false
end)
