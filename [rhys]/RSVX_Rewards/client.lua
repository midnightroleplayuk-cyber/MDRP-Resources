local tiers = {
    { minutes = 30, cash = 250 },
    { minutes = 60, cash = 600 },
    { minutes = 120, cash = 1500, item = 'lockpick' },
    { minutes = 240, cash = 4000, item = 'advancedlockpick' },
}
local claimedDaily = false

local function notify(text)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandThefeedPostTicker(false, true)
end

RegisterNetEvent('rsvx_rewards:client:tier', function(index)
    local tier = tiers[index]
    if not tier then return end
    TriggerServerEvent('rsvx_rewards:server:addMoney', 'bank', tier.cash)
    if tier.item then TriggerServerEvent('rsvx_rewards:server:giveItem', tier.item, 1) end
    notify(('Playtime reward: %d minutes'):format(tier.minutes))
end)

RegisterNetEvent('rsvx_rewards:client:daily', function(streak)
    if claimedDaily then return end
    claimedDaily = true
    TriggerServerEvent('rsvx_rewards:server:claimDaily', streak)
    notify(('Daily reward claimed. Streak: %d'):format(streak or 1))
end)

RegisterNetEvent('rsvx_rewards:client:reset', function()
    claimedDaily = false
end)
