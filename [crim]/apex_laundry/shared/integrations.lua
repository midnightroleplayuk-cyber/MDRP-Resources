--[[
    Apex Laundry — Open-source Integration Points
    ────────────────────────────────────────────────────────────
    EDIT ME. Kept outside build/* and listed in `escrow_ignore`
    so it stays editable forever.

    Use these hooks to route notifications through your own notify
    resource, plug a bespoke target system, change the world
    prompt, plug your gang script (rcore_gangs / apex_gangs / the
    framework's gangs are built in), restrict who can use a
    machine, or sink Discord logs.
    Every function ships with a sensible default — override only
    the ones you need.
]]

Integrations = Integrations or {}

-- ═══════════════════════════════════════════════════════════
-- NOTIFICATIONS
-- ═══════════════════════════════════════════════════════════
local function _detectNotifyProvider()
    local pick = (Config and Config.providers and Config.providers.notify) or 'auto'
    if pick ~= 'auto' then return pick end
    if GetResourceState('apex_notify')   == 'started' then return 'apex_notify' end
    if GetResourceState('ox_lib')         == 'started' then return 'ox_lib'      end
    if GetResourceState('okokNotify')     == 'started' then return 'okok'        end
    if GetResourceState('mythic_notify')  == 'started' then return 'mythic'      end
    if GetResourceState('es_extended')    == 'started' then return 'esx'         end
    if GetResourceState('qb-core')        == 'started' then return 'qb'          end
    if GetResourceState('qbx_core')       == 'started' then return 'qb'          end
    return 'builtin'
end

-- Client-side notify dispatcher. Every client notification funnels
-- through here, so overriding Integrations.OnNotify (or
-- Config.providers.notify) swaps notifications EVERYWHERE at once.
function Integrations.ClientNotify(message, kind, title, duration)
    kind     = kind or 'info'
    title    = title or (Config and Config.notify and Config.notify.title) or 'Laundromat'
    duration = duration or (Config and Config.notify and Config.notify.duration) or 4500
    if Integrations.OnNotify and Integrations.OnNotify(message, kind, title, duration) then
        return
    end
    local provider = _detectNotifyProvider()
    if provider == 'apex_notify' and GetResourceState('apex_notify') == 'started' then
        exports['apex_notify']:Notify(message, kind, title, duration)
    elseif provider == 'ox_lib' and GetResourceState('ox_lib') == 'started' then
        exports.ox_lib:notify({ title = title, description = message, type = kind, duration = duration })
    elseif provider == 'okok' and GetResourceState('okokNotify') == 'started' then
        exports['okokNotify']:Alert(title, message, duration, kind)
    elseif provider == 'mythic' and GetResourceState('mythic_notify') == 'started' then
        exports['mythic_notify']:SendAlert(kind, message, duration)
    elseif provider == 'esx' and GetResourceState('es_extended') == 'started' then
        local ESX = exports['es_extended']:getSharedObject()
        if ESX and ESX.ShowNotification then ESX.ShowNotification(message) end
    elseif provider == 'qb' and (GetResourceState('qb-core') == 'started' or GetResourceState('qbx_core') == 'started') then
        TriggerEvent('QBCore:Notify', message, kind, duration)
    else
        -- Built-in NUI toast (always available).
        SendNUIMessage({
            action  = 'notify',
            payload = {
                title    = title,
                message  = message,
                type     = kind,
                duration = duration,
                position = (Config and Config.notify and Config.notify.position) or 'top-right',
            },
        })
    end
end

-- Signature: src, message, type ('info'|'success'|'warning'|'error'), duration
function Integrations.Notify(src, message, type, duration)
    type     = type or 'info'
    duration = duration or (Config and Config.notify and Config.notify.duration) or 4500
    local title = (Config and Config.notify and Config.notify.title) or 'Laundromat'
    if IsDuplicityVersion() then
        if not src then return end
        TriggerClientEvent('apex_laundry:notify', src, title, message, type, duration)
    else
        Integrations.ClientNotify(message, type, title, duration)
    end
end

-- ═══════════════════════════════════════════════════════════
-- TARGET (client) — for the laundromat machine entity
-- ═══════════════════════════════════════════════════════════
function Integrations.RegisterTargetEntity(entity, label, icon, onSelect)
    if Integrations.OnRegisterTarget
       and Integrations.OnRegisterTarget(entity, label, icon, onSelect) then
        return true
    end
    local pick = (Config and Config.providers and Config.providers.target) or 'auto'
    if pick == 'none' then return false end
    if pick == 'auto' then
        if     GetResourceState('ox_target') == 'started' then pick = 'ox_target'
        elseif GetResourceState('qb-target') == 'started' then pick = 'qb-target'
        elseif GetResourceState('qtarget')   == 'started' then pick = 'qtarget'
        else return false end
    end
    if pick == 'ox_target' then
        exports.ox_target:addLocalEntity(entity, {{
            label = label, icon = icon or 'fa-solid fa-soap',
            onSelect = function() onSelect() end,
            distance = (Config and Config.targetMaxDistance) or 2.0,
        }})
        return true
    elseif pick == 'qb-target' or pick == 'qtarget' then
        exports[pick]:AddTargetEntity(entity, {
            options = {{
                label = label, icon = icon or 'fas fa-soap',
                action = function() onSelect() end,
            }},
            distance = (Config and Config.targetMaxDistance) or 2.0,
        })
        return true
    end
    return false
end

-- ═══════════════════════════════════════════════════════════
-- TEXT UI / 3D INTERACTION PROMPT (client)
-- ═══════════════════════════════════════════════════════════
-- Drives the "[E] Use the machine" prompt when Config.interaction
-- is NOT 'target'. Pick the look with Config.providers.textui.
--   phase = 'enter' | 'frame' (carries sx/sy/scale/onScreen) | 'exit'
local function _detectTextUIProvider()
    local pick = (Config and Config.providers and Config.providers.textui) or 'auto'
    if pick == 'auto' then return 'apex' end
    return pick
end

function Integrations.PromptNeedsScreenPos()
    return _detectTextUIProvider() == 'apex'
end

function Integrations.Prompt(phase, info)
    info = info or {}
    if Integrations.OnPrompt and Integrations.OnPrompt(phase, info) then return end
    local p = _detectTextUIProvider()

    if p == 'ox_lib' and GetResourceState('ox_lib') == 'started' then
        if phase == 'enter' then
            exports.ox_lib:showTextUI(('[%s]  %s'):format(info.key or 'E', info.label or 'Interact'), {
                icon     = info.faIcon or 'soap',
                position = (Config and Config.textui and Config.textui.position) or 'left-center',
            })
        elseif phase == 'exit' then
            exports.ox_lib:hideTextUI()
        end

    elseif p == 'qb' and (GetResourceState('qb-core') == 'started' or GetResourceState('qbx_core') == 'started') then
        if phase == 'enter' then
            exports['qb-core']:DrawText(('[%s] %s'):format(info.key or 'E', info.label or 'Interact'),
                (Config and Config.textui and Config.textui.position) or 'left')
        elseif phase == 'exit' then
            exports['qb-core']:HideText()
        end

    elseif p == 'none' then
        -- no prompt

    else -- 'apex' built-in floating 3D NUI marker
        if phase == 'frame' then
            if info.onScreen then
                SendNUIMessage({
                    action = 'show3DIcon',
                    x = info.sx, y = info.sy, scale = info.scale or 1.0,
                    label = info.label or 'Interact',
                    icon  = info.icon  or 'soap',
                    key   = info.key   or 'E',
                })
            else
                SendNUIMessage({ action = 'hide3DIcon' })
            end
        elseif phase == 'exit' then
            SendNUIMessage({ action = 'hide3DIcon' })
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- OPTIONAL NATIVE GROUND MARKER (client)
-- ═══════════════════════════════════════════════════════════
function Integrations.DrawWorldMarker(coords)
    if Integrations.OnDrawMarker and Integrations.OnDrawMarker(coords) then return end
    local m = (Config and Config.marker) or {}
    if not m.enabled then return end
    local col = m.color or { r = 31, g = 94, b = 255, a = 120 }
    local sz  = m.scale or { x = 1.1, y = 1.1, z = 0.5 }
    DrawMarker(m.type or 1,
        coords.x, coords.y, coords.z - (m.zOffset or 0.98), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
        sz.x, sz.y, sz.z, col.r, col.g, col.b, col.a,
        m.bob or false, false, 2, m.rotate or false, nil, nil, false)
end

-- ═══════════════════════════════════════════════════════════
-- GANGS (server) — feeds the "Gangs" access rule.
-- Pick the system with Config.providers.gangs. Every provider is
-- normalised to ONE shape so the permission check never cares
-- which gang script you run:
--     { provider, name, label, grade, leader, aliases }
--       name    : the key stored in a machine's permission
--       grade   : number (0 = lowest). rcore_gangs has no numeric
--                 ranks → 0 member, 1 privileged (`access`)
--       leader  : true for the gang leader / boss rank
--       aliases : other strings the stored key may match
--                 (rcore: tag + id; QB: label)
-- ═══════════════════════════════════════════════════════════
local function _detectGangProvider()
    local pick = (Config and Config.providers and Config.providers.gangs) or 'auto'
    if pick ~= 'auto' then return pick end
    if GetResourceState('rcore_gangs') == 'started' then return 'rcore_gangs' end
    if GetResourceState('apex_gangs')  == 'started' then return 'apex_gangs'  end
    return 'framework'
end
function Integrations.GangProvider() return _detectGangProvider() end

-- rcore_gangs: exports['rcore_gangs']:GetPlayerGang(src) →
-- { id, tag, name, color, identifier (leader), members, rank, access, superaccess }
local function _rcorePlayerGang(src)
    local ok, g = pcall(function() return exports['rcore_gangs']:GetPlayerGang(src) end)
    if not ok or type(g) ~= 'table' then
        -- some builds expose the lower-case name
        ok, g = pcall(function() return exports['rcore_gangs']:getPlayerGang(src) end)
        if not ok or type(g) ~= 'table' then return nil end
    end
    local gang = g.gang or g
    local leader = g.superaccess == true or gang.superaccess == true
    if not leader and gang.identifier ~= nil and Bridge and Bridge.GetIdentifier then
        -- fall back to "the leader's identifier is mine"
        local mine = Bridge:GetIdentifier(src)
        local lic  = GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'license')
        local lid  = tostring(gang.identifier)
        leader = (mine and lid == tostring(mine)) or (lic and (lid == lic or lid == lic:gsub('^license:', '')))
    end
    local access = g.access == true or gang.access == true or leader
    return {
        provider = 'rcore_gangs',
        name     = tostring(gang.name or gang.tag or gang.id or ''),
        label    = tostring(gang.name or gang.tag or gang.id or ''),
        grade    = leader and 2 or (access and 1 or 0),
        leader   = leader,
        rank     = g.rank or gang.rank,
        aliases  = { gang.tag and tostring(gang.tag), gang.id and tostring(gang.id) },
    }
end

-- apex_gangs: exports.apex_gangs:GetPlayerGang(src) → { gang, label, grade }
local function _apexPlayerGang(src)
    local ok, g = pcall(function() return exports['apex_gangs']:GetPlayerGang(src) end)
    if not ok or type(g) ~= 'table' or not g.gang then return nil end
    local okL, leader = pcall(function() return exports['apex_gangs']:IsLeader(src, g.gang) end)
    return {
        provider = 'apex_gangs',
        name     = tostring(g.gang),
        label    = tostring(g.label or g.gang),
        grade    = tonumber(g.grade) or 0,
        leader   = okL and leader == true,
        aliases  = { g.label and tostring(g.label) },
    }
end

local function _frameworkPlayerGang(src)
    local g = Bridge and Bridge.GetGang and Bridge:GetGang(src)
    if not g then return nil end
    return {
        provider = 'framework',
        name     = g.name, label = g.label or g.name,
        grade    = tonumber(g.grade) or 0,
        leader   = g.isboss == true,
        aliases  = { g.label },
    }
end

-- Override to plug any other gang script: return the normalised
-- table above, or nil when the player is in no gang. Returning
-- `false` means "not handled" → the auto-detected provider runs.
function Integrations.OnGetPlayerGang(src)
    return false
end

function Integrations.GetPlayerGang(src)
    local custom = Integrations.OnGetPlayerGang(src)
    if custom ~= false then return custom end
    local p = _detectGangProvider()
    if p == 'none' or p == 'custom' then return nil end
    if p == 'rcore_gangs' then
        if GetResourceState('rcore_gangs') ~= 'started' then return nil end
        return _rcorePlayerGang(src)
    elseif p == 'apex_gangs' then
        if GetResourceState('apex_gangs') ~= 'started' then return nil end
        return _apexPlayerGang(src)
    end
    return _frameworkPlayerGang(src)
end

-- Gangs offered in the creator / admin "Add gang…" dropdown:
--   { { name, label, grades = { { grade, label } } }, ... }
-- Override OnListGangs to return your own list (return false = not
-- handled). rcore_gangs has no "list every gang" export, so the list
-- is built from the gangs of the players currently ONLINE; the menu
-- also lets the admin type a gang name / tag by hand.
function Integrations.OnListGangs()
    return false
end

local function _rankGrades()
    local out = {}
    for _, r in ipairs((Config and Config.gangRankLabels) or {}) do
        out[#out + 1] = { grade = r.grade, label = r.label }
    end
    if #out == 0 then
        out = { { grade = 0, label = 'Any member' }, { grade = 1, label = 'Privileged rank' }, { grade = 'leader', label = 'Leader only' } }
    end
    return out
end

function Integrations.ListGangs()
    local custom = Integrations.OnListGangs()
    if custom ~= false then return type(custom) == 'table' and custom or {} end
    local p = _detectGangProvider()
    if p == 'none' or p == 'custom' then return {} end

    if p == 'framework' then
        return (Bridge and Bridge.GetGangsList and Bridge:GetGangsList()) or {}
    end

    if p == 'apex_gangs' and GetResourceState('apex_gangs') == 'started' then
        local out, seen = {}, {}
        local ok, list = pcall(function() return exports['apex_gangs']:GetGangs() end)
        if ok and type(list) == 'table' then
            for k, g in pairs(list) do
                local name = (type(g) == 'table' and (g.name or g.gang)) or (type(k) == 'string' and k) or nil
                if name and not seen[name] then
                    seen[name] = true
                    local grades = {}
                    if type(g) == 'table' and type(g.grades) == 'table' then
                        for gk, gd in pairs(g.grades) do
                            grades[#grades + 1] = { grade = tonumber(gk) or tonumber(gd and gd.grade) or 0,
                                                    label = (type(gd) == 'table' and (gd.label or gd.name)) or ('Grade ' .. tostring(gk)) }
                        end
                        table.sort(grades, function(a, b) return a.grade < b.grade end)
                    end
                    if #grades == 0 then grades = _rankGrades() end
                    out[#out + 1] = { name = name, label = (type(g) == 'table' and g.label) or name, grades = grades }
                end
            end
        end
        table.sort(out, function(a, b) return (a.label or '') < (b.label or '') end)
        return out
    end

    -- rcore_gangs (or anything else): derive from online players.
    local out, seen = {}, {}
    for _, sid in ipairs(GetPlayers()) do
        local src = tonumber(sid)
        local g = src and Integrations.GetPlayerGang(src)
        if g and g.name ~= '' and not seen[g.name] then
            seen[g.name] = true
            out[#out + 1] = { name = g.name, label = g.label or g.name, grades = _rankGrades() }
        end
    end
    table.sort(out, function(a, b) return (a.label or '') < (b.label or '') end)
    return out
end

-- Grades offered when the admin TYPES a gang name that is not in the
-- list (rcore_gangs gang that is offline, etc.).
function Integrations.ManualGangGrades()
    local p = _detectGangProvider()
    if p == 'framework' then
        return { { grade = 0, label = 'Any member' }, { grade = 'leader', label = 'Leader only' } }
    end
    return _rankGrades()
end

-- ═══════════════════════════════════════════════════════════
-- ACCESS CONTROL (server) — return false to deny use entirely.
-- Runs IN ADDITION to a machine's permission rule. Useful for
-- "felons only" / job gating on top of the per-machine rule.
-- ═══════════════════════════════════════════════════════════
function Integrations.CanUseMachine(src, identifier, machineId)
    return true
end

-- ═══════════════════════════════════════════════════════════
-- DAILY LIMIT POOL (server) — Config.dailyLimit
-- Return false to use the built-in rule (gang pool, else player /
-- unlimited / blocked per Config.dailyLimit.noGang). Or return your
-- own pool: { key = 'org:mafia', label = 'The Mafia' } (the key is
-- what /laundryadmin daily <target> and the DB use), or the strings
-- 'unlimited' / 'blocked'.
-- Example: group several gangs into one pool, or use an org script.
-- ═══════════════════════════════════════════════════════════
function Integrations.OnDailyScope(src)
    return false
end

-- ═══════════════════════════════════════════════════════════
-- LIFECYCLE HOOKS (server)
-- ═══════════════════════════════════════════════════════════
-- Called after a wash STARTS. tx = { machineId, src, amount, result, cleaners, seconds }
function Integrations.OnWashStarted(tx) end
-- Called after laundered money is COLLECTED. tx = { machineId, src, amount }
function Integrations.OnWashCollected(tx) end
-- Generic log sink (Config.providers.logger = 'custom').
function Integrations.OnLog(payload) end
