-- Base player framework functions
function RemovePlayerMoney(player, amount)
    local success = exports.kq_link:RemovePlayerMoney(player, amount)

    return success
end

function AddPlayerMoney(player, amount)
    local success = exports.kq_link:AddPlayerMoney(player, amount)

    return success
end

function RemovePlayerItem(player, item, amount)
    local success, itemsMetadata = exports.kq_link:RemovePlayerItem(player, item, amount or 1)

    return success, itemsMetadata
end

function GetPlayerItemData(player, item, meta)
    local success = exports.kq_link:GetPlayerItemData(player, item, meta)

    return success
end

function AddPlayerItem(player, item, amount, meta)
    local success = exports.kq_link:AddPlayerItem(player, item, amount or 1, meta)

    return success
end

function AddPlayerItemToFit(player, item, amount, meta)
    local success = exports.kq_link:AddPlayerItemToFit(player, item, amount or 1, meta)

    return success
end


-- License/Admins
function GetPlayerLicense(player)
    return GetPlayerIdentifierByType(player, 'license')
end

function IsPlayerAdmin(player)
    return IsPlayerAceAllowed(player, 'command')
end

-- Cellar access
function CanOpenCellar(player, locationData)
    local passed = {}

    if locationData.jobs then
        local jobs = locationData.jobs

        if type(jobs) ~= 'table' then
            jobs = { jobs }
        end

        local players = exports.kq_link:GetPlayersWithJob(jobs)
        passed[#passed + 1] = table.contains(players, player)
    end

    if locationData.requiredItem then
        passed[#passed + 1] = exports.kq_link:GetPlayerItemCount(player, locationData.requiredItem) > 0
    end

    if #passed == 0 then
        return true
    end

    if locationData.requireBoth then
        for _, ok in ipairs(passed) do
            if not ok then
                return false
            end
        end
        return true
    end

    for _, ok in ipairs(passed) do
        if ok then
            return true
        end
    end

    return false
end

-- Shelf placement via item use
local function OnShelfUse(player)
    local allowed, message = IsAllowedToPlace(player, nil, 'shelf')
    if not allowed then
        TriggerClientEvent('kq_link:client:notify', player, message, 'warning')
        return
    end

    TriggerClientEvent('kq_shrooms:client:enterShelfPlacementMode', player)
end

if Config.items.shelf then
    exports.kq_link:RegisterUsableItem(Config.items.shelf, function(source)
        OnShelfUse(source)
    end)

    -- ox_inventory export hook
    exports('UseShelf', function(event, item, inventory)
        if event == 'usingItem' then
            local player = inventory.id
            OnShelfUse(player)
            return true
        end
    end)
end

-- Table placement via item use
local function OnTableUse(player)
    local allowed, message = IsAllowedToPlace(player, nil, 'table')
    if not allowed then
        TriggerClientEvent('kq_link:client:notify', player, message, 'warning')
        return
    end

    TriggerClientEvent('kq_shrooms:client:enterTablePlacementMode', player)
end

if Config.items.table then
    exports.kq_link:RegisterUsableItem(Config.items.table, function(source)
        OnTableUse(source)
    end)

    -- ox_inventory export hook
    exports('UseTable', function(event, item, inventory)
        if event == 'usingItem' then
            local player = inventory.id
            OnTableUse(player)
            return true
        end
    end)
end

-- Planter placement via item use
local function OnPlanterUse(player)
    local allowed, message = IsAllowedToPlace(player, nil, 'planter')
    if not allowed then
        TriggerClientEvent('kq_link:client:notify', player, message, 'warning')
        return
    end

    TriggerClientEvent('kq_shrooms:client:enterPlanterPlacementMode', player)
end

if Config.items.planter then
    exports.kq_link:RegisterUsableItem(Config.items.planter, function(source)
        OnPlanterUse(source)
    end)

    -- ox_inventory export hook
    exports('UsePlanter', function(event, item, inventory)
        if event == 'usingItem' then
            local player = inventory.id
            OnPlanterUse(player)
            return true
        end
    end)
end

-- Drying rack placement via item use
local function OnDryingRackUse(player)
    local allowed, message = IsAllowedToPlace(player, nil, 'dryingRack')
    if not allowed then
        TriggerClientEvent('kq_link:client:notify', player, message, 'warning')
        return
    end

    TriggerClientEvent('kq_shrooms:client:enterDryingRackPlacementMode', player)
end

if Config.items.dryingRack then
    exports.kq_link:RegisterUsableItem(Config.items.dryingRack, function(source)
        OnDryingRackUse(source)
    end)

    -- ox_inventory export hook
    exports('UseDryingRack', function(event, item, inventory)
        if event == 'usingItem' then
            local player = inventory.id
            OnDryingRackUse(player)
            return true
        end
    end)
end

-- Trip effect for an edible shroom, based on its item name
local function GetShroomEffect(item)
    if item == Config.items.wild then
        return Config.wildShrooms and Config.wildShrooms.effect
    end

    for _, strain in pairs(Config.strains) do
        local shroom = strain.shroom
        if shroom and shroom.driedItem == item then
            return shroom.effect
        end
    end

    return nil
end

local function ConsumeShroom(player, item)
    if not RemovePlayerItem(player, item, 1) then
        return
    end

    TriggerClientEvent('kq_shrooms:client:drugEffect', player, GetShroomEffect(item))
end

local function RegisterEdibleShroom(item)
    if not item then
        return
    end

    exports.kq_link:RegisterUsableItem(item, function(source)
        ConsumeShroom(source, item)
    end)
end

-- Dried shrooms (one per strain) plus the wild shroom
for _, strain in pairs(Config.strains) do
    if strain.shroom then
        RegisterEdibleShroom(strain.shroom.driedItem)
    end
end

RegisterEdibleShroom(Config.items.wild)

-- ox_inventory export hook
exports('ConsumeShroom', function(event, item, inventory)
    if event == 'usingItem' then
        ConsumeShroom(inventory.id, item.name)
        return true
    end
end)

-- Return false to stop a player from doing an action (gate behind a job, level, skill)
-- Everyone is allowed by default
SkillChecks = {
    -- Table: inject spores into a substrate bag
    CanInject = function(player)
        return true
    end,
    -- Shelf: place an inoculated bag to colonize
    CanColonize = function(player)
        return true
    end,
    -- Shelf: collect colonized bags
    CanCollectColonized = function(player)
        return true
    end,
    -- Planter: add soil
    CanAddSoil = function(player)
        return true
    end,
    -- Planter: add colonized bags to start growing
    CanAddSubstrate = function(player)
        return true
    end,
    -- Planter: spray water
    CanSprayWater = function(player)
        return true
    end,
    -- Planter: harvest a grown shroom (also gates entering inspect mode)
    CanHarvest = function(player)
        return true
    end,
    -- Planter: empty used soil
    CanEmptySoil = function(player)
        return true
    end,
    -- Drying rack: load fresh shrooms to dry
    CanLoadRack = function(player)
        return true
    end,
    -- Drying rack: collect dried shrooms (also gates entering inspect mode)
    CanCollectDried = function(player)
        return true
    end,
    -- Wild shrooms: forage/pick a wild shroom bunch
    CanPickWild = function(player)
        return true
    end,
}

-- Called when an action succeeds, they do nothing by default -- hook in XP, unlocks, logging, etc.
Dummy = {
    -- Table
    SporesInjected = function(player, substrate, strain)
        return
    end,
    -- Shelf
    BagPlaced = function(player, substrate, strain)
        return
    end,
    ColonizedCollected = function(player, count)
        return
    end,
    -- Planter
    SoilAdded = function(player)
        return
    end,
    SubstrateAdded = function(player, substrate, strain)
        return
    end,
    WaterSprayed = function(player, count)
        return
    end,
    ShroomHarvested = function(player, strain)
        return
    end,
    SoilEmptied = function(player)
        return
    end,
    -- Drying rack
    ShroomsLoaded = function(player, strain, count)
        return
    end,
    DriedCollected = function(player, count)
        return
    end,
    -- Wild shrooms
    WildShroomPicked = function(player, item, amount)
        return
    end,
}
