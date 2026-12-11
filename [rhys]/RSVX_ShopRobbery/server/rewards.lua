Rewards = {}

local function range(min, max)
    min, max = math.floor(tonumber(min) or 0), math.floor(tonumber(max) or 0)
    if max < min then min, max = max, min end
    return math.random(min, max)
end

local function rollPool(pool, out)
    for _, entry in ipairs(pool or {}) do
        if math.random() * 100 <= (tonumber(entry.chance) or 0) then
            local count = range(entry.min or 1, entry.max or 1)
            if count > 0 then out[#out + 1] = { name = entry.name, count = count } end
        end
    end
end

function Rewards.roll(lootName, mult)
    local loot = LootTables[lootName] or LootTables.register_default
    if not loot then return { cash = 0, items = {} } end
    local data = loot.data
    local result = { cash = 0, items = {} }
    if data.type ~= 'item' then
        result.cash = math.floor(range(data.cashMin, data.cashMax) * (mult or 1.0))
    end
    if data.type ~= 'cash' then rollPool(data.items, result.items) end
    rollPool(data.rare, result.items)
    return result
end

function Rewards.give(src, roll, test, coords)
    if test then
        local parts = { ('$%d'):format(roll.cash) }
        for _, it in ipairs(roll.items) do parts[#parts + 1] = ('%dx %s'):format(it.count, it.name) end
        Bridge.notify(src, locale('test_reward', table.concat(parts, ', ')), 'inform', 8000)
        return roll
    end
    local dropped = {}
    if roll.cash > 0 then
        if Config.CashReward.as == 'item' then
            if not Bridge.addItem(src, Config.CashReward.item, 1, { worth = roll.cash }) then
                dropped[#dropped + 1] = { Config.CashReward.item, 1, { worth = roll.cash } }
            end
        else
            Bridge.addMoney(src, roll.cash, 'shop-robbery')
        end
    end
    for _, it in ipairs(roll.items) do
        if Bridge.itemExists(it.name) then
            if not Bridge.addItem(src, it.name, it.count) then
                dropped[#dropped + 1] = { it.name, it.count }
            end
        else
            print(('[%s] loot item "%s" is not registered in ox_inventory, skipped'):format(RESOURCE, it.name))
        end
    end
    if #dropped > 0 and coords then
        exports.ox_inventory:CustomDrop('Loot', dropped, coords)
        Bridge.notify(src, locale('loot_dropped'), 'warning')
    end
    if roll.cash > 0 then Bridge.notify(src, locale('got_cash', roll.cash), 'success') end
    return roll
end

function Rewards.validate(data)
    if type(data) ~= 'table' then return nil, 'invalid' end
    local t = data.type
    if t ~= 'cash' and t ~= 'item' and t ~= 'mixed' then return nil, 'invalid type' end
    local clean = {
        type = t,
        cashMin = math.max(0, math.floor(tonumber(data.cashMin) or 0)),
        cashMax = math.max(0, math.floor(tonumber(data.cashMax) or 0)),
        items = {},
        rare = {},
    }
    for _, key in ipairs({ 'items', 'rare' }) do
        for _, e in ipairs(data[key] or {}) do
            if type(e.name) == 'string' and e.name ~= '' then
                if not Bridge.itemExists(e.name) then return nil, ('unknown item %s'):format(e.name) end
                clean[key][#clean[key] + 1] = {
                    name = e.name,
                    min = math.max(1, math.floor(tonumber(e.min) or 1)),
                    max = math.max(1, math.floor(tonumber(e.max) or 1)),
                    chance = math.min(100, math.max(0, tonumber(e.chance) or 0)),
                }
            end
        end
    end
    return clean
end
