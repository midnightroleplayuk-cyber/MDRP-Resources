if Sky.Config.inventory ~= "tgiann" then return end

local inventory = exports["tgiann-inventory"]
local clockOrigin

local function available()
    if GetResourceState("tgiann-inventory") ~= "started" then return false end
    if clockOrigin == nil then
        local now = os.time()
        local ok, percent = pcall(function()
            inventory:GetItemDecayTime("bandage")
            return inventory:GetDurabilityPercent(now, 60, now)
        end)
        -- The documented timestamp can represent either creation (100%) or expiry (0%).
        clockOrigin = ok and (percent == 0 or percent == 100) and percent or false
    end
    return clockOrigin ~= false
end

AddEventHandler("onResourceStop", function(resource)
    if resource == "tgiann-inventory" then clockOrigin = nil end
end)

local function expiryOffset(name)
    local seconds = inventory:GetItemDecayTime(name)
    if type(seconds) ~= "number" or seconds <= 0 or seconds >= math.huge then return nil end
    return clockOrigin == 100 and seconds or 0
end

local function readExpiry(item)
    local offset = expiryOffset(item.name)
    if not offset then return nil end
    local timestamp = type(item.metadata) == "table" and math.tointeger(item.metadata.durability)
    if timestamp == 0 then return os.time() end
    if not timestamp or timestamp <= 100 then return false end
    return math.floor(timestamp + offset)
end

local function addItem(source, name, amount, metadata, expiresAt)
    if expiresAt then
        local offset = expiryOffset(name)
        if not offset then return 0 end
        metadata = Sky.Table.Clone(metadata or {})
        metadata.durability = math.floor(expiresAt - offset)
    end
    if not inventory:CanCarryItem(source, name, amount, metadata) then return 0 end
    local added = inventory:AddItem(source, name, amount, nil, metadata)
    if added == true then return amount end
    if added == false then return 0 end
end

Sky.FW.InventoryExpiry = { available = available, read = readExpiry, add = addItem }
