Desks = { list = {} }

local ACE = 'command.iddesks'

local SCHEMA = [[
CREATE TABLE IF NOT EXISTS `rsvx_emergency_id_desks` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `department` VARCHAR(10) NOT NULL,
    `label` VARCHAR(64) NOT NULL,
    `x` FLOAT NOT NULL,
    `y` FLOAT NOT NULL,
    `z` FLOAT NOT NULL,
    `heading` FLOAT NOT NULL,
    `model` VARCHAR(64) NOT NULL,
    `appearance` LONGTEXT NULL,
    PRIMARY KEY (`id`)
)
]]

local function load()
    local rows = MySQL.query.await('SELECT * FROM rsvx_emergency_id_desks ORDER BY id')
    local list = {}
    for _, r in ipairs(rows or {}) do
        if Config.Departments[r.department] then
            list[#list + 1] = {
                id = r.id, dept = r.department, label = r.label,
                coords = vec4(r.x, r.y, r.z, r.heading),
                model = r.model, appearance = r.appearance,
            }
        end
    end
    Desks.list = list
end

function Desks.byId(id)
    for _, d in ipairs(Desks.list) do
        if d.id == id then return d end
    end
end

function Desks.broadcast(target)
    TriggerClientEvent('RSVX_EmergencyID:client:desks', target or -1, Desks.list)
end

MySQL.ready(function()
    MySQL.query.await(SCHEMA)
    if MySQL.scalar.await('SELECT COUNT(*) FROM rsvx_emergency_id_desks') == 0 then
        for _, d in ipairs(Config.IssueDesks or {}) do
            MySQL.insert.await('INSERT INTO rsvx_emergency_id_desks (department, label, x, y, z, heading, model) VALUES (?, ?, ?, ?, ?, ?, ?)',
                { d.dept, d.label, d.coords.x, d.coords.y, d.coords.z, d.coords.w, d.model })
        end
    end
    load()
    Desks.broadcast()
end)

lib.callback.register('RSVX_EmergencyID:desks:list', function()
    return Desks.list
end)

local function playerPos(src)
    local ped = GetPlayerPed(src)
    local c = GetEntityCoords(ped)
    return c, GetEntityHeading(ped)
end

local function cleanLabel(label, dept)
    label = type(label) == 'string' and label:gsub('[%c<>]', ''):sub(1, 64) or ''
    return label ~= '' and label or (Config.Departments[dept].short .. ' ID desk')
end

local function cleanAppearance(model, appearance)
    if type(model) ~= 'number' and type(model) ~= 'string' then return nil end
    if type(appearance) ~= 'table' then return nil end
    local encoded = json.encode(appearance)
    if #encoded > 60000 then return nil end
    return tostring(model):sub(1, 64), encoded
end

local actions = {
    add = function(src, data)
        local dept = Config.Departments[data.dept] and data.dept
        if not dept then return 'Unknown department.' end
        local c, h = playerPos(src)
        local model = Config.IssueDeskModels and Config.IssueDeskModels[dept] or 's_m_m_paramedic_01'
        MySQL.insert.await('INSERT INTO rsvx_emergency_id_desks (department, label, x, y, z, heading, model) VALUES (?, ?, ?, ?, ?, ?, ?)',
            { dept, cleanLabel(data.label, dept), c.x, c.y, c.z, h, model })
    end,
    move = function(src, data, desk)
        local c, h = playerPos(src)
        MySQL.update.await('UPDATE rsvx_emergency_id_desks SET x = ?, y = ?, z = ?, heading = ? WHERE id = ?', { c.x, c.y, c.z, h, desk.id })
    end,
    outfit = function(_, data, desk)
        local model, encoded = cleanAppearance(data.model, data.appearance)
        if not model then return 'That outfit could not be saved.' end
        MySQL.update.await('UPDATE rsvx_emergency_id_desks SET model = ?, appearance = ? WHERE id = ?', { model, encoded, desk.id })
    end,
    resetOutfit = function(_, _, desk)
        local model = Config.IssueDeskModels and Config.IssueDeskModels[desk.dept] or desk.model
        MySQL.update.await('UPDATE rsvx_emergency_id_desks SET model = ?, appearance = NULL WHERE id = ?', { model, desk.id })
    end,
    rename = function(_, data, desk)
        MySQL.update.await('UPDATE rsvx_emergency_id_desks SET label = ? WHERE id = ?', { cleanLabel(data.label, desk.dept), desk.id })
    end,
    delete = function(_, _, desk)
        MySQL.update.await('DELETE FROM rsvx_emergency_id_desks WHERE id = ?', { desk.id })
    end,
}

RegisterNetEvent('RSVX_EmergencyID:server:deskAction', function(action, data)
    local src = source
    if not IsPlayerAceAllowed(src, ACE) then return end
    local fn = actions[action]
    if not fn or type(data) ~= 'table' then return end
    local desk
    if action ~= 'add' then
        desk = Desks.byId(tonumber(data.id))
        if not desk then return Items.notify(src, 'That desk no longer exists.') end
    end
    local err = fn(src, data, desk)
    if err then return Items.notify(src, err) end
    load()
    Desks.broadcast()
    Items.notify(src, 'Desk updated.', 'success')
end)

lib.addCommand('iddesks', {
    help = 'Place and dress the ID issue desk peds',
    restricted = Config.AdminGroup,
}, function(src)
    if src == 0 then return print('[RSVX_EmergencyID] /iddesks is an in-game menu.') end
    TriggerClientEvent('RSVX_EmergencyID:client:deskMenu', src, Desks.list)
end)
