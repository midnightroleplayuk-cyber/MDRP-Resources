if Sky.Config.inventory ~= "ps" or Sky.Config.framework ~= "qb" then return end

local inventory = exports["ps-inventory"]
local helpers = SkyInventoryHelpers
local slotLimit

local function available()
    if GetResourceState("ps-inventory") ~= "started" then return false end
    if slotLimit == nil then
        -- Classic PS does not expose its slot limit. Read the static value used by AddItem.
        local config = LoadResourceFile("ps-inventory", "config.lua")
        local value = config and ("\n" .. config .. "\n"):match("\n[ \t]*Config%.MaxInventorySlots[ \t]*=[ \t]*(%d+)[ \t]*[\r\n%-]")
        local ok = value and pcall(function() inventory:GetFirstSlotByItem({}, "") end)
        slotLimit = ok and tonumber(value) or false
    end
    return slotLimit and slotLimit > 0 or false
end

AddEventHandler("onResourceStop", function(resource)
    if resource == "ps-inventory" then slotLimit = nil end
end)

local function decaySeconds(name)
    local definition = QBCore.Shared.Items[name:lower()]
    local days = definition and tonumber(definition.decay)
    if days and days > 0 and days < math.huge then return math.tointeger(math.ceil(days * 86400)) end
end

local function readExpiry(item)
    local seconds = decaySeconds(item.name)
    if not seconds then return nil end
    local created = math.tointeger(tonumber(item.created) or 0)
    if not created or created <= 0 then return false end

    local expiresAt = created + seconds
    if item.metadata and tonumber(item.metadata.quality) == 0 then
        return math.min(os.time(), expiresAt)
    end
    return expiresAt
end

local function getFreeSlot(items)
    for slot = 1, slotLimit do
        if not items[slot] then return slot end
    end
end

local function wouldMergeWithDifferentItem(items, name, created, metadata)
    local slot = inventory:GetFirstSlotByItem(items, name)
    local entry = slot and items[slot]
    if not entry or type(entry.info) ~= "table" or entry.info.quality ~= metadata.quality then return false end
    return entry.created ~= created or not helpers.MetadataMatches(entry.info, metadata)
        or not helpers.MetadataMatches(metadata, entry.info)
end

local function addItem(source, name, amount, metadata, expiresAt)
    local slot, created
    if expiresAt then
        local seconds = decaySeconds(name)
        local player = QBCore.Functions.GetPlayer(source)
        if not seconds or not player or not available() then return 0 end

        created = expiresAt - seconds
        metadata = Sky.Table.Clone(metadata or {})
        local percent = 100 - math.ceil((os.time() - created) / seconds * 100)
        metadata.quality = math.min(tonumber(metadata.quality) or 100, math.max(0, percent))

        -- PS stacks by quality. Keep a different timestamp or different item metadata in its own slot.
        local items = player.PlayerData.items
        if wouldMergeWithDifferentItem(items, name, created, metadata) then
            slot = getFreeSlot(items)
            if not slot then return 0 end
        end
    end

    local added = inventory:AddItem(source, name, amount, slot, helpers.NormalizeMetadata(metadata), nil, created)
    if added == true then return amount end
    if added == false then return 0 end
end

Sky.FW.InventoryExpiry = { available = available, read = readExpiry, add = addItem }
