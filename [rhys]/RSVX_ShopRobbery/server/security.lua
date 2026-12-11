Security = {}

local buckets = {}
local tokens = {}

function Security.coords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

function Security.near(src, target, maxDist)
    local c = Security.coords(src)
    if not c or not target then return false end
    return #(c - target) <= (maxDist or Config.Security.interactDistance)
end

function Security.alive(src)
    local ped = GetPlayerPed(src)
    return ped ~= 0 and GetEntityHealth(ped) > 100
end

function Security.flag(src, reason, data)
    local msg = ('[%s] invalid event from %s (%s): %s'):format(RESOURCE, GetPlayerName(src) or '?', src, reason)
    print(msg)
    Webhook.send('Invalid event', ('**%s** (%s)\n%s\n```%s```'):format(GetPlayerName(src) or '?', Bridge.identifier(src), reason, json.encode(data or {})), 15158332)
    if Config.Security.kickOnSevereExploit and data and data.severe then
        DropPlayer(src, 'Invalid robbery event')
    end
end

function Security.rate(src, key)
    local now = GetGameTimer()
    local id = src .. ':' .. key
    local b = buckets[id]
    if not b or now - b.start > Config.Security.rateLimit.window then
        buckets[id] = { start = now, count = 1 }
        return true
    end
    b.count = b.count + 1
    if b.count > Config.Security.rateLimit.max then
        if b.count == Config.Security.rateLimit.max + 1 then Security.flag(src, 'rate limit: ' .. key) end
        return false
    end
    return true
end

function Security.issue(src, kind, data)
    local token = ('%x%x%x'):format(math.random(0, 0xffffff), GetGameTimer(), math.random(0, 0xffffff))
    tokens[token] = { src = src, kind = kind, data = data, issued = os.time(), at = GetGameTimer() }
    return token
end

function Security.consume(src, token, kind)
    local t = type(token) == 'string' and tokens[token]
    if not t then return nil end
    tokens[token] = nil
    if t.src ~= src or t.kind ~= kind or os.time() - t.issued > Config.Security.tokenTtl then return nil end
    return t
end

function Security.revokeFor(src)
    for k, t in pairs(tokens) do
        if t.src == src then tokens[k] = nil end
    end
    for k in pairs(buckets) do
        if k:find('^' .. src .. ':') then buckets[k] = nil end
    end
end

function Security.weaponAllowed(name, loc)
    if not name then return false end
    name = name:upper()
    if lib.table.contains(Config.Weapons.blacklist, name) then return false end
    if lib.table.contains(Config.Weapons.whitelist, name) then return true end
    if name == 'WEAPON_UNARMED' or not name:find('^WEAPON_') then return false end
    local group = WeaponGroups[name] or Config.Weapons.addonGroups[name]
    local groups = loc and loc.settings.weaponGroups
    if groups and #groups > 0 then return group ~= nil and lib.table.contains(groups, group) end
    if Config.Weapons.allowAny then return true end
    return group ~= nil and Config.Weapons.groups[group] == true
end

function Security.armedWith(src, loc)
    local ped = GetPlayerPed(src)
    local selected = GetSelectedPedWeapon(ped)
    if not selected or selected == `WEAPON_UNARMED` then return false end
    local invWeapon = Bridge.currentWeapon(src)
    if not invWeapon or joaat(invWeapon) ~= selected then return false end
    return Security.weaponAllowed(invWeapon, loc)
end

Webhook = {}

function Webhook.send(title, description, colour)
    local url = Config.Optional.webhook
    if not url or url == '' then return end
    PerformHttpRequest(url, function() end, 'POST', json.encode({
        username = Config.Optional.webhookName,
        embeds = { { title = title, description = description, color = colour or 10177535, timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ') } },
    }), { ['Content-Type'] = 'application/json' })
end
