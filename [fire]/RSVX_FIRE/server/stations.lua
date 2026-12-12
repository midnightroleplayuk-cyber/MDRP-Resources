Stations = {}

function Stations.Log(stationId, kind, limit)
    return MySQL.query.await('SELECT id, station, kind, author, message, created_at FROM rsvx_fire_station_log WHERE (? IS NULL OR station = ?) AND kind = ? ORDER BY id DESC LIMIT ?',
        { stationId, stationId, kind, limit or 30 }) or {}
end

lib.callback.register('rsvx_fire:station:notices', function(src, stationId)
    if not Perm.Info(src) or not Config.Stations[stationId] then return {} end
    return Stations.Log(stationId, 'notice', 20)
end)

lib.callback.register('rsvx_fire:station:post', function(src, stationId, text)
    local ok, d = Perm.Require(src, 'station.notice')
    text = Security.Str(text, 600)
    if not ok or not text or not Config.Stations[stationId] then return false end
    if not Security.Rate(src, 'notice', 10000) then return false, L('slow_down') end
    MySQL.insert.await('INSERT INTO rsvx_fire_station_log (station, kind, author, message) VALUES (?, ?, ?, ?)', { stationId, 'notice', d.name, text })
    return true
end)

lib.callback.register('rsvx_fire:station:deleteNotice', function(src, id)
    local ok, d = Perm.Require(src, 'station.manage')
    if not ok then return false end
    MySQL.update.await("DELETE FROM rsvx_fire_station_log WHERE id = ? AND kind = 'notice'", { tonumber(id) })
    DB.Audit(d.name, 'notice_delete', id)
    return true
end)

lib.callback.register('rsvx_fire:station:inspectBegin', function(src, stationId)
    if not Perm.Require(src, 'station.inspect') then return false end
    if not FR_NearStationPoint(src, stationId, 'equipment', 4.0) then return false, L('too_far') end
    Security.Begin(src, 'inspect:' .. stationId, 12)
    return true, 12
end)

lib.callback.register('rsvx_fire:station:inspectDone', function(src, stationId, result, note)
    if not Security.Complete(src, 'inspect:' .. stationId) then return false end
    local d = Framework.GetData(src)
    result = result == 'defect' and 'DEFECT' or 'Pass'
    note = Security.Str(note, 300) or ''
    MySQL.insert.await('INSERT INTO rsvx_fire_station_log (station, kind, author, message) VALUES (?, ?, ?, ?)',
        { stationId, 'inspection', d.name, ('Equipment inspection: %s%s'):format(result, note ~= '' and (' - ' .. note) or '') })
    return true
end)
