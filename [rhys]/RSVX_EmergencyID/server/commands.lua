local deptHelp = 'mpd | mhs | mfr'

local function target(src, id)
    if not id or not GetPlayerName(id) or not Identity.getPlayer(id) then
        Items.notify(src, 'Player not found or not loaded.')
        return nil
    end
    return id
end

local function dept(src, key)
    key = key and key:lower()
    if not Config.Departments[key] then
        Items.notify(src, 'Unknown department. Use ' .. deptHelp .. '.')
        return nil
    end
    return key
end

local function adminName(src)
    return src == 0 and 'console' or (GetPlayerName(src) or tostring(src))
end

lib.addCommand('issueid', {
    help = 'Issue an emergency services identification card',
    params = {
        { name = 'id', type = 'playerId', help = 'Player server ID' },
        { name = 'dept', type = 'string', help = deptHelp },
        { name = 'collar', type = 'string', help = 'Collar number (required for police)', optional = true },
    },
    restricted = Config.AdminGroup,
}, function(src, args)
    local t, d = target(src, args.id), dept(src, args.dept)
    if not t or not d then return end
    local ok, msg = Items.issue(t, d, adminName(src), args.collar)
    Items.notify(src, msg, ok and 'success' or 'error')
end)

lib.addCommand('revokeid', {
    help = 'Revoke an emergency services identification card',
    params = {
        { name = 'id', type = 'playerId', help = 'Player server ID' },
        { name = 'dept', type = 'string', help = deptHelp },
    },
    restricted = Config.AdminGroup,
}, function(src, args)
    local t, d = target(src, args.id), dept(src, args.dept)
    if not t or not d then return end
    local ok = Items.revoke(t, d)
    Items.notify(src, ok and 'Identification revoked.' or 'No card on record.', ok and 'success' or 'error')
end)

lib.addCommand('refreshid', {
    help = 'Refresh a player\'s identification data (optionally renew expiry)',
    params = {
        { name = 'id', type = 'playerId', help = 'Player server ID' },
        { name = 'renew', type = 'string', help = 'renew <dept> to extend expiry', optional = true },
        { name = 'dept', type = 'string', optional = true },
    },
    restricted = Config.AdminGroup,
}, function(src, args)
    local t = target(src, args.id)
    if not t then return end
    if args.renew == 'renew' then
        local d = dept(src, args.dept)
        if not d then return end
        DB.renew(Identity.citizenId(t), d)
    end
    Items.refresh(t)
    Items.notify(src, 'Identification data refreshed.', 'success')
end)

lib.addCommand('setidinfo', {
    help = 'Set station, specialisation or photo URL on a card (blank clears)',
    params = {
        { name = 'id', type = 'playerId', help = 'Player server ID' },
        { name = 'dept', type = 'string', help = deptHelp },
        { name = 'field', type = 'string', help = 'station | specialisation | photo | collar' },
        { name = 'value', type = 'longString', help = 'Value', optional = true },
    },
    restricted = Config.AdminGroup,
}, function(src, args)
    local t, d = target(src, args.id), dept(src, args.dept)
    if not t or not d then return end
    local value = args.value or ''
    if args.field == 'photo' and value ~= '' and not value:match('^https://') then
        return Items.notify(src, 'Photo must be an https:// URL.')
    end
    if args.field == 'collar' and value ~= '' then
        value = Utils.validCollar(value)
        if not value then return Items.notify(src, 'Collar number must be 1-6 digits.') end
        if DB.collarTaken(d, value, Identity.citizenId(t)) then return Items.notify(src, 'That collar number is already in use.') end
    end
    if args.field == 'photo' then DB.setPhotoData(Identity.citizenId(t), d, nil) end
    local ok = DB.setField(Identity.citizenId(t), d, args.field, value:sub(1, 255))
    if ok then Items.refresh(t) end
    Items.notify(src, ok and 'Card updated.' or 'No card on record or unknown field.', ok and 'success' or 'error')
end)

lib.addCommand('inspectid', {
    help = 'Inspect a player\'s identification details',
    params = {
        { name = 'id', type = 'playerId', help = 'Player server ID' },
        { name = 'dept', type = 'string', help = deptHelp },
    },
    restricted = Config.AdminGroup,
}, function(src, args)
    local t, d = target(src, args.id), dept(src, args.dept)
    if not t or not d then return end
    local cid = Identity.citizenId(t)
    local record = DB.get(cid, d)
    local payload, reason = Identity.build(t, d)
    local lines = {
        ('**%s** · %s'):format(GetPlayerName(t), cid),
        record and ('Card %s · %s · issued %s · expires %s'):format(record.card_number, record.status, record.issued_fmt, record.expires_fmt or 'never') or 'No card on record',
        payload and ('%s %s %s · badge %s · %s'):format(payload.rank, payload.firstName, payload.lastName, payload.badge or '-', payload.status) or ('Cannot present: ' .. (reason or '?')),
        ('Station: %s · Specialisation: %s'):format(record and record.station or '-', record and record.specialisation or '-'),
        ('Cards held: %d'):format(#Items.findOwned(t, d, cid)),
    }
    if src == 0 then return print(table.concat(lines, '\n')) end
    TriggerClientEvent('RSVX_EmergencyID:client:inspect', src, table.concat(lines, '  \n'))
end)

exports('IssueCard', function(src, deptKey, issuedBy, collar) return Items.issue(src, deptKey, issuedBy or GetInvokingResource(), collar) end)
exports('RevokeCard', function(src, deptKey) return Items.revoke(src, deptKey) end)
exports('RefreshCard', function(src) return Items.refresh(src) end)
