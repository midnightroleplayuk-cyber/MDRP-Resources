local open = false
local testing = false

local allowed = {
    summary = true, getLocation = true, saveLocation = true, deleteLocation = true, duplicate = true,
    teleport = true, reset = true, forceEnd = true, setEnabled = true, emergency = true, policeOverride = true, saveLoot = true,
    deleteLoot = true, export = true, import = true, history = true, audit = true, startTest = true, endTest = true,
}

local function show(data)
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'admin', show = true, data = data })
end

local function hide()
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'admin', show = false })
end

RegisterNetEvent('rsvx_sr:admin:open', function()
    local data = lib.callback.await('rsvx_sr:admin:bootstrap', false)
    if not data then return end
    data.testing = testing
    show(data)
end)

RegisterNUICallback('adminClose', function(_, cb)
    hide()
    cb(true)
end)

RegisterNUICallback('adminCall', function(req, cb)
    if not allowed[req.name] then return cb({ ok = false, error = 'unknown action' }) end
    local args = req.args or {}
    local res, extra = lib.callback.await('rsvx_sr:admin:' .. req.name, false, table.unpack(args, 1, 4))
    if req.name == 'startTest' and res then
        testing = true
        hide()
        Bridge.notify(locale('test_started'), 'inform', 10000)
        SendNUIMessage({ action = 'testHud', show = true, labels = { title = locale('test_hud_title'), hint = locale('test_hud_hint') } })
    elseif req.name == 'endTest' and res then
        testing = false
        SendNUIMessage({ action = 'testHud', show = false })
    end
    cb({ ok = res ~= false and res ~= nil, data = res, extra = extra, error = type(extra) == 'string' and extra or nil })
end)

local function withHidden(fn)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'admin', hidden = true })
    local ok, result = pcall(fn)
    SendNUIMessage({ action = 'admin', hidden = false })
    if open then SetNuiFocus(true, true) end
    if not ok then print(result) return nil end
    return result
end

RegisterNUICallback('place', function(req, cb)
    cb(withHidden(function()
        if req.kind == 'poly' then return Placement.poly() end
        return Placement.single(req.kind, req.model, req.heading)
    end) or false)
end)

RegisterNUICallback('previewZone', function(req, cb)
    withHidden(function() Placement.previewZone(req.zone, 30) end)
    cb(true)
end)

RegisterNUICallback('previewLocation', function(req, cb)
    withHidden(function() Placement.previewLocation(req.def, 45) end)
    cb(true)
end)

RegisterNUICallback('myPosition', function(_, cb)
    local c = GetEntityCoords(cache.ped)
    cb({ x = Utils.round(c.x, 3), y = Utils.round(c.y, 3), z = Utils.round(c.z, 3), w = Utils.round(GetEntityHeading(cache.ped), 2) })
end)

RegisterNUICallback('validModel', function(req, cb)
    local hash = Client.model(req.model)
    cb(hash and IsModelInCdimage(hash) or false)
end)

RegisterNUICallback('copy', function(req, cb)
    lib.setClipboard(req.text or '')
    cb(true)
end)

RegisterNetEvent('rsvx_sr:admin:testEnded', function(completed)
    testing = false
    SendNUIMessage({ action = 'testHud', show = false })
    Bridge.notify(completed and locale('test_complete') or locale('test_ended'), 'inform')
end)

CreateThread(function()
    while true do
        if testing then
            local id = 'test_' .. GetPlayerServerId(PlayerId())
            local s = Client.state(id)
            local regs, robbed = 0, 0
            for _, r in ipairs(s.registers or {}) do regs = regs + 1 if r then robbed = robbed + 1 end end
            local safes, looted = 0, 0
            for _, sf in ipairs(s.safes or {}) do safes = safes + 1 if sf.looted then looted = looted + 1 end end
            local codes = {}
            for _, c in ipairs(Client.combos[id] or {}) do codes[#codes + 1] = c.code end
            SendNUIMessage({
                action = 'testHud', show = true,
                state = s.state or '-', registers = ('%d/%d'):format(robbed, regs), safes = ('%d/%d'):format(looted, safes),
                codes = table.concat(codes, ' / '),
            })
            Wait(500)
        else
            Wait(1500)
        end
    end
end)

RegisterCommand('srtestend', function()
    if testing then lib.callback.await('rsvx_sr:admin:endTest', false) end
end, false)
