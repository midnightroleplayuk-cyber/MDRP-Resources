if IsDuplicityVersion() then return end

if Sky.Config.weather == "native" then
    Sky.Functions.AcquireWeatherOverride = Sky.Functions.CaptureWeatherState
    Sky.Functions.ApplyWeatherOverride = Sky.Functions.ApplyNativeWeatherOverride
    Sky.Functions.ReleaseWeatherOverride = Sky.Functions.RestoreWeatherState
end
