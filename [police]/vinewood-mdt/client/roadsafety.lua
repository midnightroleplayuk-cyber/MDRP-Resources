-- rpxroadsafety: its ANPR hits only go to police, so pass each one to the MDT server,
-- which checks it, logs it on the ANPR page and sends back the MDT's ANPR alert.
local C = Config.RoadSafety or {}
if C.enabled == false or C.Alerts == false then return end

RegisterNetEvent((C.resource or 'rpxroadsafety') .. ':client:alert', function(a)
    if type(a) ~= 'table' or type(a.plate) ~= 'string' then return end
    TriggerServerEvent('vinewood-mdt:server:rsAlert', {
        kind = a.kind, plate = a.plate, where = a.where, x = a.x, y = a.y,
    })
end)

-- With the built-in ANPR turned off, client/anpr.lua doesn't run, so show the alert from here.
if Config.ANPR and Config.ANPR.enabled then return end

RegisterNetEvent('vinewood-mdt:client:anprHit', function(hit)
    if type(hit) ~= 'table' then return end
    SendNUIMessage({ action = 'anprHit', hit = hit })
    if hit.coords then
        local blip = AddBlipForCoord(hit.coords.x + 0.0, hit.coords.y + 0.0, (hit.coords.z or 0.0) + 0.0)
        local red = hit.reasons and hit.reasons[1] and hit.reasons[1].level == 'red'
        SetBlipSprite(blip, 225)
        SetBlipColour(blip, red and 1 or 47)
        SetBlipFlashes(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName('ANPR: ' .. tostring(hit.plate))
        EndTextCommandSetBlipName(blip)
        SetTimeout(60000, function() if DoesBlipExist(blip) then RemoveBlip(blip) end end)
    end
end)
