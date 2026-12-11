-- Relay between the phone page and this resource's server.
-- apex_phone's RegisterAppRPC refuses handlers from other resources (they arrive as function references, not
-- functions), so the page POSTs to https://<this resource>/call and we forward it with a server event.

local pending, nextId = {}, 0

RegisterNUICallback('call', function(data, cb)
    if type(data) ~= 'table' or type(data.name) ~= 'string' then return cb({ error = 'invalid' }) end
    nextId = nextId + 1
    local id = nextId
    pending[id] = cb
    TriggerServerEvent('ndm_goodcivapp:server:call', id, data.name, data.data)
    SetTimeout(12000, function()
        local waiting = pending[id]
        if waiting then
            pending[id] = nil
            waiting({ error = 'timeout' })
        end
    end)
end)

local testing = {}

RegisterNetEvent('ndm_goodcivapp:client:reply', function(id, result)
    if testing[id] then
        testing[id] = nil
        print(('^2[goodcivapp]^7 server answered: %s'):format(json.encode(result)))
        return
    end
    local cb = pending[id]
    if not cb then return end
    pending[id] = nil
    cb(type(result) == 'table' and result or {})
end)

-- /goodcivapp_test (F8 shows the result): checks the client script is running and the server answers
RegisterCommand('goodcivapp_test', function()
    print('^2[goodcivapp]^7 client script is running, asking the server...')
    nextId = nextId + 1
    testing[nextId] = true
    TriggerServerEvent('ndm_goodcivapp:server:call', nextId, 'stats', {})
end, false)

print('^2[goodcivapp]^7 client loaded')
