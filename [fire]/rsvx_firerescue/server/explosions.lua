-- World explosions (molotovs, vehicles, fuel pumps, gas) open a fire incident where they happened.
local last = 0
local DELIBERATE = { [3] = true }

AddEventHandler('explosionEvent', function(_, ev)
    local E = Config.Explosions
    if not E.enabled or type(ev) ~= 'table' then return end
    local t = E.types[ev.explosionType]
    if not t or not Config.IncidentTypes[t] or os.time() - last < E.cooldown then return end
    local c = vec3(ev.posX + 0.0, ev.posY + 0.0, ev.posZ + 0.0)
    for _, inc in pairs(Incidents.active) do
        if Utils.dist2d(inc.coords, c) < Config.Incidents.minDistance then return end
    end
    last = os.time()
    Incidents.Create({
        type = t, coords = c, origin = 'explosion', by = 'Control', description = 'Explosion reported by callers',
        cause = DELIBERATE[ev.explosionType] and 'deliberate_accelerant' or nil,
    })
end)
