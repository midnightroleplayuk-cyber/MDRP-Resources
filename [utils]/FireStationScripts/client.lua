local usingPole = false
local nearestPole = nil

Citizen.CreateThread(function()
	print()
	print("Created by BKing Development")
	print("shop.bradleyking.xyz")
	print()
	while true do
		if not HasAnimDictLoaded("missrappel") then
			RequestAnimDict("missrappel")
		end

		if not usingPole then
			for name, poleEntry in pairs(Config.PoleLocations) do
				for _, coord in ipairs(poleEntry["Start Locations"]) do
					if Config.Debug then
						DrawMarker(0, coord.x, coord.y, coord.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0, 255, 0, 180, false, false, 2, false, nil, nil, false)
					end
					if #(coord - GetEntityCoords(PlayerPedId())) < Config.DistanceToPole then
						ShowHelpText(Config.Language.UsePole)
						if IsControlJustReleased(0, Config.UsePoleControl) then
							SetEntityCoords(PlayerPedId(), coord.x, coord.y, coord.z, true, true, true, false)
							SetEntityHeading(PlayerPedId(), poleEntry.Heading)
							FreezeEntityPosition(PlayerPedId(), true)
							TaskPlayAnim(PlayerPedId(), "missrappel", "rope_idle", 8.0, 8.0, -1, 2, 1.0, false, false, false)
							nearestPole = poleEntry
							Citizen.Wait(200)
							PoleSlide()
						end
						break
					end
				end
			end
		end
		Citizen.Wait(1)
	end
end)

function PoleSlide()
	Citizen.CreateThread(function()
		usingPole = true
		while usingPole do
			if not IsEntityPlayingAnim(PlayerPedId(), "missrappel", "rope_idle", 3) then
				TaskPlayAnim(PlayerPedId(), "missrappel", "rope_idle", 8.0, 8.0, -1, 2, 1.0, false, false, false)
			end
			local pCoords = GetEntityCoords(PlayerPedId())

			if math.abs(pCoords.z - nearestPole["End Z Coordinate"]) < 0.3 then
				ClearPedTasksImmediately(PlayerPedId())
				usingPole = false
				nearestPole = nil
				FreezeEntityPosition(PlayerPedId(), false)
				SetEntityCollision(PlayerPedId(), true, true)
			else
				local currPos = GetEntityCoords(PlayerPedId())
				FreezeEntityPosition(PlayerPedId(), false)
				SetEntityCollision(PlayerPedId(), false, true)
				SetEntityCoordsNoOffset(PlayerPedId(), currPos.x, currPos.y, currPos.z - Config.PoleSpeed, true, true, true)
			end
			Citizen.Wait(1)
		end
	end)
end

function ShowHelpText(text)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, false, 100)
end

local doorPoints = {
    { key = 'FrontDoorOne',   pos = vector3(-1190.11, -1307.10, 4.21) },
    { key = 'FrontDoorTwo',   pos = vector3(-1192.59, -1301.72, 4.21) },
    { key = 'FrontDoorFour',  pos = vector3(-1210.31, -1309.92, 4.06) },
    { key = 'FrontDoorThree', pos = vector3(-1207.78, -1315.49, 4.08) },
}
-- the locked script's own inside buttons: let those handle E so it never fires twice
local originalPanels = {
    vector3(-1191.38, -1305.31, 4.2), vector3(-1193.835, -1299.97, 4.2),
    vector3(-1206.65, -1316.98, 4.2), vector3(-1209.08, -1311.63, 4.2),
    vector3(-1195.74, -1318.57, 5.2),
}
local zoneRadius = 3.5
local cooldown = 10000
local lastOpen = {}

local function nearOriginalPanel(pos)
    for _, p in ipairs(originalPanels) do
        if #(pos.xy - p.xy) < 2.6 then return true end
    end
    return false
end

CreateThread(function()
    while true do
        local wait = 500
        local ped = GetEntityCoords(PlayerPedId())
        local blocked = nearOriginalPanel(ped)
        for _, door in ipairs(doorPoints) do
            local p = door.pos
            local dist = #(ped.xy - p.xy)
            if dist < 20.0 then wait = 0 end
            if Config.Debug and dist < 20.0 then
                DrawMarker(1, p.x, p.y, p.z - 1.0, 0, 0, 0, 0, 0, 0, zoneRadius * 2, zoneRadius * 2, 0.5, 255, 120, 0, 120, false, false, 2)
            end
            if dist < zoneRadius and not blocked then
                ShowHelpText("Press ~INPUT_CONTEXT~ to open the doors.")
                DisableControlAction(0, 86, true)
                if IsControlJustReleased(0, 51) or IsDisabledControlJustReleased(0, 86) then
                    local now = GetGameTimer()
                    local job = exports.qbx_core:GetPlayerData().job
                    if job and job.name == 'fire' and now - (lastOpen[door.key] or 0) > cooldown then
                        lastOpen[door.key] = now
                        TriggerServerEvent('VespucciFireStation:opendoors', door.key)
                    end
                end
            end
        end
        Wait(wait)
    end
end)