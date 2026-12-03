-- Locations placed in game (rsvx_map_icons), hidden blip types (rsvx_map_icons_hidden) and single
-- hidden blips (rsvx_map_icons_hidden_blips) are kept in SQL and sent to every client.
local saved = {}
local hidden = {}
local spots = {}

local function sync(target)
    local sprites = {}
    for sprite in pairs(hidden) do sprites[#sprites + 1] = sprite end
    TriggerClientEvent('rsvx_mapicons:client:sync', target, saved, sprites, spots)
end

local function load()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS rsvx_map_icons (
            id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
            icon VARCHAR(24) NOT NULL,
            label VARCHAR(60) NOT NULL,
            x DOUBLE NOT NULL, y DOUBLE NOT NULL, z DOUBLE NOT NULL,
            created_by VARCHAR(64) NULL,
            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            colour TINYINT UNSIGNED NULL
        )
    ]])
    -- tables made before 1.2.0 have no colour column
    if MySQL.scalar.await("SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'rsvx_map_icons' AND COLUMN_NAME = 'colour'") == 0 then
        MySQL.query.await('ALTER TABLE rsvx_map_icons ADD COLUMN colour TINYINT UNSIGNED NULL')
    end
    MySQL.query.await('CREATE TABLE IF NOT EXISTS rsvx_map_icons_hidden (sprite SMALLINT UNSIGNED NOT NULL PRIMARY KEY)')
    saved = MySQL.query.await('SELECT id, icon, label, x, y, z, colour FROM rsvx_map_icons ORDER BY id') or {}
    for _, row in ipairs(MySQL.query.await('SELECT sprite FROM rsvx_map_icons_hidden') or {}) do
        hidden[row.sprite] = true
    end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS rsvx_map_icons_hidden_blips (
            id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
            sprite SMALLINT UNSIGNED NOT NULL,
            x DOUBLE NOT NULL, y DOUBLE NOT NULL
        )
    ]])
    spots = MySQL.query.await('SELECT id, sprite, x, y FROM rsvx_map_icons_hidden_blips ORDER BY id') or {}
    sync(-1)
end

local function reply(src, text)
    if src == 0 then print('[RSVX_MapIcons] ' .. text) return end
    TriggerClientEvent('chat:addMessage', src, { args = { 'Map icons', text } })
end

