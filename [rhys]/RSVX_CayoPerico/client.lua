local active = false

local function setIsland(state)
    if state == active then return end
    active = state
    SetIslandHopperEnabled('HeistIsland', state)
    SetToggleMinimapHeistIsland(state)
    SetAiGlobalPathNodesType(state and 1 or 0)
    LoadGlobalWaterFile(state and 1 or 0)
    SetScenarioGroupEnabled('Heist_Island_Peds', state)
    SetAudioFlag('PlayerOnDLCHeist4Island', state)
    SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Zones', state, state)
    SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Disabled_Zones', not state, not state)
end

CreateThread(function()
    if Config.AlwaysLoaded then return setIsland(true) end
    while true do
        setIsland(#(GetEntityCoords(cache.ped) - Config.IslandCentre) < Config.LoadDistance)
        Wait(1000)
    end
end)

if Config.Blip.enabled then
    local b = Config.Blip
    local blip = AddBlipForCoord(Config.IslandCentre.x, Config.IslandCentre.y, Config.IslandCentre.z)
    SetBlipSprite(blip, b.sprite)
    SetBlipColour(blip, b.colour)
    SetBlipScale(blip, b.scale)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(b.label)
    EndTextCommandSetBlipName(blip)
end

local function teleport(dest)
    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(0) end
    setIsland(#(dest.xyz - Config.IslandCentre) < Config.LoadDistance or Config.AlwaysLoaded)
    SetEntityCoords(cache.ped, dest.x, dest.y, dest.z, false, false, false, false)
    SetEntityHeading(cache.ped, dest.w)
    while not HasCollisionLoadedAroundEntity(cache.ped) do
        RequestCollisionAtCoord(dest.x, dest.y, dest.z)
        Wait(0)
    end
    DoScreenFadeIn(500)
end

local peds = {}

for _, tp in ipairs(Config.Teleports) do
    local c = tp.ped.coords
    lib.points.new({
        coords = c.xyz,
        distance = 60.0,
        onEnter = function(self)
            lib.requestModel(tp.ped.model)
            self.ped = CreatePed(4, tp.ped.model, c.x, c.y, c.z - 1.0, c.w, false, true)
            FreezeEntityPosition(self.ped, true)
            SetEntityInvincible(self.ped, true)
            SetBlockingOfNonTemporaryEvents(self.ped, true)
            SetModelAsNoLongerNeeded(tp.ped.model)
            peds[#peds + 1] = self.ped
        end,
        onExit = function(self)
            if self.ped and DoesEntityExist(self.ped) then DeleteEntity(self.ped) end
            self.ped = nil
        end,
        nearby = function(self)
            if self.currentDistance < 2.0 then
                if not self.shown then lib.showTextUI('[E] ' .. tp.label); self.shown = true end
                if IsControlJustReleased(0, 38) and not cache.vehicle then teleport(tp.destination) end
            elseif self.shown then
                lib.hideTextUI(); self.shown = false
            end
        end
    })
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, p in ipairs(peds) do if DoesEntityExist(p) then DeleteEntity(p) end end
    setIsland(false)
end)
