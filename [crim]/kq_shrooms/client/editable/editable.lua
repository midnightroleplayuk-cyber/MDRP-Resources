function IsPlayerUnreachable()
    return UseCache('IsPlayerUnreachable', function()
        local playerPed = PlayerPedId()
        return IsPedInAnyVehicle(playerPed) or IsPedRagdoll(playerPed) or IsEntityDead(playerPed)
    end, 250)
end

function DrawMinigameIntroduction(str)
    AddTextEntry('HelpMsg', str)

    BeginTextCommandDisplayHelp('HelpMsg')
    EndTextCommandDisplayHelp(0, 1, 0, 3000)
end

-- Timecycle used inside the Cellars
Timecycle = {
    active = false,
    name = 'kq_shrooms_cellar',
    values = {
        { 'light_dir_mult', 0.0, 1.0 },
        { 'light_directional_amb_intensity', 0.5, 0.0 },
        { 'light_directional_amb_intensity_mult', 0.35, 0.0 },
        { 'light_directional_amb_bounce_enabled', 0.0, 0.0 },
        { 'light_natural_amb_down_intensity', 0.0, 0.0 },
        { 'light_natural_amb_up_intensity_mult', 0.5, 0.0 },
        { 'light_natural_push', -0.5, 0.0 },
        { 'ssao_inten', 5.56, 0.0 },
        { 'reflection_hdr_mult', 0.4, 0.0 },
        { 'sprite_size', 0.0, 0.0 },
        { 'sprite_brightness', 0.0, 0.0 },
        { 'no_rain', 1.0, 0.0 },
        { 'no_rain_ripples', 1.0, 0.0 },
    },
}

Timecycle.init = function()
    CreateTimecycleModifier(Timecycle.name)
    for k, data in pairs(Timecycle.values) do
        SetTimecycleModifierVar(Timecycle.name, data[1], data[2], data[3])
    end
end

Timecycle.enable = function(transition, strength)
    if Timecycle.active then
        return
    end

    Timecycle.active = true
    SetTransitionTimecycleModifier(Timecycle.name, transition or 16.0)
    SetTimecycleModifierStrength(strength or 1.0)
end

Timecycle.disable = function()
    if not Timecycle.active then
        return
    end

    Timecycle.active = false
    Citizen.CreateThread(function()

        local strength = 0.75
        while strength > 0 do
            strength = strength - 0.01
            SetTimecycleModifierStrength(strength + 0.0)
            Citizen.Wait(3)

            if Timecycle.active then
                return
            end
        end

        ClearTimecycleModifier()
    end)
end

Timecycle.init()

function SetCellarWeather(inside)
    if inside then
        if Config.misc.setWeatherInCellars then
            ClearOverrideWeather()
            ClearWeatherTypePersist()
            SetWeatherTypePersist("CLEAR")
            SetWeatherTypeNow("CLEAR")
            SetWeatherTypeNowPersist("CLEAR")

            TriggerEvent('vSync:toggle', true)
            TriggerEvent('av_weather:freeze', true)
            TriggerEvent('cd_easytime:PauseSync', true)
            TriggerEvent('qb-weathersync:client:DisableSync')
            TriggerEvent('vSync:updateWeather', 'EXTRASUNNY', false)
        end
        SetRainLevel(0.0)
    else
        if Config.misc.setWeatherInCellars then
            TriggerEvent('vSync:toggle', false)
            TriggerEvent('av_weather:freeze', false)
            TriggerEvent('cd_easytime:PauseSync', false)
            TriggerEvent('qb-weathersync:client:EnableSync')
        end
        SetRainLevel(-1.0)
    end
end

function CreateBlip(coords, sprite, color, alpha, scale, message)
    local blip = AddBlipForCoord(coords)

    SetBlipSprite(blip, sprite)
    SetBlipHighDetail(blip, true)
    SetBlipColour(blip, color)
    SetBlipAlpha(blip, alpha)
    SetBlipScale(blip, scale)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(message)
    EndTextCommandSetBlipName(blip)
    SetBlipAsShortRange(blip, true)

    return blip
end

Citizen.CreateThread(function()
    for _, cellar in pairs(Config.cellars or {}) do
        local blip = cellar.blip

        if blip and blip.enabled then
            for _, location in ipairs(cellar.locations or {}) do
                CreateBlip(
                    location.coords,
                    blip.sprite or 496,
                    blip.color or 2,
                    blip.alpha or 255,
                    blip.scale or 0.8,
                    blip.label or 'Grow-op'
                )
            end
        end
    end
end)

function CreateRadiusBlip(coords, radius, color, alpha)
    local blip = AddBlipForRadius(coords, radius)

    SetBlipColour(blip, color)
    SetBlipAlpha(blip, alpha)
    SetBlipHighDetail(blip, false)

    return blip
end

-- Optional map blips at each wild shroom zone
Citizen.CreateThread(function()
    local wild = Config.wildShrooms
    local blip = wild and wild.blip

    if not (wild and wild.enabled and blip and blip.enabled) then
        return
    end

    for _, zone in pairs(wild.zones or {}) do
        if blip.radius and blip.radius.enabled then
            CreateRadiusBlip(
                zone.center,
                zone.radius or 50.0,
                blip.radius.color or blip.color or 2,
                blip.radius.alpha or 80
            )
        end

        CreateBlip(
            zone.center,
            blip.sprite or 496,
            blip.color or 2,
            blip.alpha or 255,
            blip.scale or 0.8,
            blip.label or 'Wild Shrooms'
        )
    end
end)

-- Colour for the whitelisted area blips, reuses the cellar blip colour
local function CellarBlipColour()
    for _, cellar in pairs(Config.cellars or {}) do
        if cellar.blip and cellar.blip.color then
            return cellar.blip.color
        end
    end
    return 5
end

-- Optional blips over the whitelisted placement areas
Citizen.CreateThread(function()
    local areasCfg = Config.placing and Config.placing.checks and Config.placing.checks.whitelistedAreas
    if not (areasCfg and areasCfg.enabled and areasCfg.showBlips) then
        return
    end

    local colour = CellarBlipColour()
    for _, area in pairs(areasCfg.areas or {}) do
        CreateRadiusBlip(area.coords, area.radius, colour, 32)
    end
end)
