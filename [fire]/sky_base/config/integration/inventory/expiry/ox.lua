-- Qbox's native inventory uses the same Ox slots and expiry representation.
if Sky.Config.inventory ~= "ox" and Sky.Config.inventory ~= "qbox" then return end

local inventory = exports.ox_inventory

local function available()
    return GetResourceState("ox_inventory") == "started"
end

local function readExpiry(item)
    local durability = type(item.metadata) == "table" and item.metadata.durability
    if type(durability) == "number" and durability > 100 then
        return math.tointeger(durability) or false
    end
end

local function addItem(source, name, amount, metadata, expiresAt)
    if expiresAt then
        metadata = Sky.Table.Clone(metadata or {})
        metadata.durability = expiresAt > os.time() and expiresAt or 0
    end
    if not inventory:CanCarryItem(source, name, amount, metadata) then return 0 end

    local added, result = inventory:AddItem(source, name, amount, metadata)
    if added == false then return 0 end
    if added ~= true or type(result) ~= "table" then return nil end
    if result.slot then return amount end

    -- Ox may give only the units that fit when an item does not stack.
    local granted = 0
    for _, slot in ipairs(result) do granted = granted + slot.count end
    if granted > 0 and granted <= amount then return granted end
end

Sky.FW.InventoryExpiry = { available = available, read = readExpiry, add = addItem }
