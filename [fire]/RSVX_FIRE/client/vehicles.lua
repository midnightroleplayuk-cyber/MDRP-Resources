local applianceBlips = {}

local function setFuel(veh, fuel)
    local res = Config.Resources.fuel
    if res and GetResourceState(res) == 'started' then
        local ok = pcall(function() exports[res]:SetFuel(veh, fuel) end)
        if ok then return end
    end
    Entity(veh).state:set('fuel', fuel, true)
    SetVehicleFuelLevel(veh, fuel + 0.0)
end

function FR.OpenGarage(stationId)
    local list = lib.callback.await('rsvx_fire:garage:list', false, stationId)
    local opts = {}
    for _, a in ipairs(list or {}) do
        opts[#opts + 1] = {
            title = a.label, icon = a.locked and 'lock' or 'truck-front', disabled = a.locked,
            description = a.locked and ('Requires %s%s'):format(Config.Grades[a.minGrade], a.qualification and (' and ' .. a.qualification) or '') or nil,
            onSelect = function()
                local ok, info = lib.callback.await('rsvx_fire:garage:spawn', false, stationId, a.key)
                if not ok then return FR.Notify(info or 'Unable to book out appliance.', 'error') end
                local timeout = GetGameTimer() + 5000
                while not NetworkDoesNetworkIdExist(info.net) and GetGameTimer() < timeout do Wait(50) end
                local veh = NetToVeh(info.net)
                timeout = GetGameTimer() + 5000
                while (veh == 0 or not DoesEntityExist(veh)) and GetGameTimer() < timeout do
                    Wait(50)
                    veh = NetToVeh(info.net)
                end
                if veh == 0 then return end
                FR.RequestControl(veh)
                SetVehicleModKit(veh, 0)
                SetVehicleLivery(veh, info.livery or 0)
                for id, on in pairs(info.extras or {}) do SetVehicleExtra(veh, tonumber(id), not on) end
                SetVehicleBodyHealth(veh, info.body + 0.0)
                SetVehicleEngineHealth(veh, info.engine + 0.0)
                SetVehicleDirtLevel(veh, 0.0)
                setFuel(veh, info.fuel)
                TaskWarpPedIntoVehicle(cache.ped, veh, -1)
                FR.Notify(('%s booked out (%s).'):format(a.label, info.plate), 'success')
            end,
        }
    end
    if #opts == 0 then opts[1] = { title = 'No appliances allocated to this station', disabled = true } end
    lib.registerContext({ id = 'rsvx_fire_garage', title = Config.Stations[stationId].label .. ' - appliance bay', options = opts })
    lib.showContext('rsvx_fire_garage')
end

local function stationAt(pos, point)
    for id, st in pairs(Config.Stations) do
        local c = point == 'refill' and st.garage.refill or st.garage.returnPoint
        if #(pos - c) < (point == 'refill' and 8.0 or st.garage.returnRadius) then return id end
    end
end

local function service(veh, kind, label)
    local ok = FR.Timed('rsvx_fire:garage:serviceBegin', 'rsvx_fire:garage:serviceDone', label, { 'mini@repair', 'fixing_a_ped' }, VehToNet(veh), kind)
    if ok then FR.Notify(label .. ' - complete', 'success') end
end

CreateThread(function()
    exports.ox_target:addGlobalVehicle({
        {
            name = 'rsvx_fire_store', icon = 'fa-solid fa-warehouse', label = 'Return appliance to station', distance = 4.0,
            canInteract = function(entity) return FR.onDuty and Entity(entity).state.rsvxAppliance ~= nil and stationAt(GetEntityCoords(entity), 'bay') ~= nil end,
            onSelect = function(data)
                local st = stationAt(GetEntityCoords(data.entity), 'bay')
                local ok, err = lib.callback.await('rsvx_fire:garage:store', false, VehToNet(data.entity), st)
                FR.Notify(ok and 'Appliance returned to station.' or err or 'Unable', ok and 'success' or 'error')
            end,
        },
        {
            name = 'rsvx_fire_refill', icon = 'fa-solid fa-droplet', label = 'Refill tank and restock', distance = 4.0,
            canInteract = function(entity) return FR.Can('station.maintain') and Entity(entity).state.rsvxAppliance ~= nil and stationAt(GetEntityCoords(cache.ped), 'refill') ~= nil end,
            onSelect = function(data) service(data.entity, 'refill', 'Refilling and restocking') end,
        },
        {
            name = 'rsvx_fire_maintain', icon = 'fa-solid fa-screwdriver-wrench', label = 'Service and repair appliance', distance = 4.0,
            canInteract = function(entity) return FR.Can('station.maintain') and Entity(entity).state.rsvxAppliance ~= nil and stationAt(GetEntityCoords(entity), 'bay') ~= nil end,
            onSelect = function(data) service(data.entity, 'maintain', 'Servicing appliance') end,
        },
    })
end)

RegisterNetEvent('rsvx_fire:client:repairVehicle', function(net)
    local veh = FR.NetEntity(net)
    if veh ~= 0 then
        SetVehicleFixed(veh)
        SetVehicleDeformationFixed(veh)
        SetVehicleEngineHealth(veh, 1000.0)
        SetVehicleBodyHealth(veh, 1000.0)
    end
end)

RegisterNetEvent('rsvx_fire:client:appliances', function(list)
    if not FR.onDuty then return end
    local seen = {}
    for _, a in ipairs(list) do
        seen[a.plate] = true
        local b = applianceBlips[a.plate]
        if not b then
            b = AddBlipForCoord(a.x, a.y, 0.0)
            SetBlipSprite(b, 635)
            SetBlipScale(b, 0.75)
            SetBlipAsShortRange(b, false)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(('%s (%s)'):format(a.callsign or a.plate, a.label))
            EndTextCommandSetBlipName(b)
            applianceBlips[a.plate] = b
        end
        SetBlipCoords(b, a.x, a.y, 0.0)
        local col = { available = 2, mobile = 47, on_scene = 1, dealing = 1, returning = 3, unavailable = 40 }
        SetBlipColour(b, col[a.status] or 0)
    end
    for plate, b in pairs(applianceBlips) do
        if not seen[plate] then RemoveBlip(b) applianceBlips[plate] = nil end
    end
end)

AddEventHandler('rsvx_fire:client:offDuty', function()
    for _, b in pairs(applianceBlips) do RemoveBlip(b) end
    applianceBlips = {}
end)
