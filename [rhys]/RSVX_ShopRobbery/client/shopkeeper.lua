local applied = {}

local function loadDict(dict)
    if not dict then return false end
    return pcall(lib.requestAnimDict, dict, 3000)
end

local function setup(ped)
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 46, false)
    SetPedCombatAttributes(ped, 17, false)
    SetPedKeepTask(ped, true)
    SetPedDiesWhenInjured(ped, false)
    SetPedCanRagdollFromPlayerImpact(ped, false)
    SetEntityInvincible(ped, false)
    SetPedConfigFlag(ped, 251, true)
end

local function idle(ped, loc)
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, true)
    local c = loc.ped.coords
    SetEntityCoords(ped, c.x, c.y, c.z - 1.0, false, false, false, false)
    SetEntityHeading(ped, c.w or 0.0)
    if loc.ped.anim and loadDict(loc.ped.anim.dict) then
        TaskPlayAnim(ped, loc.ped.anim.dict, loc.ped.anim.clip, 8.0, -8.0, -1, 1, 0, false, false, false)
    elseif loc.ped.scenario then
        TaskStartScenarioInPlace(ped, loc.ped.scenario, 0, true)
    end
end

local moods = {}

moods[Moods.IDLE] = idle

moods[Moods.HANDS] = function(ped, _, seed)
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, true)
    local list = Config.Shopkeeper.fearAnims
    local a = list[(seed % #list) + 1]
    if loadDict(a.dict) then TaskPlayAnim(ped, a.dict, a.clip, 4.0, -4.0, -1, a.flag, 0, false, false, false) end
end

moods[Moods.COWER] = function(ped)
    local a = Config.Shopkeeper.cowerAnim
    FreezeEntityPosition(ped, true)
    if loadDict(a.dict) then TaskPlayAnim(ped, a.dict, a.clip, 4.0, -4.0, -1, a.flag, 0, false, false, false) end
end

moods[Moods.REFUSE] = function(ped)
    local dict = 'gestures@m@standing@casual'
    if loadDict(dict) then TaskPlayAnim(ped, dict, 'gesture_no_way', 4.0, -4.0, 2500, 48, 0, false, false, false) end
end

moods[Moods.FLEE] = function(ped)
    FreezeEntityPosition(ped, false)
    ClearPedTasksImmediately(ped)
    SetBlockingOfNonTemporaryEvents(ped, false)
    TaskSmartFleePed(ped, cache.ped, 120.0, -1, false, false)
end

local function locationFor(ped)
    local id = Entity(ped).state.rsvxShop
    return id, id and Client.locations[id]
end

local function apply(ped)
    if not DoesEntityExist(ped) or IsEntityDead(ped) or not NetworkHasControlOfEntity(ped) then return end
    local id, loc = locationFor(ped)
    if not loc then return end
    local m = Entity(ped).state.rsvxMood
    if not m then return end
    local key = ('%s:%s'):format(m.mood, m.seed)
    if applied[ped] == key then return end
    if not applied[ped] then setup(ped) end
    applied[ped] = key
    local fn = moods[m.mood]
    if fn then fn(ped, loc, m.seed) end
end

AddStateBagChangeHandler('rsvxMood', nil, function(bagName)
    local ped = GetEntityFromStateBagName(bagName)
    if ped == 0 then return end
    SetTimeout(0, function() apply(ped) end)
end)

local blocking = {}

local function removeOtherClerks(loc, own)
    local spot = Utils.vec3(loc.ped.coords)
    for _, p in ipairs(GetGamePool('CPed')) do
        if p ~= own and not IsPedAPlayer(p) and not Entity(p).state.rsvxShop and #(GetEntityCoords(p) - spot) < 1.5 then
            if IsEntityAMissionEntity(p) then
                SetEntityVisible(p, false, false)
                SetEntityCollision(p, false, false)
            else
                NetworkRequestControlOfEntity(p)
                SetEntityAsMissionEntity(p, true, true)
                DeleteEntity(p)
            end
        end
    end
end

Client.onEnter(function(id, loc)
    local c = loc.ped.coords
    blocking[id] = AddScenarioBlockingArea(c.x - 2.0, c.y - 2.0, c.z - 2.0, c.x + 2.0, c.y + 2.0, c.z + 2.0, false, true, true, true)
    CreateThread(function()
        while Client.current == id do
            local ped = Client.ped(id)
            if ped then
                if not NetworkHasControlOfEntity(ped) then applied[ped] = nil end
                apply(ped)
            end
            removeOtherClerks(loc, ped)
            Wait(1000)
        end
    end)
end)

Client.onExit(function(id)
    if blocking[id] then
        RemoveScenarioBlockingArea(blocking[id], false)
        blocking[id] = nil
    end
end)

RegisterNetEvent('rsvx_sr:speech', function(id, kind)
    if Config.Shopkeeper.customAudio then
        SendNUIMessage({ action = 'sound', name = kind })
        return
    end
    local ped = Client.ped(id)
    local lines = Config.Shopkeeper.speech[kind]
    if not ped or not lines then return end
    PlayPedAmbientSpeechNative(ped, lines[math.random(#lines)], Config.Shopkeeper.speechParams)
end)
