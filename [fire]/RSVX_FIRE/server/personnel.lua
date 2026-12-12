Personnel = { status = {}, station = {}, dutyStart = {} }

local rows = {}

function Personnel.Get(cid)
    if rows[cid] then return rows[cid] end
    local r = MySQL.single.await('SELECT * FROM rsvx_fire_personnel WHERE citizenid = ?', { cid })
    rows[cid] = r
    return r
end

local function nextCallsign()
    local n = (MySQL.scalar.await('SELECT COUNT(*) FROM rsvx_fire_personnel') or 0) + 1
    local cs = Config.CallsignFormat:format(n)
    while MySQL.scalar.await('SELECT 1 FROM rsvx_fire_personnel WHERE callsign = ?', { cs }) do
        n = n + 1
        cs = Config.CallsignFormat:format(n)
    end
    return cs
end

function Personnel.Ensure(d)
    local r = Personnel.Get(d.citizenid)
    if not r then
        MySQL.insert.await('INSERT INTO rsvx_fire_personnel (citizenid, name, department, callsign, grade) VALUES (?, ?, ?, ?, ?)', { d.citizenid, d.name, d.job, nextCallsign(), d.grade })
        for _, q in ipairs(Config.Qualifications.starter) do Quals.Grant(d.citizenid, q, 'Induction') end
        rows[d.citizenid] = nil
        r = Personnel.Get(d.citizenid)
    elseif r.name ~= d.name or r.grade ~= d.grade or r.department ~= d.job then
        MySQL.update.await('UPDATE rsvx_fire_personnel SET name = ?, grade = ?, department = ? WHERE citizenid = ?', { d.name, d.grade, d.job, d.citizenid })
        r.name, r.grade, r.department = d.name, d.grade, d.job
    end
    return r
end

function Personnel.Callsign(cid)
    local r = Personnel.Get(cid)
    return r and r.callsign or '----'
end

function Personnel.SetStatus(src, status)
    if not Config.Dispatch.statuses[status] then return false end
    local d = Perm.Info(src)
    if not d then return false end
    Personnel.status[src] = status
    MySQL.update('UPDATE rsvx_fire_personnel SET status = ? WHERE citizenid = ?', { status, d.citizenid })
    TriggerEvent('rsvx_fire:server:statusChanged', src, status)
    return true
end

function Personnel.Online()
    local out = {}
    for _, src in ipairs(Perm.OnDutyPlayers()) do
        local d = Framework.GetData(src)
        if d then
            out[#out + 1] = {
                source = src, citizenid = d.citizenid, name = d.name, grade = d.grade, rank = Config.Grades[d.grade] or d.gradeName,
                callsign = Personnel.Callsign(d.citizenid), status = Personnel.status[src] or 'available', station = Personnel.station[src],
            }
        end
    end
    return out
end

function Personnel.Roster()
    local online = {}
    for src, p in pairs(Framework.GetPlayers()) do
        online[p.PlayerData.citizenid] = { source = tonumber(src), onduty = p.PlayerData.job.onduty }
    end
    local list = MySQL.query.await('SELECT citizenid, name, department, callsign, station, grade, status, joined, last_duty, duty_minutes FROM rsvx_fire_personnel ORDER BY grade DESC, name ASC') or {}
    local qrows = MySQL.query.await('SELECT citizenid, qualification FROM rsvx_fire_qualifications') or {}
    local qmap = {}
    for _, q in ipairs(qrows) do
        qmap[q.citizenid] = qmap[q.citizenid] or {}
        table.insert(qmap[q.citizenid], q.qualification)
    end
    for _, r in ipairs(list) do
        local o = online[r.citizenid]
        r.rank = Config.Grades[r.grade] or tostring(r.grade)
        r.online = o ~= nil
        r.onduty = o and o.onduty or false
        r.source = o and o.source or nil
        r.status = (o and o.onduty) and (Personnel.status[o.source] or 'available') or 'unavailable'
        r.qualifications = qmap[r.citizenid] or {}
    end
    return list
end

