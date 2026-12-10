local ISLAND_CENTRE = vec3(4840.57, -5174.42, 2.0)
local LOAD_DIST = 2500.0
local UNLOAD_DIST = 2800.0

local active = false

local function setIsland(state)
    active = state
    print('[RSVX_CayoPerico] island', state)
    Citizen.InvokeNative(0x9A9D1BA639675CF1, 'HeistIsland', state)
    Citizen.InvokeNative(0x5E1460624D194A38, state)
    Citizen.InvokeNative(0xF74B1FFA4A15FBEA, state)
    Citizen.InvokeNative(0x53797676AD34A9AA, not state)
    SetScenarioGroupEnabled('Heist_Island_Peds', state)
    SetAudioFlag('PlayerOnDLCHeist4Island', state)
    SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Zones', state, true)
    SetAmbientZoneListStatePersistent('AZL_DLC_Hei4_Island_Disabled_Zones', not state, true)
end

CreateThread(function()
    while true do
        local dist = #(GetEntityCoords(PlayerPedId()) - ISLAND_CENTRE)
        if not active and dist < LOAD_DIST then
            setIsland(true)
        elseif active and dist > UNLOAD_DIST then
            setIsland(false)
        end
        Wait(1500)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and active then
        setIsland(false)
    end
end)
