Robbery = {}
Shopkeeper = {}

local function model(m)
    if type(m) == 'number' then return m end
    return tonumber(m) or joaat(m)
end

local function pedCoords(loc)
    return Utils.vec3(loc.ped.coords)
end

local function difficulty(loc)
    return Config.Difficulty[loc.settings.difficulty] or Config.Difficulty.normal
end

function Shopkeeper.entity(id)
    local rt = Runtime[id]
    if rt and rt.pedEntity and DoesEntityExist(rt.pedEntity) then return rt.pedEntity end
    return nil
end

function Shopkeeper.alive(id)
    local ped = Shopkeeper.entity(id)
    if not ped or GetEntityHealth(ped) <= 100 then return false end
    Runtime[id].pedSeenAlive = true
    return true
end

function Shopkeeper.dead(id)
    local rt = Runtime[id]
    if not rt or not rt.pedSeenAlive then return false end
    local ped = Shopkeeper.entity(id)
    return not ped or GetEntityHealth(ped) <= 100
end

function Shopkeeper.spawn(id)
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or Shopkeeper.entity(id) then return end
    local c = loc.ped.coords
    local ped = CreatePed(4, model(loc.ped.model), c.x, c.y, c.z - 1.0, c.w or 0.0, true, true)
    local timeout = GetGameTimer() + 3000
    while not DoesEntityExist(ped) and GetGameTimer() < timeout do Wait(0) end
    if not DoesEntityExist(ped) then return end
    SetEntityOrphanMode(ped, 2)
    rt.pedEntity = ped
    rt.pedNet = NetworkGetNetworkIdFromEntity(ped)
    Entity(ped).state:set('rsvxShop', id, true)
    Shopkeeper.mood(id, States.isBusy(id) and Moods.HANDS or Moods.IDLE)
    States.publish(id)
end

function Shopkeeper.despawn(id)
    local rt = Runtime[id]
    if not rt then return end
    local ped = Shopkeeper.entity(id)
    if ped then DeleteEntity(ped) end
    rt.pedEntity, rt.pedNet, rt.pedSeenAlive = nil, nil, nil
end

function Shopkeeper.mood(id, mood)
    local rt = Runtime[id]
    local ped = Shopkeeper.entity(id)
    if not rt or not ped then return end
    rt.mood = mood
    Entity(ped).state:set('rsvxMood', { mood = mood, seed = math.random(1, 1000) }, true)
end

local function nearbyPlayers(id)
    return Runtime[id] and Runtime[id].nearby or {}
end

function Shopkeeper.speak(id, kind)
    for _, src in ipairs(nearbyPlayers(id)) do
        TriggerClientEvent('rsvx_sr:speech', src, id, kind)
    end
end

local function broadcast(id, event, ...)
    for _, src in ipairs(nearbyPlayers(id)) do
        TriggerClientEvent(event, src, id, ...)
    end
end

local function notifyParticipants(id, msg, kind)
    local rt = Runtime[id]
    if not rt then return end
    for src in pairs(rt.participants) do Bridge.notify(src, msg, kind) end
end

