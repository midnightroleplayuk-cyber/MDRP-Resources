local open = {}
local hinted = 0

local function canInvestigate()
    return FR.Can('investigate')
end

local function nearest()
    local pos = GetEntityCoords(cache.ped)
    for _, inv in ipairs(open) do
        if #(pos - vec3(inv.coords.x, inv.coords.y, inv.coords.z)) < Config.Investigation.radius then return inv end
    end
end

local function menu(inv)
    local opts = {
        {
            title = 'Examine burn patterns here', icon = 'magnifying-glass',
            onSelect = function()
                local ok, secs = lib.callback.await('rsvx_fire:invest:examineBegin', false, inv.id)
                if not ok then return FR.Notify(secs or 'Unable', 'error') end
                if not FR.Progress('Examining fire damage', secs, { 'amb@medic@standing@kneel@base', 'base' }) then return end
                local done, msg, found = lib.callback.await('rsvx_fire:invest:examineDone', false, inv.id)
                if done then
                    FR.Notify(msg, found and 'success' or 'inform', 9000)
                    if found then inv.originFound = true end
                end
            end,
        },
        {
            title = 'Collect evidence at origin', icon = 'bag-shopping', disabled = not inv.originFound,
            description = 'Requires an evidence bag',
            onSelect = function()
                if not FR.Progress('Recovering evidence', 8, { 'amb@medic@standing@kneel@base', 'base' }) then return end
                local ok, what = lib.callback.await('rsvx_fire:invest:collect', false, inv.id)
                FR.Notify(ok and ('Evidence recovered: %s'):format(what) or what or 'Nothing recovered', ok and 'success' or 'error', 8000)
            end,
        },
        {
            title = 'Photograph the scene', icon = 'camera',
            onSelect = function()
                local input = lib.inputDialog('Photograph', { { type = 'input', label = 'Caption', required = true, max = 160 } })
                if not input then return end
                if not FR.Progress('Taking photographs', 4, { 'amb@world_human_paparazzi@male@base', 'base' }) then return end
                local ok, n = lib.callback.await('rsvx_fire:invest:photo', false, inv.id, input[1])
                FR.Notify(ok and ('Photograph %d logged.'):format(n) or n or 'Unable', ok and 'success' or 'error')
            end,
        },
        {
            title = 'Record a witness statement', icon = 'comment-dots',
            onSelect = function()
                local input = lib.inputDialog('Witness statement', {
                    { type = 'input', label = 'Witness name', required = true, max = 80 },
                    { type = 'textarea', label = 'Statement', required = true, max = 1500 },
                })
                if not input then return end
                local ok = lib.callback.await('rsvx_fire:invest:statement', false, inv.id, input[1], input[2])
                FR.Notify(ok and 'Statement recorded.' or 'Unable', ok and 'success' or 'error')
            end,
        },
        {
            title = 'Record findings', icon = 'pen-to-square',
            onSelect = function()
                local causes = {}
                for k, label in pairs(Config.Investigation.categories) do causes[#causes + 1] = { value = k, label = label } end
                local input = lib.inputDialog('Findings - ' .. inv.ref, {
                    { type = 'input', label = 'Ignition source', placeholder = 'e.g. Chip pan on hob', max = 120, default = inv.ignition },
                    { type = 'select', label = 'Cause', options = causes, default = inv.cause },
                    { type = 'textarea', label = 'Notes', max = 4000, default = inv.notes },
                })
                if not input then return end
                local ok, err = lib.callback.await('rsvx_fire:invest:update', false, inv.id, { ignition = input[1], cause = input[2], notes = input[3] })
                if ok then inv.ignition, inv.cause, inv.notes = input[1], input[2], input[3] end
                FR.Notify(ok and 'Findings saved.' or err or 'Unable', ok and 'success' or 'error')
            end,
        },
        {
            title = 'Close investigation', icon = 'folder-closed',
            onSelect = function()
                if lib.alertDialog({ header = 'Close investigation', content = 'Close ' .. inv.ref .. ' with the findings recorded?', cancel = true }) ~= 'confirm' then return end
                local ok, err = lib.callback.await('rsvx_fire:invest:update', false, inv.id, { close = true })
                FR.Notify(ok and 'Investigation closed.' or err or 'Unable', ok and 'success' or 'error')
            end,
        },
    }
    lib.registerContext({ id = 'rsvx_fire_invest', title = ('Investigation - %s'):format(inv.ref), options = opts })
    lib.showContext('rsvx_fire_invest')
end

RegisterCommand('fireinvestigate', function()
    if not canInvestigate() then return FR.Notify(L('no_permission'), 'error') end
    open = lib.callback.await('rsvx_fire:invest:list', false) or {}
    local inv = nearest()
    if not inv then return FR.Notify('You are not at an open fire investigation scene.', 'error') end
    menu(inv)
end, false)

CreateThread(function()
    while true do
        Wait(30000)
        if canInvestigate() then
            open = lib.callback.await('rsvx_fire:invest:list', false) or {}
            local inv = nearest()
            if inv and GetGameTimer() - hinted > 300000 then
                hinted = GetGameTimer()
                FR.Notify(('Fire investigation scene %s - use /fireinvestigate.'):format(inv.ref), 'inform', 8000)
            end
        end
    end
end)