local function iconList()
    local names = {}
    for name in pairs(Config.Icons) do names[#names + 1] = name end
    table.sort(names)
    return table.concat(names, ', ')
end

-- icon is a Config.Icons name or any blip sprite number; colour only applies to a sprite number
local function parseIcon(icon, label, colour)
    local sprite = (type(icon) == 'number' or type(icon) == 'string') and math.tointeger(tonumber(icon))
    if sprite then
        colour = type(colour) == 'number' and math.tointeger(colour) or 0
        if sprite < 0 or sprite > 65535 or colour < 0 or colour > 255 then sprite = nil end
        icon = sprite and tostring(sprite)
    else
        icon, colour = type(icon) == 'string' and icon:lower(), nil
        if not Config.Icons[icon] then icon = nil end
    end
    if not icon then return end
    if type(label) ~= 'string' or label == '' then label = sprite and ('Blip ' .. sprite) or Config.Icons[icon].label end
    return icon, label:sub(1, 60), colour
end

local function addIcon(src, icon, label, colour)
    icon, label, colour = parseIcon(icon, label, colour)
    if not icon then
        reply(src, 'Usage: /mapicon add <icon or blip number> [label]. Icons: ' .. iconList())
        return
    end
    local pos = GetEntityCoords(GetPlayerPed(src))
    MySQL.insert('INSERT INTO rsvx_map_icons (icon, label, x, y, z, created_by, colour) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { icon, label, pos.x, pos.y, pos.z, GetPlayerIdentifierByType(src, 'license'), colour }, function(id)
            if not id then reply(src, 'Could not save, check the server console.') return end
            saved[#saved + 1] = { id = id, icon = icon, label = label, x = pos.x, y = pos.y, z = pos.z, colour = colour }
            sync(-1)
            reply(src, ('Added %s "%s" (id %d).'):format(icon, label, id))
        end)
end

local function editIcon(src, id, icon, label, colour, move)
    id = type(id) == 'number' and math.tointeger(id)
    icon, label, colour = parseIcon(icon, label, colour)
    local row
    for i = 1, #saved do
        if saved[i].id == id then row = saved[i] end
    end
    if not icon or not row then reply(src, 'Could not save that icon.') return end
    local pos = move == true and GetEntityCoords(GetPlayerPed(src)) or row
    local x, y, z = pos.x, pos.y, pos.z
    MySQL.update('UPDATE rsvx_map_icons SET icon = ?, label = ?, colour = ?, x = ?, y = ?, z = ? WHERE id = ?',
        { icon, label, colour, x, y, z, id }, function(affected)
            if not affected then reply(src, 'Could not save, check the server console.') return end
            row.icon, row.label, row.colour, row.x, row.y, row.z = icon, label, colour, x, y, z
            sync(-1)
            reply(src, ('Updated "%s" (id %d).'):format(label, id))
        end)
end

local function removeIcon(src, id)
    id = tonumber(id)
    if not id then reply(src, 'Usage: /mapicon remove <id>') return end
    MySQL.update('DELETE FROM rsvx_map_icons WHERE id = ?', { id }, function(affected)
        if not affected or affected == 0 then reply(src, 'No saved icon with id ' .. id .. '.') return end
        for i = #saved, 1, -1 do
            if saved[i].id == id then table.remove(saved, i) end
        end
        sync(-1)
        reply(src, 'Removed icon ' .. id .. '.')
    end)
end

local function setHidden(_, sprite, state)
    sprite = type(sprite) == 'number' and math.tointeger(sprite)
    if not sprite or sprite < 0 or sprite > 65535 then return end
    if state == true then
        hidden[sprite] = true
        MySQL.insert('INSERT IGNORE INTO rsvx_map_icons_hidden (sprite) VALUES (?)', { sprite })
    else
        hidden[sprite] = nil
        MySQL.update('DELETE FROM rsvx_map_icons_hidden WHERE sprite = ?', { sprite })
    end
    sync(-1)
end

local function hideBlip(_, sprite, x, y)
    sprite = type(sprite) == 'number' and math.tointeger(sprite)
    if not sprite or sprite < 0 or sprite > 65535 or type(x) ~= 'number' or type(y) ~= 'number' then return end
    if not (math.abs(x) < 20000 and math.abs(y) < 20000) then return end -- also rejects NaN
    MySQL.insert('INSERT INTO rsvx_map_icons_hidden_blips (sprite, x, y) VALUES (?, ?, ?)', { sprite, x, y }, function(id)
        if not id then return end
        spots[#spots + 1] = { id = id, sprite = sprite, x = x, y = y }
        sync(-1)
    end)
end

local function showBlip(_, id)
    id = type(id) == 'number' and math.tointeger(id)
    if not id then return end
    MySQL.update('DELETE FROM rsvx_map_icons_hidden_blips WHERE id = ?', { id }, function()
        for i = #spots, 1, -1 do
            if spots[i].id == id then table.remove(spots, i) end
        end
        sync(-1)
    end)
end

-- The menu sends these, and any client can fire a net event, so each one checks the ace again.
local function admin(fn)
    return function(...)
        local src = source
        if IsPlayerAceAllowed(src, Config.AdminAce) then fn(src, ...) end
    end
end

RegisterNetEvent('rsvx_mapicons:server:add', admin(addIcon))
RegisterNetEvent('rsvx_mapicons:server:edit', admin(editIcon))
RegisterNetEvent('rsvx_mapicons:server:remove', admin(removeIcon))
RegisterNetEvent('rsvx_mapicons:server:setHidden', admin(setHidden))
RegisterNetEvent('rsvx_mapicons:server:hideBlip', admin(hideBlip))
RegisterNetEvent('rsvx_mapicons:server:showBlip', admin(showBlip))

RegisterNetEvent('rsvx_mapicons:server:request', function()
    sync(source)
end)

-- /mapicon                         opens the menu
-- /mapicon add <icon or blip number> [label...]   places an icon where you stand
-- /mapicon list                    shows saved icons with their ids
-- /mapicon remove <id>             deletes a saved icon
RegisterCommand('mapicon', function(src, args)
    if src ~= 0 and not IsPlayerAceAllowed(src, Config.AdminAce) then
        reply(src, 'You do not have permission to do that.')
        return
    end
    local action = args[1]

    if not action and src ~= 0 then
        TriggerClientEvent('rsvx_mapicons:client:open', src)

    elseif action == 'add' then
        if src == 0 then reply(src, 'Run this in game.') return end
        addIcon(src, args[2], table.concat(args, ' ', 3))

    elseif action == 'remove' then
        removeIcon(src, args[2])

    elseif action == 'list' then
        if #saved == 0 then reply(src, 'No icons placed in game yet.') return end
        for i = 1, #saved do
            local l = saved[i]
            reply(src, ('#%d %s "%s" at %.1f, %.1f'):format(l.id, l.icon, l.label, l.x, l.y))
        end

    else
        reply(src, 'Usage: /mapicon add <icon or blip number> [label] | list | remove <id>')
    end
end, false)

MySQL.ready(load)
