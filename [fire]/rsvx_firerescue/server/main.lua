Uniform = {}

local function nearStationPoint(src, stationId, point, dist)
    local st = Config.Stations[stationId]
    local c = st and (point == 'garage' and st.garage.menu or st[point])
    return c and Security.Near(src, c, dist or 4.0), st
end
FR_NearStationPoint = nearStationPoint

local function offDuty(src, cid)
    Personnel.EndDuty(src, cid)
    Uniform[src] = nil
    TriggerEvent('rsvx_fire:server:offDuty', src)
    TriggerClientEvent('rsvx_fire:client:duty', src, false)
end

lib.callback.register('rsvx_fire:duty:toggle', function(src, stationId)
    local d = Perm.Info(src)
    if not d then return false, L('no_permission') end
    local near, st = nearStationPoint(src, stationId, 'duty', 4.0)
    if not near or st.department ~= d.job then return false, L('too_far') end
    if not Security.Rate(src, 'duty', 3000) then return false, L('slow_down') end
    local state = not d.onduty
    Framework.SetDuty(src, state)
    if state then
        Personnel.BeginDuty(src, d, stationId)
        TriggerClientEvent('rsvx_fire:client:duty', src, true, { station = stationId, radio = st.radio })
        Framework.Notify(src, L('on_duty', st.label), 'success')
    else
        offDuty(src, d.citizenid)
        Framework.Notify(src, L('off_duty'), 'inform')
    end
    DB.Audit(d.name, state and 'duty_on' or 'duty_off', stationId)
    return true, state
end)

if GetCurrentResourceName() ~= 'rsvx_firerescue' then
    print(('^1[rsvx_fire] This resource is running as "%s". ox_inventory items call rsvx_firerescue.useItem, so items will not work. Rename the folder to rsvx_firerescue, or change the item exports to %s.useItem.^0'):format(GetCurrentResourceName(), GetCurrentResourceName()))
end

lib.callback.register('rsvx_fire:init', function(src)
    local d = Perm.Info(src)
    if not d then return { fire = false } end
    local r = Personnel.Ensure(d)
    return {
        fire = true,
        onduty = d.onduty,
        citizenid = d.citizenid,
        name = d.name,
        grade = d.grade,
        rank = Config.Grades[d.grade],
        callsign = r.callsign,
        uniform = Uniform[src],
        station = Personnel.station[src],
    }
end)

lib.callback.register('rsvx_fire:status:set', function(src, status)
    if not Perm.OnDuty(src) or not Security.Rate(src, 'status', 1000) then return false end
    return Personnel.SetStatus(src, status)
end)

lib.callback.register('rsvx_fire:uniform:set', function(src, stationId, key)
    local d = Perm.Info(src)
    if not d or not nearStationPoint(src, stationId, 'uniform', 4.0) then return false, L('too_far') end
    if key == 'civilian' then
        Uniform[src] = nil
        return true
    end
    local u = Config.Uniforms[key]
    if not u then return false end
    if d.grade < u.minGrade then return false, L('no_permission') end
    Uniform[src] = key
    return true, (d.gender == 1 or d.gender == '1') and u.female or u.male
end)

function UniformHasTag(src, tag)
    local u = Uniform[src] and Config.Uniforms[Uniform[src]]
    if not u then return false end
    if tag == 'ppe' then return u.ppe == true end
    for _, t in ipairs(u.tags or {}) do if t == tag then return true end end
    return false
end

lib.callback.register('rsvx_fire:locker:issue', function(src, stationId, item)
    local ok, d = Perm.Require(src, 'equipment.issue')
    if not ok or not nearStationPoint(src, stationId, 'equipment', 4.0) then return false, L('too_far') end
    if not Security.Rate(src, 'locker', 1000) then return false, L('slow_down') end
    local entry
    for _, e in ipairs(Config.Locker) do if e.item == item then entry = e break end end
    if not entry or d.grade < entry.minGrade then return false, L('no_permission') end
    if (exports.ox_inventory:Search(src, 'count', item) or 0) >= entry.max then return false, 'You already carry the maximum.' end
    local meta = Appliances.StockMeta(item)
    if not exports.ox_inventory:CanCarryItem(src, item, 1, meta) then return false, 'You cannot carry that.' end
    exports.ox_inventory:AddItem(src, item, 1, meta)
    DB.Audit(d.name, 'locker_issue', { item = item, station = stationId })
    return true
end)

-- The locker is an ox_inventory shop at no cost, so the kit is laid out as a grid you drag from.
local function nearAnyLocker(src)
    for id in pairs(Config.Stations) do if nearStationPoint(src, id, 'equipment', 4.0) then return id end end
end

local function registerLocker()
    local groups, stock = {}, {}
    for job in pairs(Config.Departments) do groups[job] = 0 end
    for _, e in ipairs(Config.Locker) do
        stock[#stock + 1] = { name = e.item, price = 0, grade = e.minGrade > 0 and e.minGrade or nil, metadata = Appliances.StockMeta(e.item) }
    end
    exports.ox_inventory:RegisterShop('rsvx_fire_locker', { name = 'Equipment locker', groups = groups, inventory = stock })
end
FR_RegisterLocker = registerLocker

CreateThread(function()
    Wait(1000)
    registerLocker()
    exports.ox_inventory:registerHook('buyItem', function(p)
        if p.shopType ~= 'rsvx_fire_locker' then return end
        local src = p.source
        local stationId = nearAnyLocker(src)
        if not stationId or not Perm.OnDuty(src) then return false end
        local entry
        for _, e in ipairs(Config.Locker) do if e.item == p.itemName then entry = e break end end
        if not entry then return false end
        if (exports.ox_inventory:Search(src, 'count', p.itemName) or 0) + p.count > entry.max then
            Framework.Notify(src, 'You already carry the maximum.', 'error')
            return false
        end
        local d = Perm.Info(src)
        DB.Audit(d and d.name or tostring(src), 'locker_issue', { item = p.itemName, station = stationId })
    end)
end)

lib.callback.register('rsvx_fire:locker:return', function(src, stationId)
    local d = Perm.Info(src)
    if not d or not nearStationPoint(src, stationId, 'equipment', 4.0) then return false end
    local returned = 0
    for _, e in ipairs(Config.Locker) do
        local n = exports.ox_inventory:Search(src, 'count', e.item) or 0
        if n > 0 and exports.ox_inventory:RemoveItem(src, e.item, n) then returned = returned + n end
    end
    TriggerEvent('rsvx_fire:server:offDuty', src, true)
    return true, returned
end)

-- Fire-only radio channels in pma-voice.
CreateThread(function()
    if not Config.Radio.enabled or GetResourceState(Config.Resources.voice) ~= 'started' then return end
    for _, ch in ipairs(Config.Radio.restricted) do
        exports[Config.Resources.voice]:addChannelCheck(ch, function(src)
            return Perm.OnDuty(src) == true
        end)
    end
end)

AddEventHandler('QBCore:Server:OnJobUpdate', function(src, job)
    if Personnel.dutyStart[src] and (not Framework.IsFireJob(job.name) or not job.onduty) then
        local p = Framework.GetPlayer(src)
        offDuty(src, p and p.PlayerData.citizenid)
    end
end)

AddEventHandler('playerDropped', function()
    Uniform[source] = nil
    TriggerEvent('rsvx_fire:server:offDuty', source)
end)
