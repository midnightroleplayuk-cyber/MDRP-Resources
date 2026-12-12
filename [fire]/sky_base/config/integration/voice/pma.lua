if Sky.Config.voice ~= "pma" then return end
Sky.Voice._ProviderResource = "pma-voice"

function Sky.Voice._MuffleAvailable()
    local native_audio = GetConvar("voice_useNativeAudio", "false")
    return GetResourceState("pma-voice") == "started" and (native_audio == "true" or native_audio == "1")
end

if IsDuplicityVersion() then
    function Sky.Voice._ReadPlayerMuted(player_source)
        if GetResourceState("pma-voice") ~= "started" then return nil, "provider_unavailable" end
        return not not MumbleIsPlayerMuted(player_source)
    end

    function Sky.Voice._WritePlayerMuted(player_source, muted)
        if GetResourceState("pma-voice") ~= "started" then return false, "provider_unavailable" end
        MumbleSetPlayerMuted(player_source, muted)
        if (not not MumbleIsPlayerMuted(player_source)) ~= muted then return false, "provider_error" end
        return true
    end

    function Sky.Voice._WritePlayerMuffled(player_source, enabled)
        if enabled and Player(player_source).state.submix then return false, "override_in_use" end
        Player(player_source).state:set("skyVoiceMuffled", enabled, true)
        return true
    end

    function Sky.Voice._ApplyPlayerProximityOverride(player_source, range, options)
        local call_ok, ok, reason = pcall(Sky.Cb.TriggerWithTimeout, "sky_base:voice:pmaProximity", player_source, 5000, options.scopeId, range, options.lockUserControl ~= false)
        if not call_ok then return false, "provider_error" end
        return ok, reason
    end

    function Sky.Voice._ClearPlayerProximityOverride(player_source, options)
        if options.playerDropped then return true end
        if options.resourceStop then
            TriggerClientEvent("sky_base:voice:pmaClearProximity", player_source)
            return true
        end
        local call_ok, ok, reason = pcall(Sky.Cb.TriggerWithTimeout, "sky_base:voice:pmaProximity", player_source, 5000)
        if not call_ok then return false, "provider_error" end
        return ok, reason
    end
else
    function Sky.Voice._StartRestrictionClient()
        local scope, submix, muffled, radio, calls = nil, nil, {}, {}, {}
        Sky.Cb.Register("sky_base:voice:pmaProximity", function(scope_id, range, locked)
            if range == nil then
                if not scope then return true end
                local ok, reason = Sky.Voice.ClearProximityOverride(scope)
                if ok then scope = nil end
                return ok, reason
            end
            local next_scope = "server:" .. scope_id
            local ok, reason = Sky.Voice.SetProximityOverride(next_scope, range, { lockUserControl = locked })
            if ok then scope = next_scope end
            return ok, reason
        end)
        RegisterNetEvent("sky_base:voice:pmaClearProximity", function()
            if scope then Sky.Voice.ClearProximityOverride(scope); scope = nil end
        end)

        local function register_submix()
            if submix or not Sky.Voice._MuffleAvailable() then return end
            -- Sky assigns these IDs directly; pma's version-specific custom registry is not needed.
            submix = {}
            for _, route in ipairs({ "proximity", "radio", "call" }) do
                local name = "SkyMuffled_" .. route
                local id = CreateAudioSubmix(name)
                if id == -1 then submix = nil; Sky.Debug("error", "[sky_base][voice] Failed to create muffled submix"); return end
                SetAudioSubmixEffectRadioFx(id, 0)
                SetAudioSubmixEffectParamInt(id, 0, joaat("default"), 1)
                SetAudioSubmixEffectParamFloat(id, 0, joaat("freq_low"), 300.0)
                SetAudioSubmixEffectParamFloat(id, 0, joaat("freq_hi"), 1200.0)
                AddAudioSubmixOutput(id, route == "radio" and CreateAudioSubmix("Radio") or route == "call" and CreateAudioSubmix("Call") or 0)
                submix[route] = id
            end
        end

        local function reconcile(player_source)
            if GetResourceState("pma-voice") ~= "started" then return end
            local state = Player(player_source).state
            local local_call = tonumber(LocalPlayer.state.callChannel) or 0
            local on_call = calls[player_source] or local_call > 0 and local_call == tonumber(state.callChannel)
            if muffled[player_source] then
                register_submix()
                if submix then MumbleSetSubmixForServerId(player_source, submix[on_call and "call" or radio[player_source] and "radio" or "proximity"]) end
            else
                -- Let pma restore its current custom/radio/call mix rather than resetting its volume.
                if state.submix then return end
                local mix = on_call and "Call" or radio[player_source] and "Radio"
                MumbleSetSubmixForServerId(player_source, mix and CreateAudioSubmix(mix) or -1)
            end
        end

        local function after_route(player_source)
            if not muffled[player_source] then return end
            SetTimeout(0, function() reconcile(player_source) end)
            -- pma schedules its own route reset at 250 ms.
            SetTimeout(260, function() if muffled[player_source] then reconcile(player_source) end end)
        end

        AddStateBagChangeHandler("skyVoiceMuffled", nil, function(bag_name, _, value)
            local id = tonumber(bag_name:match("^player:(%d+)$"))
            if not id then return end
            local was_muffled = muffled[id]
            muffled[id] = value == true or nil
            if muffled[id] or was_muffled then reconcile(id) end
        end)
        RegisterNetEvent("pma-voice:setTalkingOnRadio", function(id, active) radio[id] = active; after_route(id) end)
        RegisterNetEvent("pma-voice:addPlayerToCall", function(id) calls[id] = true; after_route(id) end)
        RegisterNetEvent("pma-voice:removePlayerFromCall", function(id)
            if id == GetPlayerServerId(PlayerId()) then calls = {} else calls[id] = nil end
            for player_source in pairs(muffled) do after_route(player_source) end
        end)
        RegisterNetEvent("pma-voice:syncCallData", function(data)
            calls = data
            for id in pairs(muffled) do after_route(id) end
        end)
        RegisterNetEvent("onPlayerDropped", function(id)
            muffled[id], radio[id], calls[id] = nil, nil, nil
        end)
        AddEventHandler("onClientResourceStart", function(resource_name)
            if resource_name ~= "pma-voice" then return end
            register_submix()
            for id in pairs(muffled) do reconcile(id) end
        end)
        AddEventHandler("onClientResourceStop", function(resource_name)
            if resource_name == GetCurrentResourceName() then
                for id in pairs(muffled) do muffled[id] = nil; reconcile(id) end
            end
        end)
        register_submix()
        for _, player in ipairs(GetActivePlayers()) do
            local id = GetPlayerServerId(player)
            if Player(id).state.skyVoiceMuffled then muffled[id] = true; reconcile(id) end
        end
    end
