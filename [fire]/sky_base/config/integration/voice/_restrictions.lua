-- Scoped outgoing voice restrictions. Provider operations stay in their adapters.
local mute_overrides, muffle_overrides = {}, {}
local monitoring = false
local capabilities = Sky.Voice.GetCapabilities

if not IsDuplicityVersion() and Sky.Voice._StartRestrictionClient then
    Sky.Voice._StartRestrictionClient()
end
if IsDuplicityVersion() and Sky.Voice._StartRestrictionServer then
    Sky.Voice._StartRestrictionServer()
end

function Sky.Voice.GetCapabilities()
    local result = capabilities()
    result.playerMuteOverride = IsDuplicityVersion() and Sky.Voice._ReadPlayerMuted ~= nil
    result.playerMuffleOverride = Sky.Voice._MuffleAvailable ~= nil and Sky.Voice._MuffleAvailable()
    return result
end

local function identity(player_source, scope_id)
    if not IsDuplicityVersion() then return nil, "server_only" end
    player_source = tonumber(player_source)
    if not player_source or player_source % 1 ~= 0 or player_source <= 0 or not GetPlayerName(player_source) then
        return nil, "invalid_source"
    end
    if type(scope_id) ~= "string" or #scope_id == 0 or #scope_id > 128 then return nil, "invalid_scope" end
    return player_source
end

local function is_dead(player_source)
    return Sky.FW.GetPlayerState(player_source, "isdead")
        or Sky.FW.GetPlayerState(player_source, "inlaststand")
        or Player(player_source).state.skyAmbulanceDead
end

local function provider_call(operation, ...)
    local ok, result, reason = pcall(operation, ...)
    if not ok then
        Sky.Debug("error", "[sky_base][voice] Restriction provider call failed: " .. tostring(result))
        return false, "provider_error"
    end
    return result, reason
end

local function start_monitor()
    if monitoring then return end
    monitoring = true
    CreateThread(function()
        while next(mute_overrides) do
            for player_source in pairs(mute_overrides) do
                if GetPlayerName(player_source) then
                    local muted = provider_call(Sky.Voice._ReadPlayerMuted, player_source)
                    if muted == false then provider_call(Sky.Voice._WritePlayerMuted, player_source, true) end
                end
            end
            Wait(1000)
        end
        monitoring = false
    end)
end

local function get_override(records, player_source)
    local current = records[tonumber(player_source)]
    if not current then return nil end
    return { scopeId = current.scopeId, ownerResource = current.ownerResource }
end

function Sky.Voice.GetPlayerMuteOverride(player_source)
    return get_override(mute_overrides, player_source)
end

function Sky.Voice.GetPlayerMuffleOverride(player_source)
    return get_override(muffle_overrides, player_source)
end

local function owner(options)
    return GetInvokingResource() or (type(options) == "table" and options.ownerResource) or GetCurrentResourceName()
end

function Sky.Voice.SetPlayerMuteOverride(player_source, scope_id, options)
    local id, reason = identity(player_source, scope_id)
    if not id then return false, reason end
    if not Sky.Voice.GetCapabilities().playerMuteOverride then return false, "unsupported_provider_api" end
    local current = mute_overrides[id]
    local owner_resource = owner(options)
    if current then
        if current.scopeId ~= scope_id or current.ownerResource ~= owner_resource then return false, "override_in_use" end
        return provider_call(Sky.Voice._WritePlayerMuted, id, true)
    end
    local previous, read_error = provider_call(Sky.Voice._ReadPlayerMuted, id)
    if read_error or previous == nil then return false, read_error or "provider_unavailable" end
    local ok, write_error = provider_call(Sky.Voice._WritePlayerMuted, id, true)
    if not ok then
        local rolled_back = provider_call(Sky.Voice._WritePlayerMuted, id, previous)
        if not rolled_back then
            mute_overrides[id] = { scopeId = scope_id, ownerResource = owner_resource, previous = previous }
            start_monitor()
        end
        return false, write_error
    end
    mute_overrides[id] = { scopeId = scope_id, ownerResource = owner_resource, previous = previous }
    start_monitor()
    return true
end

function Sky.Voice.ClearPlayerMuteOverride(player_source, scope_id)
    local id, reason = identity(player_source, scope_id)
    if not id then return false, reason end
    local current = mute_overrides[id]
    if not current then return true end
    if current.scopeId ~= scope_id then return false, "scope_mismatch" end
    local ok, write_error = provider_call(Sky.Voice._WritePlayerMuted, id, current.previous or not not is_dead(id))
    if not ok then return false, write_error end
    mute_overrides[id] = nil
    return true
end

function Sky.Voice.SetPlayerMuffleOverride(player_source, scope_id, options)
    local id, reason = identity(player_source, scope_id)
    if not id then return false, reason end
    if not Sky.Voice.GetCapabilities().playerMuffleOverride then return false, "unsupported_provider_api" end
    local current, owner_resource = muffle_overrides[id], owner(options)
    if current and (current.scopeId ~= scope_id or current.ownerResource ~= owner_resource) then return false, "override_in_use" end
    local ok, write_error = provider_call(Sky.Voice._WritePlayerMuffled, id, true)
    if not ok then return false, write_error end
    muffle_overrides[id] = { scopeId = scope_id, ownerResource = owner_resource }
    return true
end

function Sky.Voice.ClearPlayerMuffleOverride(player_source, scope_id)
    local id, reason = identity(player_source, scope_id)
    if not id then return false, reason end
    local current = muffle_overrides[id]
    if not current then return true end
    if current.scopeId ~= scope_id then return false, "scope_mismatch" end
    local ok, write_error = provider_call(Sky.Voice._WritePlayerMuffled, id, false)
    if not ok then return false, write_error end
    muffle_overrides[id] = nil
    return true
end

if IsDuplicityVersion() then
    local ready_at = {}
    RegisterNetEvent("sky_base:voice:clientReady", function()
        local id, now = tonumber(source), GetGameTimer()
        if ready_at[id] and ((now - ready_at[id]) & 0xffffffff) < 1000 then return end
        ready_at[id] = now
        TriggerEvent("sky_base:voice:playerReady", id)
    end)
    AddEventHandler("pma-voice:playerMuted", function(player_source, _, muted)
        local current = mute_overrides[player_source]
        if current then
            current.previous = muted
            if not muted then provider_call(Sky.Voice._WritePlayerMuted, player_source, true) end
        end
    end)
    AddEventHandler("playerDropped", function()
        ready_at[tonumber(source)] = nil
        mute_overrides[tonumber(source)], muffle_overrides[tonumber(source)] = nil, nil
    end)
    AddEventHandler("onResourceStop", function(resource_name)
        if resource_name == Sky.Voice._ProviderResource then
            Sky.Voice._InvalidatePlayerProximityOverrides("provider_unavailable")
        end
    end)
    AddEventHandler("onResourceStop", function(resource_name)
        for _, entry in ipairs({ { mute_overrides, Sky.Voice.ClearPlayerMuteOverride }, { muffle_overrides, Sky.Voice.ClearPlayerMuffleOverride } }) do
            local pending = {}
            for id, state in pairs(entry[1]) do
                if resource_name == GetCurrentResourceName() or resource_name == state.ownerResource then pending[#pending + 1] = id end
            end
            for _, id in ipairs(pending) do entry[2](id, entry[1][id].scopeId) end
        end
    end)
else
    AddEventHandler("onClientResourceStart", function(resource_name)
        if resource_name == Sky.Voice._ProviderResource or resource_name == GetCurrentResourceName() then
            TriggerServerEvent("sky_base:voice:clientReady")
        end
    end)
end
