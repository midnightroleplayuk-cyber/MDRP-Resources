Locations = {}
Runtime = {}
LootTables = {}
EmergencyDisabled = false
PoliceOverride = -1


local transitions = {
    AVAILABLE = { THREATENED = true, DISABLED = true, COOLDOWN = true },
    THREATENED = { INTIMIDATING = true, FAILED = true, AVAILABLE = true, DISABLED = true },
    INTIMIDATING = { COMBINATION_REVEALED = true, FAILED = true, AVAILABLE = true, DISABLED = true },
    COMBINATION_REVEALED = { ROBBERY_ACTIVE = true, FAILED = true, DISABLED = true },
    ROBBERY_ACTIVE = { COMPLETED = true, FAILED = true, DISABLED = true },
    COMPLETED = { COOLDOWN = true, AVAILABLE = true, DISABLED = true },
    FAILED = { COOLDOWN = true, AVAILABLE = true, DISABLED = true },
    COOLDOWN = { AVAILABLE = true, DISABLED = true },
    DISABLED = { AVAILABLE = true, COOLDOWN = true },
}

local function fresh(id)
    local loc = Locations[id]
    local rt = {
        state = States.AVAILABLE,
        progress = 0.0,
        participants = {},
        knowsCombo = {},
        combos = {},
        registers = {},
        safes = {},
        payout = {},
        cooldownEnds = 0,
    }
    for i in ipairs(loc.registers) do rt.registers[i] = { robbed = false } end
    for i in ipairs(loc.safes) do rt.safes[i] = { opened = false, looted = false, attempts = {}, lockoutUntil = 0 } end
    return rt
end

function States.publish(id)
    local rt, loc = Runtime[id], Locations[id]
    if not rt or not loc then
        GlobalState['rsvx_sr:' .. id] = nil
        return
    end
    local regs, safes = {}, {}
    for i, r in ipairs(rt.registers) do regs[i] = r.robbed end
    for i, s in ipairs(rt.safes) do safes[i] = { looted = s.looted, opened = s.opened, lockout = s.lockoutUntil > os.time() } end
    GlobalState['rsvx_sr:' .. id] = {
        state = rt.state,
        cooldownEnds = rt.cooldownEnds,
        registers = regs,
        safes = safes,
        test = rt.test or false,
        pedNet = rt.pedNet,
    }
end

function States.get(id)
    return Runtime[id] and Runtime[id].state
end

function States.set(id, state, force)
    local rt = Runtime[id]
    if not rt then return false end
    if not force and rt.state ~= state and not transitions[rt.state][state] then
        Utils.debug('blocked transition', id, rt.state, '->', state)
        return false
    end
    Utils.debug(id, rt.state, '->', state)
    rt.state = state
    States.publish(id)
    TriggerEvent('rsvx_shoprobbery:stateChanged', id, state)
    return true
end

function States.init(id)
    local keep = Runtime[id]
    Runtime[id] = fresh(id)
    if keep then
        Runtime[id].pedNet = keep.pedNet
        Runtime[id].pedEntity = keep.pedEntity
    end
    local loc = Locations[id]
    if not loc.enabled or EmergencyDisabled then
        Runtime[id].state = States.DISABLED
    end
    States.publish(id)
end

function States.remove(id)
    Shopkeeper.despawn(id)
    Runtime[id] = nil
    GlobalState['rsvx_sr:' .. id] = nil
end

function States.isBusy(id)
    local s = States.get(id)
    return s == States.THREATENED or s == States.INTIMIDATING or s == States.COMBINATION_REVEALED or s == States.ROBBERY_ACTIVE
end

function States.publicLocation(loc)
    local regs, safes = {}, {}
    for i, r in ipairs(loc.registers) do regs[i] = { coords = r.coords, model = r.model, spawn = r.spawn, duration = r.duration } end
    for i, s in ipairs(loc.safes) do safes[i] = { coords = s.coords, model = s.model, spawn = s.spawn, comboLength = s.comboLength } end
    return {
        id = loc.id, label = loc.label, type = loc.type, blip = loc.blip, zone = loc.zone, ped = loc.ped,
        registers = regs, safes = safes, test = loc.test or false, testAdmin = loc.testAdmin,
        requireLos = loc.settings.requireLos, weaponGroups = loc.settings.weaponGroups,
        intimidationMax = loc.settings.intimidationMax,
    }
end

function States.publicAll()
    local list = {}
    for id, loc in pairs(Locations) do list[id] = States.publicLocation(loc) end
    return list
end

function States.syncClients(target)
    TriggerClientEvent('rsvx_sr:syncLocations', target or -1, States.publicAll())
end
