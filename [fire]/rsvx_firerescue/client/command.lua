-- Incident command and BA entry control, as menus (dispatch and the MDT are Vinewood Dispatch).
local requests = { 'Additional pump', 'Aerial appliance', 'Heavy rescue unit', 'Hazmat unit', 'Incident command unit', 'Water tender', 'police', 'ambulance', 'Utility company' }

local function call(action, data)
    local res, err = lib.callback.await('rsvx_fire:mdt', false, action, data)
    if not res and err then FR.Notify(err, 'error') end
    return res
end

local function op(id, name, extra, done)
    local data = { id = id, op = name }
    for k, v in pairs(extra or {}) do data[k] = v end
    if call('command', data) and done then FR.Notify(done, 'success') end
end

function FR.BoardMenu(id)
    local inc = call('incident', { id = id })
    if not inc then return end
    local opts = {}
    for _, e in ipairs(inc.ba.entries) do
        local state = e.exited and 'Withdrawn' or e.distress and 'DISTRESS' or e.overdue and 'OVERDUE' or 'Committed'
        opts[#opts + 1] = {
            title = ('%s (%s)'):format(e.name, e.serial or '-'),
            description = ('%s - %d bar - in %s - whistle %s'):format(state, e.pressure or 0, os.date('%H:%M', e.entered), os.date('%H:%M', e.whistle)),
            icon = e.exited and 'check' or (e.distress or e.overdue) and 'triangle-exclamation' or 'lungs',
            iconColor = (e.distress or e.overdue) and '#de020f' or nil,
        }
    end
    if #opts == 0 then opts[1] = { title = 'No BA crews committed', disabled = true } end
    lib.registerContext({ id = 'rsvx_fire_board', title = ('Entry control - %s'):format(inc.ref), options = opts })
    lib.showContext('rsvx_fire_board')
end

function FR.CommandMenu(id)
    local inc = call('incident', { id = id })
    if not inc then return end
    local opts = {
        { title = inc.label, description = ('%s - %s - IC: %s'):format(inc.ref, inc.street or '', inc.commander or 'none'), icon = 'circle-info', disabled = true },
        { title = 'Take command', icon = 'user-shield', disabled = inc.commander ~= nil and inc.commanderId == FR.data.citizenid,
            onSelect = function() op(id, 'setCommander', { citizenid = FR.data.citizenid }, 'You are the incident commander.') end },
        { title = 'Request resources', icon = 'truck-medical', onSelect = function()
            local opts2 = {}
            for i, r in ipairs(requests) do opts2[i] = { value = r, label = r } end
            local input = lib.inputDialog('Request resources', {
                { type = 'select', label = 'Resource', options = opts2, required = true },
                { type = 'input', label = 'Note', max = 200 },
            })
            if input then op(id, 'request', { kind = input[1], note = input[2] }, 'Request sent.') end
        end },
        { title = 'Record tactical decision', icon = 'pen', onSelect = function()
            local input = lib.inputDialog('Tactical decision', { { type = 'textarea', label = 'Decision', required = true, max = 400 } })
            if input then op(id, 'decision', { text = input[1] }, 'Decision logged.') end
        end },
        { title = 'Record a hazard', icon = 'triangle-exclamation', onSelect = function()
            local input = lib.inputDialog('Hazard', { { type = 'input', label = 'Hazard', required = true, max = 80 } })
            if input then op(id, 'addHazard', { label = input[1] }, 'Hazard recorded.') end
        end },
    }
    for _, h in ipairs(inc.hazards or {}) do
        if not h.cleared then
            opts[#opts + 1] = { title = 'Hazard controlled: ' .. h.label, icon = 'check', onSelect = function() op(id, 'clearHazard', { hid = h.id }, 'Hazard marked controlled.') end }
        end
    end
    opts[#opts + 1] = { title = 'BA entry control board', icon = 'clipboard-list', onSelect = function() FR.BoardMenu(id) end }
    opts[#opts + 1] = { title = 'Evacuate - all BA crews withdraw', icon = 'person-running', onSelect = function()
        if lib.alertDialog({ header = 'Evacuate', content = 'Sound the evacuation signal for all BA crews?', cancel = true }) == 'confirm' then op(id, 'evacuate', nil, 'Evacuation signal sent.') end
    end }
    opts[#opts + 1] = { title = 'Incident under control', icon = 'flag', disabled = inc.status == 'under_control', onSelect = function() op(id, 'underControl', nil, 'Incident under control.') end }
    opts[#opts + 1] = { title = 'Close incident (stop message)', icon = 'circle-stop', onSelect = function()
        if lib.alertDialog({ header = 'Close incident', content = 'Send the stop message and close ' .. inc.ref .. '? Crews are paid on close.', cancel = true }) == 'confirm' then op(id, 'close', nil, 'Incident closed.') end
    end }
    opts[#opts + 1] = { title = 'Cancel incident (no action)', icon = 'ban', onSelect = function()
        if lib.alertDialog({ header = 'Cancel incident', content = 'Cancel ' .. inc.ref .. '? Nobody is paid.', cancel = true }) == 'confirm' then op(id, 'cancel', nil, 'Incident cancelled.') end
    end }
    lib.registerContext({ id = 'rsvx_fire_command', title = 'Incident command', options = opts })
    lib.showContext('rsvx_fire_command')
end

-- F6 (was the MDT): command menu for the incident you are attached to, else the nearest one.
lib.addKeybind({
    name = 'rsvx_fire_command',
    description = 'Fire & Rescue: incident command',
    defaultKey = Config.Keys.mdt,
    onPressed = function()
        if not FR.onDuty then return end
        local id = FR.attached
        if not id then
            local bd
            for _, inc in ipairs(FR.incidents or {}) do
                local d = #(GetEntityCoords(cache.ped) - vec3(inc.coords.x, inc.coords.y, inc.coords.z))
                if not bd or d < bd then id, bd = inc.id, d end
            end
        end
        if not id then return FR.Notify('No active incidents.', 'error') end
        FR.CommandMenu(id)
    end,
})
