-- Tells Helm's anti-cheat when it is this resource, not a cheat, that teleports, hides or protects a player.
-- Add one line to the resource's fxmanifest.lua, above its other scripts:
--     shared_script '@helm/hook.lua'
if HelmHook then return end
HelmHook = true

local resource = GetCurrentResourceName()
local server = IsDuplicityVersion()
local held, sent, still = {}, {}, {}
local RENEW, SETTLE = 4000, 10000

local function send(target, kind, on)
    if server then
        TriggerEvent('helm:ac:permitLocal', target, kind, on, resource)
    else
        TriggerServerEvent('helm:ac:permit', kind, on, resource)
    end
end

-- on = true: until the script turns it off again. on = false: it just did. on = nil: a one-off, such as a teleport.
local function permit(target, kind, on, slot)
    local id = tostring(target or '') .. ':' .. kind
    local key = id .. ':' .. (slot or kind)
    local now = GetGameTimer()
    if on == false then
        if held[key] then
            held[key], sent[id] = nil, nil
            send(target, kind, false)
        end
        return
    end
    if on then held[key] = held[key] or { target = target, kind = kind, slot = slot or kind, id = id, since = now } end
    if not sent[id] or now - sent[id] >= RENEW then
        sent[id] = now
        send(target, kind, true)
    end
end

local function yes(v) return v ~= nil and v ~= false and v ~= 0 end

local function wrap(name, watch)
    local native = _G[name]
    if type(native) ~= 'function' then return end
    _G[name] = function(...)
        pcall(watch, ...)
        return native(...)
    end
end

