Photo = {}

local handles = {}

local register = {
    transparent = RegisterPedheadshotTransparent,
    hires = RegisterPedheadshot_3,
    standard = RegisterPedheadshot,
}

function Photo.capture(serverId)
    local player = GetPlayerFromServerId(serverId)
    if player == -1 then return nil end
    local ped = GetPlayerPed(player)
    if ped == 0 or not DoesEntityExist(ped) then return nil end

    Photo.release(serverId)
    local handle = (register[Config.PhotoMode] or RegisterPedheadshot)(ped)
    local timeout = GetGameTimer() + 3000
    while not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle) do
        if GetGameTimer() > timeout then
            UnregisterPedheadshot(handle)
            return nil
        end
        Wait(50)
    end
    handles[serverId] = handle
    local txd = GetPedheadshotTxdString(handle)
    return ('https://nui-img/%s/%s'):format(txd, txd)
end

function Photo.release(serverId)
    local h = handles[serverId]
    if h then
        UnregisterPedheadshot(h)
        handles[serverId] = nil
    end
end

function Photo.releaseAll()
    for id in pairs(handles) do Photo.release(id) end
end
