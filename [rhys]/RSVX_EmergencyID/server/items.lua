Items = {}

local ox = exports.ox_inventory

local function notify(src, msg, kind)
    if src == 0 then return print(('[RSVX_EmergencyID] %s'):format(msg)) end
    TriggerClientEvent('ox_lib:notify', src, { title = 'Identification', description = msg, type = kind or 'error' })
end
Items.notify = notify

local function cardMeta(src, deptKey, record)
    local payload = Identity.build(src, deptKey)
    local name = payload and ('%s %s. %s'):format(payload.rankShort or payload.rank, payload.firstName:sub(1, 1), payload.lastName)
    return {
        owner = Identity.citizenId(src),
        cardNumber = record.card_number,
        description = name and ('%s · %s'):format(name, record.card_number) or record.card_number,
    }
end

function Items.findOwned(src, deptKey, citizenid)
    local found = {}
    for _, s in pairs(ox:Search(src, 'slots', Config.Departments[deptKey].item) or {}) do
        if s.metadata and s.metadata.owner == citizenid then found[#found + 1] = s end
    end
    return found
end

function Items.issue(src, deptKey, issuedBy, collar)
    local cid = Identity.citizenId(src)
    if not cid then return false, 'Player not loaded.' end
    local dept = Config.Departments[deptKey]

    if collar then
        collar = Utils.validCollar(collar)
        if not collar then return false, 'Collar number must be 1-6 digits.' end
        if DB.collarTaken(deptKey, collar, cid) then return false, 'Collar number ' .. collar .. ' is already in use.' end
    end

    local existing = DB.get(cid, deptKey)
    local hasCollar = existing and existing.status == 'active' and existing.collar_number
    if dept.requireCollar and not collar and not hasCollar then
        return false, 'A collar number is required to issue this card.'
    end

    local record = DB.issue(cid, deptKey, issuedBy)
    if collar then
        DB.setField(cid, deptKey, 'collar', collar)
        record = DB.get(cid, deptKey)
    end

    local owned = Items.findOwned(src, deptKey, cid)
    if #owned > 0 then
        for _, s in ipairs(owned) do ox:SetMetadata(src, s.slot, cardMeta(src, deptKey, record)) end
        return true, 'Existing card updated (' .. record.card_number .. ').'
    end

    local item = Config.Departments[deptKey].item
    if not ox:Items(item) then
        return false, ("Item '%s' is not registered in ox_inventory. Add it to data/items.lua and restart ox_inventory."):format(item)
    end
    local added, reason = ox:AddItem(src, item, 1, cardMeta(src, deptKey, record))
    if not added then
        return false, reason == 'inventory_full' and 'Inventory is full.' or ('Could not add the card (%s).'):format(tostring(reason))
    end
    return true, 'Issued ' .. record.card_number .. '.'
end

function Items.revoke(src, deptKey)
    local cid = Identity.citizenId(src)
    if not cid then return false end
    local changed = DB.revoke(cid, deptKey)
    for _, s in ipairs(Items.findOwned(src, deptKey, cid)) do
        ox:RemoveItem(src, s.name, s.count, nil, s.slot)
    end
    if Presentation.isActive(src) then Presentation.stop(src) end
    return changed
end

function Items.refresh(src)
    local cid = Identity.citizenId(src)
    if not cid then return end
    for deptKey in pairs(Config.Departments) do
        local record = DB.get(cid, deptKey)
        if record then
            for _, s in ipairs(Items.findOwned(src, deptKey, cid)) do
                ox:SetMetadata(src, s.slot, cardMeta(src, deptKey, record))
            end
        end
    end
    Presentation.refresh(src)
end

local function onUse(deptKey, event, inventory, slot)
    if event ~= 'usingItem' then return end
    local src = inventory.id
    if type(src) ~= 'number' then return false end

    if Presentation.isActive(src) then
        Presentation.stop(src)
        return false
    end

    local slotData = ox:GetSlot(src, slot)
    local cid = Identity.citizenId(src)
    if not slotData or not cid then return false end

    local owner = slotData.metadata and slotData.metadata.owner
    if not owner then
        local dept = Config.Departments[deptKey]
        local player = Identity.getPlayer(src)
        if not (Config.Items.bindUnissuedOnUse and not dept.requireCollar and player and Utils.jobAllowed(dept, player.PlayerData.job.name)) then
            notify(src, 'This card has not been issued to anyone.')
            return false
        end
        local record = DB.issue(cid, deptKey, 'self-bind')
        ox:SetMetadata(src, slot, cardMeta(src, deptKey, record))
    elseif owner ~= cid then
        notify(src, 'This identification does not belong to you.')
        return false
    end

    local ok, reason = Presentation.start(src, deptKey)
    if not ok then notify(src, reason) end
    return false
end

for deptKey, dept in pairs(Config.Departments) do
    exports(dept.item, function(event, _, inventory, slot)
        return onUse(deptKey, event, inventory, slot)
    end)
end

CreateThread(function()
    if Config.Items.transferable then return end
    local filter = {}
    for _, dept in pairs(Config.Departments) do filter[dept.item] = true end
    ox:registerHook('swapItems', function(payload)
        return payload.fromInventory == payload.toInventory
    end, { itemFilter = filter })
end)