if server then
    local function riders(entity)
        local out = {}
        if not entity or not DoesEntityExist(entity) then return out end
        if IsPedAPlayer(entity) then
            out[1] = NetworkGetEntityOwner(entity)
        elseif GetEntityType(entity) == 2 then
            for seat = -1, 6 do
                local ped = GetPedInVehicleSeat(entity, seat)
                if ped and ped ~= 0 and IsPedAPlayer(ped) then out[#out + 1] = NetworkGetEntityOwner(ped) end
            end
        end
        return out
    end
    local function moved(entity)
        for _, src in ipairs(riders(entity)) do
            permit(src, 'teleport')
            permit(src, 'noclip')
        end
    end

    wrap('SetEntityCoords', moved)
    wrap('SetPedIntoVehicle', moved)
    wrap('TaskWarpPedIntoVehicle', moved)
    wrap('SetPlayerInvincible', function(player, toggle)
        local src = tonumber(player)
        if src then permit(src, 'godmode', yes(toggle)) end
    end)

    still.godmode = function(src) return GetPlayerInvincible(src) end
else
    local function me(ped) return ped == PlayerPedId() end
    local function mine(entity)
        local ped = PlayerPedId()
        return entity == ped or (entity ~= 0 and entity == GetVehiclePedIsIn(ped, false))
    end
    local function moved(entity)
        if not mine(entity) then return end
        permit(nil, 'teleport')
        permit(nil, 'noclip')
    end

    wrap('SetEntityCoords', moved)
    wrap('SetEntityCoordsNoOffset', moved)
    wrap('SetPedCoordsKeepVehicle', moved)
    wrap('SetPedIntoVehicle', moved)
    wrap('TaskWarpPedIntoVehicle', moved)
    wrap('StartPlayerTeleport', function() permit(nil, 'teleport') end)
    wrap('NetworkResurrectLocalPlayer', function() permit(nil, 'teleport') end)

    wrap('SetEntityInvincible', function(entity, toggle)
        if me(entity) then permit(nil, 'godmode', yes(toggle), 'invincible')
        elseif mine(entity) then permit(nil, 'vehicle_mods', yes(toggle), 'vehicle_invincible') end
    end)
    wrap('SetEntityCanBeDamaged', function(entity, toggle)
        if me(entity) then permit(nil, 'godmode', not yes(toggle), 'damage')
        elseif mine(entity) then permit(nil, 'vehicle_mods', not yes(toggle), 'vehicle_damage') end
    end)
    for _, name in ipairs({ 'SetPlayerInvincible', 'SetPlayerInvincibleKeepRagdollEnabled' }) do
        wrap(name, function(player, toggle)
            if player == PlayerId() then permit(nil, 'godmode', yes(toggle), name) end
        end)
    end
    wrap('SetEntityProofs', function(entity, bullet, fire, explosion, _, melee)
        if me(entity) then permit(nil, 'godmode', yes(bullet) or yes(fire) or yes(explosion) or yes(melee), 'proofs') end
    end)

    wrap('SetEntityVisible', function(entity, toggle)
        if me(entity) then permit(nil, 'invisible', not yes(toggle), 'visible') end
    end)
    wrap('SetEntityAlpha', function(entity, alpha)
        if me(entity) then permit(nil, 'invisible', (tonumber(alpha) or 255) < 50, 'alpha') end
    end)
    wrap('ResetEntityAlpha', function(entity)
        if me(entity) then permit(nil, 'invisible', false, 'alpha') end
    end)
    wrap('NetworkSetEntityInvisibleToNetwork', function(entity, toggle)
        if me(entity) then permit(nil, 'invisible', yes(toggle), 'network') end
    end)

    for _, name in ipairs({ 'SetEntityCollision', 'SetEntityCompletelyDisableCollision' }) do
        wrap(name, function(entity, toggle)
            if me(entity) then permit(nil, 'noclip', not yes(toggle), name) end
        end)
    end

    for _, name in ipairs({ 'SetRunSprintMultiplierForPlayer', 'SetSwimMultiplierForPlayer' }) do
        wrap(name, function(player, multiplier)
            if player == PlayerId() then permit(nil, 'speed', (tonumber(multiplier) or 1.0) > 1.0, name) end
        end)
    end
    wrap('SetPedMoveRateOverride', function(ped, rate)
        if me(ped) and (tonumber(rate) or 1.0) > 1.0 then permit(nil, 'speed') end
    end)
    wrap('SetSuperJumpThisFrame', function(player)
        if player == PlayerId() then permit(nil, 'superjump') end
    end)

    wrap('NetworkSetInSpectatorMode', function(toggle)
        permit(nil, 'spectate', yes(toggle))
        permit(nil, 'freecam', yes(toggle), 'spectate')
    end)
    wrap('RenderScriptCams', function(render) permit(nil, 'freecam', yes(render), 'cams') end)
    wrap('SetFocusPosAndVel', function() permit(nil, 'freecam', true, 'focus') end)
    wrap('SetFocusEntity', function(entity) permit(nil, 'freecam', not me(entity), 'focus') end)
    wrap('ClearFocus', function() permit(nil, 'freecam', false, 'focus') end)

    wrap('SetNightvision', function(toggle) permit(nil, 'vision', yes(toggle), 'night') end)
    wrap('SetSeethrough', function(toggle) permit(nil, 'vision', yes(toggle), 'thermal') end)

    for _, name in ipairs({ 'SetPlayerWeaponDamageModifier', 'SetPlayerMeleeWeaponDamageModifier', 'SetPlayerVehicleDamageModifier' }) do
        wrap(name, function(player, modifier)
            if player == PlayerId() then permit(nil, 'weapon_damage', (tonumber(modifier) or 1.0) > 1.0, name) end
        end)
    end
    for _, name in ipairs({ 'SetPedInfiniteAmmo', 'SetPedInfiniteAmmoClip' }) do
        wrap(name, function(ped, toggle)
            if me(ped) then permit(nil, 'infinite_ammo', yes(toggle), name) end
        end)
    end

    wrap('SetVehicleCheatPowerIncrease', function(vehicle, value)
        if mine(vehicle) then permit(nil, 'vehicle_mods', (tonumber(value) or 1.0) > 1.0, 'power') end
    end)
    for _, name in ipairs({ 'ModifyVehicleTopSpeed', 'SetVehicleEnginePowerMultiplier' }) do
        wrap(name, function(vehicle)
            if mine(vehicle) then permit(nil, 'vehicle_mods', true, name) end
        end)
    end
    wrap('SetPlayerMaxArmour', function(player, value)
        if player == PlayerId() then permit(nil, 'health', (tonumber(value) or 100) > 100) end
    end)

    still.invincible = function() return GetPlayerInvincible(PlayerId()) end
    still.SetPlayerInvincible, still.SetPlayerInvincibleKeepRagdollEnabled = still.invincible, still.invincible
    still.damage = function() return not GetEntityCanBeDamaged(PlayerPedId()) end
    still.proofs = function()
        local _, bullet, fire, explosion, _, melee = GetEntityProofs(PlayerPedId())
        return yes(bullet) or yes(fire) or yes(explosion) or yes(melee)
    end
    still.visible = function() return not IsEntityVisible(PlayerPedId()) end
    still.alpha = function() return GetEntityAlpha(PlayerPedId()) < 50 end
    still.SetEntityCollision = function() return GetEntityCollisionDisabled(PlayerPedId()) end
    still.spectate = function() return NetworkIsInSpectatorMode() end
    still.night = function() return GetUsingnightvision() end
    still.thermal = function() return GetUsingseethrough() end
    still.vehicle_mods = function() return IsPedInAnyVehicle(PlayerPedId(), false) end
end

-- Keeps a lasting permit alive, and lets it lapse once the game shows the state has ended by some other route.
CreateThread(function()
    while true do
        Wait(RENEW)
        local now = GetGameTimer()
        for key, h in pairs(held) do
            local check = still[h.slot] or still[h.kind]
            local gone = server and not GetPlayerName(h.target)
            if not gone and check and now - h.since > SETTLE then
                local ok, on = pcall(check, h.target)
                gone = ok and not yes(on)
            end
            if gone then
                held[key], sent[h.id] = nil, nil
            else
                sent[h.id] = now
                send(h.target, h.kind, true)
            end
        end
    end
end)
