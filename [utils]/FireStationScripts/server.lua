RegisterNetEvent('VespucciFireStation:opendoors', function(key)
    local player = exports.qbx_core:GetPlayer(source)
    if not player or player.PlayerData.job.name ~= 'fire' then return end
    TriggerClientEvent('VespucciFireStation:opendoors', -1, key)
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        TriggerClientEvent('VespucciFireStation:cleardoors', -1)
    end
end)