local function participantList(rt)
    local list = {}
    for src, info in pairs(rt.participants) do
        list[#list + 1] = { citizenid = info.citizenid, name = info.name, src = src }
    end
    return list
end

local function blockedJob(src)
    local job = Bridge.job(src)
    return job and lib.table.contains(Config.Participants.allowedJobsBlocked, job.name)
end

local function inLocation(src, loc)
    local c = Security.coords(src)
    if not c then return false end
    if Utils.inZone(loc.zone, c) then return true end
    return not Config.Participants.requireInZone and #(c - pedCoords(loc)) <= Config.Participants.radius
end

local function countParticipants(rt)
    local n = 0
    for _ in pairs(rt.participants) do n = n + 1 end
    return n
end

function Robbery.addParticipant(src, id)
    local rt = Runtime[id]
    if rt.participants[src] then return true end
    if countParticipants(rt) >= Config.Participants.maxParticipants then return false end
    rt.participants[src] = { citizenid = Bridge.identifier(src), name = Bridge.name(src) }
    return true
end

function Robbery.eligible(src, id)
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt then return false end
    if loc.test and loc.testAdmin ~= src then return false end
    if blockedJob(src) or not Security.alive(src) or not inLocation(src, loc) then return false end
    if rt.participants[src] then return true end
    if Config.Participants.lateJoin then return Robbery.addParticipant(src, id) end
    return false
end

function Robbery.alert(id, kind, message)
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or loc.test then return end
    if kind ~= 'alert' and kind ~= 'panic' and not rt.alerted then return end
    rt.alerted = true
    local suspects = countParticipants(rt)
    local desc = locale('dispatch_suspects', suspects)
    local alertId = Bridge.dispatch({
        id = ('%s:%s'):format(id, rt.historyId or 0),
        locationId = id,
        label = loc.label,
        coords = pedCoords(loc),
        title = Config.Dispatch.title,
        type = kind,
        message = ('%s - %s. %s'):format(loc.label, message or locale('dispatch_' .. kind), desc),
        suspects = suspects,
        alertId = rt.dispatchId,
    })
    if alertId and not rt.dispatchId then rt.dispatchId = alertId end
end

local function scheduleDispatch(id)
    local loc, rt = Locations[id], Runtime[id]
    if loc.test then return end
    if math.random(100) > loc.settings.dispatchChance then return end
    local delay = loc.settings.silentAlarm and loc.settings.dispatchDelay or 0
    local hid = rt.historyId
    SetTimeout(delay * 1000, function()
        local cur = Runtime[id]
        if cur and cur.historyId == hid and States.isBusy(id) and not cur.alerted then
            Robbery.alert(id, 'alert')
        end
    end)
end

local function policeOk(loc)
    if loc.test then return true end
    local required = PoliceOverride >= 0 and PoliceOverride or (loc.settings.minPolice or 0)
    return Bridge.policeCount() >= required
end

local warned = {}
local function warnOnce(src, key, msg)
    local k = src .. key
    if warned[k] and os.time() - warned[k] < 15 then return end
    warned[k] = os.time()
    Bridge.notify(src, msg, 'error')
end

local function begin(src, id)
    local loc, rt = Locations[id], Runtime[id]
    if not States.set(id, States.THREATENED) then return end
    local pers = loc.settings.personality
    if not pers or pers == 'random' or not Config.Personalities[pers] then
        pers = Utils.weightedPick(Config.Personalities)
    end
    rt.personality = pers
    rt.intimidator = src
    rt.startedAt = os.time()
    rt.progress = 0.0
    rt.lastBeat = GetGameTimer()
    rt.firstBeat = GetGameTimer()
    rt.rolled = {}
    Robbery.addParticipant(src, id)
    rt.historyId = not loc.test and DB.historyStart(id) or nil
    Cooldowns.reserve(id)
    Shopkeeper.mood(id, Moods.HANDS)
    Shopkeeper.speak(id, 'threatened')
    local p = Config.Personalities[pers]
    if Config.Optional.panicButton and not loc.test and math.random(100) <= p.panicChance then
        rt.panicked = true
        SetTimeout(math.random(2000, 6000), function()
            if Runtime[id] and States.isBusy(id) then Robbery.alert(id, 'panic') end
        end)
    else
        scheduleDispatch(id)
    end
    if not loc.test then
        Webhook.send('Robbery started', ('**%s** threatened the shopkeeper at **%s** (%s)'):format(Bridge.name(src), loc.label, id), 10177535)
    end
    TriggerEvent('rsvx_shoprobbery:robberyStarted', id, src)
    SetTimeout(1000, function()
        if Runtime[id] and Runtime[id].state == States.THREATENED then States.set(id, States.INTIMIDATING) end
    end)
end

RegisterNetEvent('rsvx_sr:aim', function(id, aiming)
    local src = source
    if not Security.rate(src, 'aim') then return end
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or not aiming then return end
    if loc.test and loc.testAdmin ~= src then return end
    local function reject(key, msg, detail)
        Utils.debug(('aim rejected for %s at %s: %s'):format(src, id, detail or key))
        if msg then warnOnce(src, key, msg) end
    end
    if EmergencyDisabled and not loc.test then return reject('disabled', locale('shop_unavailable'), 'emergency disable') end
    local st = rt.state
    if st ~= States.AVAILABLE and st ~= States.THREATENED and st ~= States.INTIMIDATING then
        if st == States.COOLDOWN or st == States.DISABLED then return reject('state', locale('shop_unavailable'), st) end
        return
    end
    if blockedJob(src) then return reject('job', locale('job_blocked')) end
    if not Security.alive(src) then return reject('dead') end
    if not inLocation(src, loc) then return reject('zone', locale('outside_zone')) end
    if not Shopkeeper.alive(id) then return reject('ped', nil, 'shopkeeper missing or dead on server') end
    local ped = Shopkeeper.entity(id)
    local c = Security.coords(src)
    if #(c - GetEntityCoords(ped)) > Config.Intimidation.maxDistance then return reject('distance', nil, 'too far from shopkeeper') end
    local armed, why = Security.armedWith(src, loc)
    if not armed then return reject('weapon', locale('weapon_not_allowed'), why) end
    if st == States.AVAILABLE then
        if not policeOk(loc) then return reject('police', locale('not_enough_police'), ('%d on duty'):format(Bridge.policeCount())) end
        begin(src, id)
        return
    end
    if not rt.participants[src] and not Robbery.addParticipant(src, id) then return end
    rt.lastBeat = GetGameTimer()
    rt.intimidator = src
end)

local function statusLabel(progress)
    if progress >= 85 then return locale('status_compliant') end
    if progress >= 55 then return locale('status_terrified') end
    if progress >= 25 then return locale('status_scared') end
    return locale('status_nervous')
end

function Robbery.fail(id, reason)
    local rt, loc = Runtime[id], Locations[id]
    if not rt or not States.set(id, States.FAILED) then return end
    notifyParticipants(id, locale('fail_' .. reason), 'error')
    broadcast(id, 'rsvx_sr:robberyEnded', 'FAILED')
    Robbery.alert(id, 'update', locale('dispatch_failed'))
    DB.historyEnd(rt.historyId, 'FAILED:' .. reason, participantList(rt), rt.payout)
    if not loc.test then
        Webhook.send('Robbery failed', ('**%s** (%s): %s'):format(loc.label, id, reason), 15158332)
    end
    TriggerEvent('rsvx_shoprobbery:robberyEnded', id, 'FAILED', reason)
    SetTimeout(4000, function()
        if Runtime[id] and Runtime[id].state == States.FAILED then
            Cooldowns.start(id, loc.settings.cooldown)
            if loc.test then Admin.endTest(loc.testAdmin, true) end
        end
    end)
end

function Robbery.finish(id, outcome)
    local rt, loc = Runtime[id], Locations[id]
    if not rt or not States.set(id, States.COMPLETED) then return end
    notifyParticipants(id, locale('robbery_' .. outcome:lower()), 'success')
    broadcast(id, 'rsvx_sr:robberyEnded', outcome)
    Robbery.alert(id, 'update', locale('dispatch_leaving'))
    DB.historyEnd(rt.historyId, outcome, participantList(rt), rt.payout)
    if not loc.test then
        local total = 0
        for _, p in ipairs(rt.payout) do total = total + (p.cash or 0) end
        Webhook.send('Robbery ended', ('**%s** (%s): %s, $%d taken'):format(loc.label, id, outcome, total), 3066993)
    end
    TriggerEvent('rsvx_shoprobbery:robberyEnded', id, outcome)
    SetTimeout(3000, function()
        if Runtime[id] and Runtime[id].state == States.COMPLETED then
            Cooldowns.start(id, loc.settings.cooldown)
            if loc.test then Admin.endTest(loc.testAdmin, true) end
        end
    end)
end

local function reveal(id)
    local rt, loc = Runtime[id], Locations[id]
    if not States.set(id, States.COMBINATION_REVEALED) then return end
    for i, safe in ipairs(loc.safes) do
        local len = math.min(6, math.max(4, safe.comboLength or Config.Safe.defaultLength))
        local code = tostring(math.random(1, 9))
        for _ = 2, len do code = code .. math.random(0, 9) end
        rt.combos[i] = code
    end
    Shopkeeper.speak(id, 'comply')
    local list = {}
    for i, code in ipairs(rt.combos) do list[#list + 1] = { index = i, code = code } end
    for src in pairs(rt.participants) do
        if inLocation(src, loc) then
            rt.knowsCombo[src] = true
            TriggerClientEvent('rsvx_sr:combination', src, id, list)
        end
    end
    Robbery.alert(id, 'update', locale('dispatch_in_progress'))
    SetTimeout(2500, function()
        if Runtime[id] and Runtime[id].state == States.COMBINATION_REVEALED then
            Runtime[id].activeAt = os.time()
            Runtime[id].lastPresence = os.time()
            States.set(id, States.ROBBERY_ACTIVE)
        end
    end)
end

local function checkComplete(id)
    local rt = Runtime[id]
    for _, r in ipairs(rt.registers) do if not r.robbed then return end end
    for _, s in ipairs(rt.safes) do if not s.looted then return end end
    Robbery.finish(id, 'COMPLETED')
end

local function effectiveSpeed(loc, rt)
    local s = loc.settings
    local p = Config.Personalities[rt.personality] or Config.Personalities.calm
    local speed = s.intimidationSpeed * p.speed * difficulty(loc).speed
    return math.max(100 / math.max(1, s.intimidationMax), math.min(speed, 100 / math.max(1, s.intimidationMin)))
end

local function tickIntimidation(id, rt, loc, dt, now)
    if Shopkeeper.dead(id) then return Robbery.fail(id, 'killed') end
    local p = Config.Personalities[rt.personality] or Config.Personalities.calm
    local active = now - (rt.lastBeat or 0) <= Config.Intimidation.graceMs
    if rt.refuseUntil and now < rt.refuseUntil then active = false end
    if active then
        rt.progress = math.min(100, rt.progress + effectiveSpeed(loc, rt) * dt)
    else
        rt.progress = math.max(0, rt.progress - loc.settings.intimidationDecay * p.decay * dt)
        if rt.progress <= 0 and now - (rt.lastBeat or 0) > 20000 then return Robbery.fail(id, 'abandoned') end
    end
    if rt.progress >= 35 and not rt.rolled.refuse then
        rt.rolled.refuse = true
        if math.random(100) <= p.refuseChance then
            rt.progress = 5
            rt.refuseUntil = now + 3000
            Shopkeeper.mood(id, Moods.REFUSE)
            Shopkeeper.speak(id, 'refuse')
            broadcast(id, 'rsvx_sr:subtitle', locale('shopkeeper_refuses'))
            SetTimeout(3000, function()
                if Runtime[id] and Runtime[id].state == States.INTIMIDATING then Shopkeeper.mood(id, Moods.HANDS) end
            end)
        end
    end
    if rt.progress >= 60 and not rt.rolled.flee then
        rt.rolled.flee = true
        if math.random(100) <= p.fleeChance then
            Shopkeeper.mood(id, Moods.FLEE)
            Shopkeeper.speak(id, 'flee')
            return Robbery.fail(id, 'fled')
        end
    end
    local payload = {
        progress = Utils.round(rt.progress, 1),
        status = statusLabel(rt.progress),
        active = active,
        personality = Config.Personalities[rt.personality] and Config.Personalities[rt.personality].label,
    }
    broadcast(id, 'rsvx_sr:intimidation', payload)
    if rt.progress >= 100 then reveal(id) end
end

local function tickActive(id, rt, loc)
    local now = os.time()
    if now - (rt.activeAt or now) >= loc.settings.robberyDuration then
        return Robbery.finish(id, 'TIMEOUT')
    end
    local present = false
    for src in pairs(rt.participants) do
        if Security.alive(src) and inLocation(src, loc) then present = true break end
    end
    if present then
        rt.lastPresence = now
    elseif now - (rt.lastPresence or now) >= Config.Participants.abandonSeconds then
        return Robbery.finish(id, 'ABANDONED')
    end
end

CreateThread(function()
    local dt = Config.Intimidation.tickMs / 1000
    while true do
        Wait(Config.Intimidation.tickMs)
        local now = GetGameTimer()
        for id, rt in pairs(Runtime) do
            local loc = Locations[id]
            if loc then
                if rt.state == States.INTIMIDATING then
                    tickIntimidation(id, rt, loc, dt, now)
                elseif rt.state == States.THREATENED then
                    if Shopkeeper.dead(id) then Robbery.fail(id, 'killed') end
                elseif rt.state == States.ROBBERY_ACTIVE then
                    tickActive(id, rt, loc)
                end
            end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(2000)
        local players = {}
        for _, s in ipairs(GetPlayers()) do
            local src = tonumber(s)
            local c = Security.coords(src)
            if c then players[#players + 1] = { src = src, coords = c } end
        end
        for id, rt in pairs(Runtime) do
            local loc = Locations[id]
            if loc then
                local pc = pedCoords(loc)
                local closest, nearby = math.huge, {}
                for _, p in ipairs(players) do
                    local d = #(p.coords - pc)
                    if d < closest then closest = d end
                    if d <= Config.Shopkeeper.despawnRadius then nearby[#nearby + 1] = p.src end
                end
                rt.nearby = nearby
                local exists = Shopkeeper.entity(id)
                if closest <= Config.Shopkeeper.spawnRadius and not exists and rt.state ~= States.DISABLED then
                    if not (rt.pedKilled and (rt.state == States.COOLDOWN or rt.state == States.FAILED)) then
                        Shopkeeper.spawn(id)
                    end
                elseif exists and closest > Config.Shopkeeper.despawnRadius and not States.isBusy(id) then
                    Shopkeeper.despawn(id)
                end
                if exists then
                    Shopkeeper.alive(id)
                    if Shopkeeper.dead(id) and not rt.pedKilled then
                        rt.pedKilled = true
                        if rt.state == States.AVAILABLE then Cooldowns.start(id, loc.settings.cooldown) end
                    end
                end
            end
        end
    end
end)

lib.callback.register('rsvx_sr:registerStart', function(src, id, index)
    if not Security.rate(src, 'register') then return false end
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or rt.state ~= States.ROBBERY_ACTIVE then
        Security.flag(src, 'register start outside active robbery', { id = id, state = rt and rt.state })
        return false
    end
    local reg, regRt = loc.registers[index], rt.registers[index]
    if not reg or not regRt or regRt.robbed then return false end
    if not Robbery.eligible(src, id) then return false, locale('not_eligible') end
    if not Security.near(src, Utils.vec3(reg.coords), Config.Security.interactDistance + 0.5) then
        Security.flag(src, 'register distance', { id = id, index = index })
        return false
    end
    if regRt.lock and regRt.lock ~= src and (regRt.lockUntil or 0) > os.time() then return false, locale('in_use') end
    local duration = reg.duration or Config.Register.defaultDuration
    regRt.lock, regRt.lockUntil = src, os.time() + math.ceil(duration / 1000) + 5
    return Security.issue(src, 'register', { id = id, index = index, duration = duration, hid = rt.historyId }), duration
end)

lib.callback.register('rsvx_sr:registerFinish', function(src, token)
    local t = Security.consume(src, token, 'register')
    if not t then Security.flag(src, 'invalid register token', { severe = true }) return false end
    local id, index = t.data.id, t.data.index
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or rt.state ~= States.ROBBERY_ACTIVE or rt.historyId ~= t.data.hid then return false end
    local regRt = rt.registers[index]
    if not regRt or regRt.robbed or regRt.lock ~= src then return false end
    if GetGameTimer() - t.at < t.data.duration * 0.9 then
        Security.flag(src, 'register finished too fast', { id = id })
        regRt.lock = nil
        return false
    end
    if not Security.near(src, Utils.vec3(loc.registers[index].coords), Config.Security.interactDistance + 1.0) then
        regRt.lock = nil
        return false
    end
    regRt.robbed, regRt.lock = true, nil
    local roll = Rewards.roll(loc.registers[index].lootTable, difficulty(loc).reward)
    Rewards.give(src, roll, loc.test, Security.coords(src))
    rt.payout[#rt.payout + 1] = { citizenid = Bridge.identifier(src), name = Bridge.name(src), source = 'register:' .. index, cash = roll.cash, items = roll.items }
    States.publish(id)
    checkComplete(id)
    return true
end)

RegisterNetEvent('rsvx_sr:registerCancel', function(id, index)
    local rt = Runtime[id]
    local regRt = rt and rt.registers[index]
    if regRt and regRt.lock == source then regRt.lock = nil end
end)

local function safeContext(src, id, index)
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or rt.state ~= States.ROBBERY_ACTIVE then return nil end
    local safe, safeRt = loc.safes[index], rt.safes[index]
    if not safe or not safeRt or safeRt.looted then return nil end
    if not Robbery.eligible(src, id) then return nil, locale('not_eligible') end
    if not Security.near(src, Utils.vec3(safe.coords), Config.Security.interactDistance + 0.5) then return nil end
    return loc, rt, safe, safeRt
end

local function collectToken(src, id, index, rt, withOpen)
    local safeRt = rt.safes[index]
    safeRt.unlockedBy = src
    local duration = Config.Safe.collectDuration + (withOpen and Config.Safe.openDuration or 0)
    return Security.issue(src, 'safe', { id = id, index = index, duration = duration, hid = rt.historyId }), withOpen
end

lib.callback.register('rsvx_sr:safeAccess', function(src, id, index)
    if not Security.rate(src, 'safe') then return false end
    local loc, rt, safe, safeRt = safeContext(src, id, index)
    if not loc then
        if rt == nil and Runtime[id] and Runtime[id].state ~= States.ROBBERY_ACTIVE then
            Security.flag(src, 'safe access outside active robbery', { id = id })
        end
        return false, rt
    end
    if safeRt.opened then
        local holder = safeRt.unlockedBy
        if holder and holder ~= src and GetPlayerPed(holder) ~= 0 and Security.near(holder, Utils.vec3(safe.coords), 4.0) then
            return false, locale('in_use')
        end
        local token = collectToken(src, id, index, rt, false)
        return { opened = true, token = token, duration = Config.Safe.collectDuration }
    end
    if safeRt.lockoutUntil > os.time() then
        return false, locale('safe_lockout', safeRt.lockoutUntil - os.time())
    end
    return {
        opened = false,
        length = #rt.combos[index],
        attemptsLeft = Config.Safe.maxAttempts - (safeRt.attemptCount or 0),
    }
end)

lib.callback.register('rsvx_sr:safeSubmit', function(src, id, index, code)
    if not Security.rate(src, 'safeSubmit') then return { ok = false, error = locale('slow_down') } end
    local loc, rt, safe, safeRt = safeContext(src, id, index)
    if not loc then return { ok = false, error = locale('not_available') } end
    if safeRt.opened then return { ok = false, error = locale('in_use') } end
    if safeRt.lockoutUntil > os.time() then return { ok = false, lockout = safeRt.lockoutUntil - os.time() } end
    if type(code) ~= 'string' or not code:match('^%d+$') or #code > 6 then
        Security.flag(src, 'malformed safe code', { id = id })
        return { ok = false, error = locale('invalid_code') }
    end
    if code ~= rt.combos[index] then
        safeRt.attemptCount = (safeRt.attemptCount or 0) + 1
        if safeRt.attemptCount >= Config.Safe.maxAttempts then
            safeRt.attemptCount = 0
            safeRt.lockoutUntil = os.time() + Config.Safe.lockoutSeconds
            States.publish(id)
            return { ok = false, lockout = Config.Safe.lockoutSeconds }
        end
        return { ok = false, attemptsLeft = Config.Safe.maxAttempts - safeRt.attemptCount }
    end
    safeRt.opened = true
    safeRt.attemptCount = 0
    States.publish(id)
    local token = collectToken(src, id, index, rt, true)
    return { ok = true, token = token, openDuration = Config.Safe.openDuration, collectDuration = Config.Safe.collectDuration }
end)

lib.callback.register('rsvx_sr:safeCollect', function(src, token)
    local t = Security.consume(src, token, 'safe')
    if not t then Security.flag(src, 'invalid safe token', { severe = true }) return false end
    local id, index = t.data.id, t.data.index
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or rt.state ~= States.ROBBERY_ACTIVE or rt.historyId ~= t.data.hid then return false end
    local safeRt = rt.safes[index]
    if not safeRt or safeRt.looted or not safeRt.opened or safeRt.unlockedBy ~= src then return false end
    if GetGameTimer() - t.at < t.data.duration * 0.85 then
        Security.flag(src, 'safe collected too fast', { id = id })
        return false
    end
    if not Security.near(src, Utils.vec3(loc.safes[index].coords), Config.Security.interactDistance + 1.0) then return false end
    safeRt.looted, safeRt.unlockedBy = true, nil
    local roll = Rewards.roll(loc.safes[index].lootTable, difficulty(loc).reward)
    Rewards.give(src, roll, loc.test, Security.coords(src))
    rt.payout[#rt.payout + 1] = { citizenid = Bridge.identifier(src), name = Bridge.name(src), source = 'safe:' .. index, cash = roll.cash, items = roll.items }
    States.publish(id)
    checkComplete(id)
    return true
end)

RegisterNetEvent('rsvx_sr:safeCancel', function(id, index)
    local rt = Runtime[id]
    local s = rt and rt.safes[index]
    if s and s.unlockedBy == source then s.unlockedBy = nil end
end)

local lastShots = {}
RegisterNetEvent('rsvx_sr:shots', function(id)
    local src = source
    if not Security.rate(src, 'shots') then return end
    local loc, rt = Locations[id], Runtime[id]
    if not loc or not rt or loc.test or not inLocation(src, loc) then return end
    if os.time() - (lastShots[id] or 0) < Config.Dispatch.shotsFiredCooldown then return end
    lastShots[id] = os.time()
    if math.random(100) > Config.Dispatch.shotsFiredChance then return end
    rt.alerted = true
    Robbery.alert(id, 'shots')
end)

function Robbery.resetLocation(id)
    if not Locations[id] then return end
    Shopkeeper.despawn(id)
    Cooldowns.clear(id)
    States.init(id)
    broadcast(id, 'rsvx_sr:robberyEnded', 'RESET')
end

function Robbery.forceEnd(id, reason)
    local rt = Runtime[id]
    if not rt then return end
    if States.isBusy(id) then
        notifyParticipants(id, locale('force_ended'), 'error')
        broadcast(id, 'rsvx_sr:robberyEnded', 'FAILED')
        DB.historyEnd(rt.historyId, 'FORCE_ENDED', participantList(rt), rt.payout)
        TriggerEvent('rsvx_shoprobbery:robberyEnded', id, 'FAILED', reason or 'admin')
    end
    Cooldowns.start(id, Locations[id].settings.cooldown)
end

function Robbery.dropPlayer(src)
    for id, rt in pairs(Runtime) do
        if rt.participants[src] then rt.participants[src] = nil end
        rt.knowsCombo[src] = nil
        if rt.intimidator == src then rt.intimidator = nil end
        for _, r in ipairs(rt.registers) do if r.lock == src then r.lock = nil end end
        for _, s in ipairs(rt.safes) do if s.unlockedBy == src then s.unlockedBy = nil end end
    end
    Security.revokeFor(src)
end
