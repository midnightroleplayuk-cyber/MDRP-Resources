-- Apex Banking society accounts, keyed by job name. Personal pay uses the Qbox bank account.
Banking = {}

local function apex()
    local res = Config.Banking.resource
    return GetResourceState(res) == 'started' and exports[res] or nil
end

local function ok(r)
    if type(r) == 'table' then return r.success ~= false and r.error == nil end
    return r ~= false and r ~= nil and r ~= 'not_found'
end

function Banking.Balance(job)
    local a = apex()
    if not a then return nil end
    local s, r = pcall(a.GetSocietyBalance, a, job)
    if not s then return nil end
    if type(r) == 'table' then r = r.balance end
    return tonumber(r)
end

function Banking.Add(job, amount, reason)
    local a = apex()
    if not a or amount <= 0 then return false end
    local s, r = pcall(a.AddSocietyMoney, a, job, amount, reason)
    if not s then print(('[rsvx_fire] Apex AddSocietyMoney failed for %s: %s'):format(job, r)) end
    return s and ok(r)
end

function Banking.Remove(job, amount, reason)
    local a = apex()
    if not a or amount <= 0 then return false end
    local bal = Banking.Balance(job)
    if bal and bal < amount then return false end
    local s, r = pcall(a.RemoveSocietyMoney, a, job, amount, reason)
    return s and ok(r)
end

local function record(ref, cid, name, amount, kind)
    MySQL.insert('INSERT INTO rsvx_fire_payments (incident_ref, citizenid, name, amount, kind) VALUES (?, ?, ?, ?, ?)', { ref, cid, name, amount, kind })
end

-- Pays crews in attendance when an incident is closed (not cancelled).
function Banking.PayIncident(inc)
    local P = Config.Pay
    if not P.enabled or inc.origin == 'training' then return end
    local job = inc.department or next(Config.Departments)
    local base = (P.types[inc.type] or P.individual) + P.perSeverity * (inc.severity or 1)
    local payees = {}
    for cid, a in pairs(inc.attending) do
        local mins = a.arrivedAt and (os.time() - a.arrivedAt) / 60 or 0
        if a.arrived and a.src and GetPlayerName(a.src) and mins >= P.minMinutesOnScene then
            payees[#payees + 1] = { cid = cid, a = a, amount = base + (inc.commander == cid and P.commanderBonus or 0) }
        end
    end
    local work = 0
    for _, p in ipairs(payees) do work = work + ((inc.contrib or {})[p.cid] or 0) end
    for _, p in ipairs(payees) do
        if work > 0 then p.amount = p.amount + math.floor(P.knockdownPool * ((inc.contrib or {})[p.cid] or 0) / work) end
    end
    local total = 0
    for _, p in ipairs(payees) do total = total + p.amount end
    if total > 0 and P.fundFromSociety and not Banking.Remove(job, total, ('Crew pay %s'):format(inc.ref)) then
        Incidents.Log(inc, ('Crew pay of $%d not made: department account could not cover it'):format(total))
        payees = {}
    end
    for _, p in ipairs(payees) do
        if Framework.AddBank(p.a.src, p.amount, ('Fire & Rescue %s'):format(inc.ref)) then
            Framework.Notify(p.a.src, ('$%d paid for %s.'):format(p.amount, inc.ref), 'success')
            record(inc.ref, p.cid, p.a.name, p.amount, 'crew')
        end
    end
    if P.societyIncome > 0 and #payees > 0 and Banking.Add(job, P.societyIncome, ('Callout %s'):format(inc.ref)) then
        record(inc.ref, nil, job, P.societyIncome, 'society')
    end
end
