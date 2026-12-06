local sessions = {}
local lastPhoto = {}
local PREFIX = 'data:image/jpeg;base64,'

local function nearDesk(src, index)
    local desk = Config.IssueDesks[index]
    if not desk then return nil end
    local ped = GetPlayerPed(src)
    if ped == 0 or #(GetEntityCoords(ped) - desk.coords.xyz) > 4.0 then return nil end
    return desk
end

lib.callback.register('RSVX_EmergencyID:issue:start', function(src, index, collar)
    local desk = nearDesk(src, index)
    if not desk then return false, 'You need to be at the desk.' end
    local dept = Config.Departments[desk.dept]
    local player = Identity.getPlayer(src)
    if not player or not Utils.jobAllowed(dept, player.PlayerData.job.name) then
        return false, ('This desk only issues %s identification.'):format(dept.short)
    end

    local cid = player.PlayerData.citizenid
    local record = DB.get(cid, desk.dept)
    if record and record.status == 'revoked' and not Config.IssuePhoto.allowReissueRevoked then
        return false, 'Your identification has been revoked. Speak to command.'
    end

    local now = os.time()
    if lastPhoto[cid] and now - lastPhoto[cid] < Config.IssuePhoto.retakeCooldown then
        return false, 'You have had your photo taken recently. Come back later.'
    end

    local hasCollar = record and record.status == 'active' and record.collar_number
    if dept.requireCollar and not hasCollar then
        collar = Utils.validCollar(collar)
        if not collar then return false, 'needCollar' end
        if DB.collarTaken(desk.dept, collar, cid) then return false, 'Collar number ' .. collar .. ' is already in use.' end
    else
        collar = nil
    end

    sessions[src] = { index = index, dept = desk.dept, collar = collar, expires = now + 60 }
    return true
end)

local function finish(src, photo)
    local session = sessions[src]
    sessions[src] = nil
    if not session or os.time() > session.expires or not nearDesk(src, session.index) then
        return Items.notify(src, 'The photo session expired. Try again.')
    end

    local ok, msg = Items.issue(src, session.dept, 'issue desk', session.collar)
    if not ok then return Items.notify(src, msg) end

    local cid = Identity.citizenId(src)
    if photo then
        DB.setPhotoData(cid, session.dept, photo)
        lastPhoto[cid] = os.time()
    end
    Items.refresh(src)
    Items.notify(src, msg, 'success')
end

RegisterNetEvent('RSVX_EmergencyID:server:issuePhoto', function(photo)
    local src = source
    if type(photo) ~= 'string' or photo:sub(1, #PREFIX) ~= PREFIX or #photo > Config.IssuePhoto.maxBytes
        or not photo:sub(#PREFIX + 1):match('^[%w%+/=]+$') then
        photo = nil
    end
    finish(src, photo)
end)

AddEventHandler('playerDropped', function()
    sessions[source] = nil
end)