end

local RESOURCE = "pma-voice"
local volume = 1.0
local playback_supported

local function supports_playback()
    if IsDuplicityVersion() then return false end
    if playback_supported == nil then
        if GetResourceState(RESOURCE) ~= "started" then return false end
        -- Older pma forks expose no mute getter. Never replace their private
        -- receive volume and accidentally undo a user's /muteply choice.
        playback_supported = pcall(function() exports[RESOURCE]:isPlayerMuted(0) end)
    end
    return playback_supported
end

local function channel_number(channel_id)
    local numeric_channel = tonumber(channel_id)
    if numeric_channel and numeric_channel > 0 then
        return math.floor(numeric_channel)
    end
    return (math.abs(joaat(tostring(channel_id))) % 999999) + 1
end

if IsDuplicityVersion() then
    function Sky.Voice.SetRadio(source, channel_id)
        exports[RESOURCE]:setPlayerRadio(source, channel_number(channel_id))
        return true
    end

    function Sky.Voice.RemoveRadio(source)
        exports[RESOURCE]:setPlayerRadio(source, 0)
        return true
    end

    function Sky.Voice.GetPlayersInChannel(channel_id)
        local channel = channel_number(channel_id)
        local players = {}
        for _, source in ipairs(GetPlayers()) do
            source = tonumber(source)
            if Player(source).state.radioChannel == channel then
                players[#players + 1] = source
            end
        end
        return players
    end
else
    local assigned_volumes, announcement_sources, radio_senders = {}, {}, {}

    local function routed_volume(player_source, announcement_volume)
        if exports[RESOURCE]:isPlayerMuted(player_source) then return 0.0 end
        local local_state, remote_state = LocalPlayer.state, Player(player_source).state
        local call = tonumber(local_state.callChannel) or 0
        if call > 0 and call == tonumber(remote_state.callChannel) then
            return exports[RESOURCE]:getCallVolume() / 100.0
        end
        local radio = tonumber(local_state.radioChannel) or 0
        if radio_senders[player_source] and radio > 0 and radio == tonumber(remote_state.radioChannel) then
            return exports[RESOURCE]:getRadioVolume() / 100.0
        end
        return announcement_volume
    end

    function Sky.Voice._ApplyAnnouncementVolume(player_source, announcement_volume)
        if GetResourceState(RESOURCE) ~= "started" or not MumbleIsConnected() then return false, "provider_unavailable" end
        if not supports_playback() then return false, "unsupported_provider_api" end
        local ok, provider_error = pcall(function()
            local desired = routed_volume(player_source, announcement_volume)
            local player = GetPlayerFromServerId(player_source)
            local channel = MumbleGetVoiceChannelFromServerId(player_source)
            local talking = player ~= -1 and MumbleIsPlayerTalking(player)
            local now, current = GetGameTimer(), assigned_volumes[player_source]
            -- Cfx only updates an existing audio sink; an early write is not
            -- queued. Reapply on route/speech changes and once per active second.
            if not current or current.volume ~= desired or current.player ~= player
                or current.channel ~= channel or current.talking ~= talking or now - current.at >= 1000 then
                MumbleSetVolumeOverrideByServerId(player_source, desired)
                assigned_volumes[player_source] = { volume = desired, player = player, channel = channel, talking = talking, at = now }
            end
            announcement_sources[player_source] = announcement_volume
        end)
        if not ok then
            Sky.Debug("error", "[sky_base][voice] pma announcement receive volume failed: " .. tostring(provider_error))
            return false, "provider_error"
        end
        return true
    end

    function Sky.Voice._ClearAnnouncementVolume(player_source)
        if announcement_sources[player_source] == nil then return true end
        if GetResourceState(RESOURCE) ~= "started" then return false, "provider_unavailable" end
        local ok, provider_error = pcall(function()
            MumbleSetVolumeOverrideByServerId(player_source, routed_volume(player_source, -1.0))
            assigned_volumes[player_source] = nil
            announcement_sources[player_source] = nil
        end)
        if not ok then
            Sky.Debug("error", "[sky_base][voice] pma announcement receive reset failed: " .. tostring(provider_error))
            return false, "provider_error"
        end
        return true
    end

    Sky.Voice._radioCommands = {
        primary = { resource = RESOURCE, command = "+radiotalk" }
    }

    function Sky.Voice._ApplyProximityOverride(range, options)
        if GetResourceState(RESOURCE) ~= "started" then
            return false, "provider_unavailable"
        end
        local apply_attempted = false
        local ok, provider_error = pcall(function()
            apply_attempted = true
            exports[RESOURCE]:overrideProximityRange(
                range,
                options.lockUserControl ~= false
            )
        end)
        if not ok then
            local rollback_ok = false
            local rollback_error = nil
            if apply_attempted and GetResourceState(RESOURCE) == "started" then
                rollback_ok, rollback_error = pcall(function()
                    exports[RESOURCE]:clearProximityOverride()
                end)
            end
            Sky.Debug("error", "[sky_base][voice] pma proximity override failed: " .. tostring(provider_error))
            if apply_attempted and not rollback_ok then
                Sky.Debug(
                    "error",
                    "[sky_base][voice] pma proximity rollback failed: "
                        .. tostring(rollback_error or "provider unavailable")
                )
            end
            return false, "provider_error"
        end
        return true
    end

    function Sky.Voice._ClearProximityOverride()
        if GetResourceState(RESOURCE) ~= "started" then
            return false, "provider_unavailable"
        end
        local ok, provider_error = pcall(function()
            exports[RESOURCE]:clearProximityOverride()
        end)
        if not ok then
            Sky.Debug("error", "[sky_base][voice] pma proximity reset failed: " .. tostring(provider_error))
            return false, "provider_error"
        end
        return true
    end

    function Sky.Voice._ApplyAnnouncementOverride(range, options)
        if GetResourceState(RESOURCE) ~= "started" then
            return false, "provider_unavailable"
        end
        if options.speakerPlayback and not supports_playback() then return false, "unsupported_provider_api" end
        -- Older pma releases build recipients from their configured voice mode,
        -- not the overridden talk range. Own both parts for this scoped session.
        local target_range = GetConvar("voice_useNativeAudio", "false") == "true" and range * 3.0 or range
        local coords, sampled_at
        local ok, provider_error = pcall(function()
            exports[RESOURCE]:overrideProximityCheck(options.recipientCheck or function(player)
                local now = GetGameTimer()
                if sampled_at ~= now then
                    coords, sampled_at = GetEntityCoords(PlayerPedId()), now
                end
                return #(coords - GetEntityCoords(GetPlayerPed(player))) < target_range
            end)
            exports[RESOURCE]:overrideProximityRange(range, true)
        end)
        if not ok then
            local rollback_ok, rollback_error = pcall(function()
                exports[RESOURCE]:resetProximityCheck()
                exports[RESOURCE]:clearProximityOverride()
            end)
            Sky.Debug("error", "[sky_base][voice] pma announcement override failed: " .. tostring(provider_error))
            if not rollback_ok then
                Sky.Debug("error", "[sky_base][voice] pma announcement rollback failed: " .. tostring(rollback_error))
            end
            return false, "provider_error"
        end
        return true
    end

    function Sky.Voice._ClearAnnouncementOverride()
        if GetResourceState(RESOURCE) ~= "started" then
            return false, "provider_unavailable"
        end
        local ok, provider_error = pcall(function()
            exports[RESOURCE]:resetProximityCheck()
            exports[RESOURCE]:clearProximityOverride()
        end)
        if not ok then
            Sky.Debug("error", "[sky_base][voice] pma announcement reset failed: " .. tostring(provider_error))
            return false, "provider_error"
        end
        return true
    end

    AddEventHandler("onClientResourceStop", function(resource_name)
        if resource_name == RESOURCE then
            if next(announcement_sources) and MumbleIsConnected() then
                for player_source in pairs(announcement_sources) do
                    MumbleSetVolumeOverrideByServerId(player_source, -1.0)
                end
            end
            playback_supported = nil
            assigned_volumes, announcement_sources, radio_senders = {}, {}, {}
            Sky.Voice._InvalidateAnnouncementVolumes("provider_unavailable")
            Sky.Voice._InvalidateProximityOverride("provider_unavailable")
        end
    end)

    AddEventHandler("mumbleDisconnected", function()
        assigned_volumes, announcement_sources, radio_senders = {}, {}, {}
        Sky.Voice._InvalidateAnnouncementVolumes("provider_unavailable")
    end)

    AddEventHandler("pma-voice:radioActive", function(active)
        TriggerEvent("sky_base:voice:radioActive", active == true)
    end)

    RegisterNetEvent("pma-voice:setTalkingOnRadio", function(source, active)
        source = tonumber(source)
        if source then radio_senders[source], assigned_volumes[source] = active == true, nil end
        if source == GetPlayerServerId(PlayerId()) then return end
        TriggerEvent("sky_base:voice:radioPeerActive", source, active == true)
    end)

    RegisterNetEvent("pma-voice:syncRadioData", function(members)
        radio_senders = {}
        for member_source, active in pairs(members or {}) do
            local player_source = tonumber(member_source)
            if player_source then radio_senders[player_source], assigned_volumes[player_source] = active == true, nil end
        end
    end)

    RegisterNetEvent("pma-voice:removePlayerFromRadio", function(player_source)
        player_source = tonumber(player_source)
        if player_source then radio_senders[player_source], assigned_volumes[player_source] = nil, nil end
    end)

    for _, event_name in ipairs({ "pma-voice:setTalkingOnCall", "pma-voice:addPlayerToCall", "pma-voice:removePlayerFromCall" }) do
        RegisterNetEvent(event_name, function(player_source)
            player_source = tonumber(player_source)
            if player_source then assigned_volumes[player_source] = nil end
        end)
    end

    RegisterNetEvent("pma-voice:syncCallData", function()
        assigned_volumes = {}
    end)

    function Sky.Voice.GetAnnouncementState()
        return { ready = GetResourceState(RESOURCE) == "started" and MumbleIsConnected(),
            muted = LocalPlayer.state.pmaVoiceSelfMuted and true or false }
    end

    function Sky.Voice.SetRadioChannel(channel_id)
        exports[RESOURCE]:setVoiceProperty("micClicks", Sky.Config.voiceRadioSounds.enabled)
        exports[RESOURCE]:setMicClickOnVolume(Sky.Config.voiceRadioSounds.transmitStartVolume)
        exports[RESOURCE]:setMicClickOffVolume(Sky.Config.voiceRadioSounds.transmitEndVolume)
        exports[RESOURCE]:setRadioChannel(channel_number(channel_id))
        return true
    end

    function Sky.Voice.GetRadioVolume()
        return volume
    end

    function Sky.Voice.SetRadioVolume(value)
        volume = math.max(0.0, math.min(1.0, tonumber(value) or 1.0))
        exports[RESOURCE]:setRadioVolume(math.floor(volume * 100 + 0.5))
        return true
    end
end

function Sky.Voice.GetCapabilities()
    return {
        provider = "pma",
        volume = true,
        multiChannel = false,
        radioActivity = true,
        proximityOverride = true,
        playerProximityOverride = IsDuplicityVersion(),
        announcementOverride = not IsDuplicityVersion(),
        announcementMode = "pma_pa",
        announcementHandsFree = not IsDuplicityVersion(),
        announcementServer = false,
        announcementPlayback = not IsDuplicityVersion() and supports_playback(),
    }
end
