DB = { ready = false }

CreateThread(function()
    local sql = LoadResourceFile(GetCurrentResourceName(), 'sql/install.sql')
    for statement in sql:gmatch('(.-);') do
        if statement:find('%S') then MySQL.query.await(statement) end
    end
    DB.ready = true
    TriggerEvent('rsvx_fire:server:dbReady')
end)

function DB.Await()
    while not DB.ready do Wait(100) end
end

function DB.Audit(actor, action, details)
    if type(details) == 'table' then details = json.encode(details) end
    MySQL.insert('INSERT INTO rsvx_fire_audit (actor, action, details) VALUES (?, ?, ?)', { actor, action, details })
    if Config.Security.logToConsole then
        print(('[rsvx_fire] %s :: %s :: %s'):format(actor, action, details or ''))
    end
end

function DB.DispatchLog(ref, message)
    MySQL.insert('INSERT INTO rsvx_fire_dispatch_log (incident_ref, message) VALUES (?, ?)', { ref, message })
end

function DB.Decode(s, default)
    if not s or s == '' then return default end
    local ok, v = pcall(json.decode, s)
    return ok and v or default
end