function Personnel.BeginDuty(src, d, stationId)
    Personnel.Ensure(d)
    Personnel.station[src] = stationId
    Personnel.dutyStart[src] = os.time()
    Personnel.status[src] = 'available'
    MySQL.update('UPDATE rsvx_fire_personnel SET station = ?, status = ?, last_duty = NOW() WHERE citizenid = ?', { stationId, 'available', d.citizenid })
end

function Personnel.EndDuty(src, cid)
    local started = Personnel.dutyStart[src]
    if started and cid then
        MySQL.update('UPDATE rsvx_fire_personnel SET duty_minutes = duty_minutes + ?, status = ? WHERE citizenid = ?', { math.floor((os.time() - started) / 60), 'unavailable', cid })
    end
    Personnel.dutyStart[src] = nil
    Personnel.status[src] = nil
    Personnel.station[src] = nil
end

local function canManage(actor, targetGrade, newGrade)
    if actor.grade >= 7 then return true end
    return targetGrade < actor.grade and (newGrade == nil or newGrade < actor.grade)
end

function Personnel.Hire(src, target, grade)
    local ok, d = Perm.Require(src, 'personnel.manage')
    if not ok then return false end
    grade = Security.Num(grade, 0, 7) or 0
    target = tonumber(target)
    local t = target and Framework.GetData(target)
    if not t then return false, 'Player not found.' end
    if not canManage(d, -1, grade) then return false, L('no_permission') end
    Framework.SetJob(t.citizenid, d.job, grade)
    t.job, t.grade = d.job, grade
    Personnel.Ensure(t)
    DB.Audit(d.name, 'personnel_hire', { target = t.name, citizenid = t.citizenid, grade = grade })
    return true
end

function Personnel.SetGrade(src, cid, grade)
    local ok, d = Perm.Require(src, 'personnel.manage')
    local r = ok and Personnel.Get(cid)
    grade = Security.Num(grade, 0, 7)
    if not r or not grade then return false end
    if cid == d.citizenid or not canManage(d, r.grade, grade) then return false, L('no_permission') end
    if not Framework.SetJob(cid, r.department, grade) then return false, 'Player must be online to change grade on this framework.' end
    MySQL.update.await('UPDATE rsvx_fire_personnel SET grade = ? WHERE citizenid = ?', { grade, cid })
    r.grade = grade
    DB.Audit(d.name, 'personnel_grade', { target = r.name, citizenid = cid, grade = grade })
    return true
end

function Personnel.Dismiss(src, cid)
    local ok, d = Perm.Require(src, 'personnel.manage')
    local r = ok and Personnel.Get(cid)
    if not r or cid == d.citizenid or not canManage(d, r.grade) then return false, L('no_permission') end
    if not Framework.RemoveJob(cid, r.department) then return false, 'Player must be online on this framework.' end
    MySQL.update.await('DELETE FROM rsvx_fire_personnel WHERE citizenid = ?', { cid })
    MySQL.update.await('DELETE FROM rsvx_fire_qualifications WHERE citizenid = ?', { cid })
    rows[cid] = nil
    Quals.Forget(cid)
    DB.Audit(d.name, 'personnel_dismiss', { target = r.name, citizenid = cid })
    return true
end

function Personnel.SetCallsign(src, cid, callsign)
    local ok, d = Perm.Require(src, 'personnel.callsign')
    callsign = Security.Str(callsign, 12)
    local r = ok and callsign and Personnel.Get(cid)
    if not r then return false end
    if MySQL.scalar.await('SELECT 1 FROM rsvx_fire_personnel WHERE callsign = ? AND citizenid <> ?', { callsign, cid }) then return false, 'Callsign already in use.' end
    MySQL.update.await('UPDATE rsvx_fire_personnel SET callsign = ? WHERE citizenid = ?', { callsign, cid })
    r.callsign = callsign
    DB.Audit(d.name, 'personnel_callsign', { target = r.name, callsign = callsign })
    return true
end

AddEventHandler('playerDropped', function()
    local src = source
    local p = Framework.GetPlayer(src)
    Personnel.EndDuty(src, p and p.PlayerData.citizenid)
end)
