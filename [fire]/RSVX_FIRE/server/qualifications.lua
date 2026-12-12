Quals = {}

local cache = {}
local pending = {}

function Quals.Load(cid)
    if cache[cid] then return cache[cid] end
    local set = {}
    for _, r in ipairs(MySQL.query.await('SELECT qualification FROM rsvx_fire_qualifications WHERE citizenid = ?', { cid }) or {}) do
        set[r.qualification] = true
    end
    cache[cid] = set
    return set
end

function Quals.List(cid)
    return MySQL.query.await('SELECT qualification, awarded_by, awarded_at FROM rsvx_fire_qualifications WHERE citizenid = ?', { cid }) or {}
end

function Quals.Has(cid, q)
    if not q then return true end
    return Quals.Load(cid)[q] == true
end

-- Qualification gate for a player. Honours Config.Qualifications.enforce.
function Quals.Check(src, q, silent)
    if not q or not Config.Qualifications.enforce then return true end
    local d = Framework.GetData(src)
    if d and Quals.Has(d.citizenid, q) then return true end
    if not silent then
        local def = Config.Qualifications.list[q]
        Framework.Notify(src, L('not_qualified', def and def.label or q), 'error')
    end
    return false
end

function Quals.Grant(cid, q, by)
    if not Config.Qualifications.list[q] then return false end
    MySQL.insert.await('INSERT IGNORE INTO rsvx_fire_qualifications (citizenid, qualification, awarded_by) VALUES (?, ?, ?)', { cid, q, by })
    Quals.Load(cid)[q] = true
    return true
end

function Quals.Revoke(cid, q)
    MySQL.update.await('DELETE FROM rsvx_fire_qualifications WHERE citizenid = ? AND qualification = ?', { cid, q })
    Quals.Load(cid)[q] = nil
    return true
end

function Quals.Forget(cid)
    cache[cid] = nil
end

lib.callback.register('rsvx_fire:training:start', function(src, target, q)
    target = tonumber(target)
    local ok, d = Perm.Require(src, 'qualification.assess')
    if not ok or not target or target == src then return false end
    local questions = Config.Training.assessments[q]
    if not questions then return false, 'No assessment configured for that qualification.' end
    if Config.Qualifications.enforce and (not Quals.Has(d.citizenid, 'instructor') or not Quals.Has(d.citizenid, q)) then
        return false, 'You must be an instructor holding that qualification.'
    end
    local t = Perm.Info(target)
    if not t then return false, 'That person is not in the fire service.' end
    if not Security.Near(src, Security.Coords(target) or vec3(0, 0, -1000), 6.0) then return false, L('too_far') end
    if Quals.Has(t.citizenid, q) then return false, 'Already qualified.' end
    local last = MySQL.scalar.await('SELECT TIMESTAMPDIFF(MINUTE, MAX(created_at), NOW()) FROM rsvx_fire_training WHERE citizenid = ? AND qualification = ? AND passed = 0', { t.citizenid, q })
    if last and last < Config.Training.cooldownMinutes then return false, ('Re-assessment available in %d minutes.'):format(Config.Training.cooldownMinutes - last) end
    pending[target] = { q = q, instructor = d.name, instructorSrc = src, cid = t.citizenid, at = os.time() }
    local out = {}
    for i, item in ipairs(questions) do out[i] = { q = item.q, a = item.a } end
    TriggerClientEvent('rsvx_fire:client:quiz', target, { qualification = q, label = Config.Qualifications.list[q].label, questions = out, instructor = d.name })
    DB.Audit(d.name, 'training_start', { trainee = t.name, qualification = q })
    return true
end)

lib.callback.register('rsvx_fire:training:submit', function(src, answers)
    local p = pending[src]
    pending[src] = nil
    if not p or type(answers) ~= 'table' or os.time() - p.at > 900 then return false end
    local questions = Config.Training.assessments[p.q]
    local right = 0
    for i, item in ipairs(questions) do
        if tonumber(answers[i]) == item.correct then right = right + 1 end
    end
    local score = math.floor(right / #questions * 100)
    local passed = score >= Config.Training.passMark
    MySQL.insert.await('INSERT INTO rsvx_fire_training (citizenid, qualification, instructor, score, passed) VALUES (?, ?, ?, ?, ?)', { p.cid, p.q, p.instructor, score, passed and 1 or 0 })
    if passed then Quals.Grant(p.cid, p.q, p.instructor) end
    local msg = ('%s assessment: %d%% - %s'):format(Config.Qualifications.list[p.q].label, score, passed and 'PASSED' or 'not passed')
    Framework.Notify(src, msg, passed and 'success' or 'error')
    if GetPlayerName(p.instructorSrc) then Framework.Notify(p.instructorSrc, msg, 'inform') end
    return { score = score, passed = passed }
end)

AddEventHandler('playerDropped', function()
    pending[source] = nil
end)
