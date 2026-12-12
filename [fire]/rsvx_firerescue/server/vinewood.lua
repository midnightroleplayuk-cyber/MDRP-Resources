-- Vinewood Dispatch: every fire incident is a Vinewood alert, police/ambulance requests go to those services,
-- and fire alerts raised elsewhere (999 calls, vehicle fires) open fire incidents.
VW = {}

local creating = false
local byAlert = {}

local function api()
    local res = Config.Vinewood.resource
    return GetResourceState(res) == 'started' and exports[res] or nil
end

local function call(fn, ...)
    local a = api()
    if not a then return nil end
    local ok, r = pcall(a[fn], a, ...)
    if not ok then print(('[rsvx_fire] vinewood-dispatch %s failed: %s'):format(fn, r)) return nil end
    return r
end

function VW.Running() return api() ~= nil end

local function alert(title, description, priority, services, coords)
    creating = true
    local id = call('CreateAlert', {
        title = title, description = description, code = Config.Vinewood.code,
        priority = math.floor(Utils.clamp(priority or 2, 1, 3)), services = services,
        coords = vec3(coords.x, coords.y, coords.z), blip = Config.Vinewood.blip,
    })
    creating = false
    return id
end

function VW.Incident(inc)
    if inc.vwAlert then byAlert[inc.vwAlert] = inc.id return end
    local services = { 'fire' }
    local d = Config.IncidentTypes[inc.type]
    if inc.kind == 'rtc' or (d.casualties or { 0, 0 })[2] > 0 then services[#services + 1] = 'ambulance' end
    if inc.kind == 'rtc' then services[#services + 1] = 'police' end
    local id = alert(('%s - %s'):format(inc.ref, inc.label), inc.description or inc.label, inc.priority, services, inc.coords)
    if id then
        inc.vwAlert = id
        byAlert[id] = inc.id
    end
end

function VW.Note(inc, text, by)
    if inc.vwAlert and Config.Vinewood.notes then call('AddNote', inc.vwAlert, text, by or 'Fire Control') end
end

function VW.Close(inc)
    if not inc.vwAlert then return end
    byAlert[inc.vwAlert] = nil
    call('CloseAlert', inc.vwAlert)
end

-- Request to another service. Returns the number of that service on duty.
function VW.Request(service, title, message, coords, priority)
    alert(title, message, priority or 2, { service }, coords)
    return tonumber(call('GetOnDutyCount', service)) or 0
end

function VW.OnDuty(service)
    return tonumber(call('GetOnDutyCount', service)) or 0
end

function VW.Respond(inc, src)
    if inc.vwAlert then call('ToggleResponder', inc.vwAlert, src) end
end

local function incidentType(a)
    local text = (tostring(a.title or '') .. ' ' .. tostring(a.description or '')):lower()
    for _, m in ipairs(Config.Vinewood.incomingTypes) do
        for _, word in ipairs(m.match) do
            if text:find(word, 1, true) and Config.IncidentTypes[m.type] then return m.type end
        end
    end
    return Config.Vinewood.defaultType
end

local function hasFire(services)
    for _, s in ipairs(type(services) == 'table' and services or {}) do
        if s == 'fire' then return true end
    end
    return false
end

AddEventHandler('vinewood-dispatch:server:alertCreated', function(a)
    if creating or not Config.Vinewood.linkIncoming or type(a) ~= 'table' or byAlert[a.id] then return end
    if not hasFire(a.services) or not a.coords then return end
    local c = Security.Vec(a.coords)
    if not c then return end
    local inc = Incidents.Create({
        type = incidentType(a), coords = c, origin = 'vinewood', by = 'Control',
        description = a.description or a.title, street = a.street, vwAlert = a.id,
        priority = tonumber(a.priority),
    })
    if not inc and a.id then
        for _, i in pairs(Incidents.active) do
            if Utils.dist2d(i.coords, c) < Config.Incidents.minDistance then
                Incidents.Log(i, 'Further call received: ' .. tostring(a.title or ''), 'Control')
                break
            end
        end
    end
end)

AddEventHandler('vinewood-dispatch:server:alertClosed', function(id)
    local inc = byAlert[id] and Incidents.active[byAlert[id]]
    byAlert[id] = nil
    if inc and not next(inc.attending) then
        inc.vwAlert = nil
        Incidents.Close(inc, 'Control', true)
    end
end)

AddEventHandler('vinewood-dispatch:server:responderAttached', function(id, src)
    local inc = byAlert[id] and Incidents.active[byAlert[id]]
    if inc and Perm.OnDuty(src) then
        local d = Perm.Info(src)
        if inc.attending[d.citizenid] then return end
        Incidents.Attach(src, inc, true)
    end
end)

CreateThread(function()
    DB.Await()
    Wait(2000)
    for _, inc in pairs(Incidents.active) do
        if inc.vwAlert then byAlert[inc.vwAlert] = inc.id end
    end
end)
