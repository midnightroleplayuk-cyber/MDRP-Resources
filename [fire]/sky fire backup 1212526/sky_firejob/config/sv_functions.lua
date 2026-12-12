if not Citizen.Await(SkyJobsReady) then return end

Config.Functions = Config.Functions or {}

-- Server-only dispatch hook for individual fires and missions.
-- context contains title, message, coords, jobs and meta (sourceKey/sourceId/category,
-- plus mission keywordCode, keywordJob, scenarioKey and triggerMode when applicable).
-- source is the initiating player ID, or 0 for missions/server-created fires.
-- Replace the provider call below to forward dispatches to another resource.
-- Return true or a dispatch table on success; false/nil, error_code, error_message on failure.
-- External providers are responsible for their own dispatch lifecycle/cleanup.
-- This code hook is intentionally excluded from /jobconfig.
-- Forwarded to vinewood_firemdt: it is the fire dispatch/MDT, not Sky's built-in dispatch.
Config.Functions.sendDispatch = function(source, context)
    if GetResourceState("vinewood_firemdt") ~= "started" then
        return false, "mdt_not_running", "vinewood_firemdt is not started"
    end

    local c = context.coords
    local id, ref = exports["vinewood_firemdt"]:CreateIncident({
        type = context.title or "Fire",
        priority = "Category 1",
        location = c and ("Grid %d, %d"):format(math.floor(c.x), math.floor(c.y)) or "Unknown",
        coords = c,
        details = context.message or "",
        source = "sky_firejob",
    })
    if not id then
        return false, "mdt_rejected", tostring(ref)
    end
    return true
end
