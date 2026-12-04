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
    { key = 'FrontDoorOne',   pos = { vector3(-1189.41, -1307.23, 4.2), vector3(-1192.13, -1308.50, 4.2) } },
    { key = 'FrontDoorTwo',   pos = { vector3(-1193.93, -1297.44, 4.2), vector3(-1196.65, -1298.71, 4.2) } },
    { key = 'FrontDoorThree', pos = { vector3(-1206.40, -1319.76, 4.2), vector3(-1203.68, -1318.49, 4.2) } },
    { key = 'FrontDoorFour',  pos = { vector3(-1210.94, -1309.94, 4.2), vector3(-1208.22, -1308.67, 4.2) } },
}

CreateThread(function()
    while true do
        local wait = 500
        local ped = GetEntityCoords(PlayerPedId())
        for _, door in ipairs(doorPoints) do
            for _, p in ipairs(door.pos) do
                local dist = #(ped.xy - p.xy)
                if dist < 15.0 then wait = 0 end
                if Config.Debug then
                    DrawMarker(1, p.x, p.y, p.z - 1.0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 0.5, 255, 120, 0, 150, false, false, 2)
                end
                if dist < 1.5 then
                    ShowHelpText("Press ~INPUT_CONTEXT~ to open the doors.")
                    if IsControlJustReleased(0, 51) then
                        local job = exports.qbx_core:GetPlayerData().job
                        if job and job.name == 'firefighter' then
                            TriggerServerEvent('VespucciFireStation:opendoors', door.key)
                        end
                    end
                end
            end
        end
        Wait(wait)
    end
end)
