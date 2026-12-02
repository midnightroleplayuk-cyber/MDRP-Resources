HelmRules = {}

local byEvent = {}
local u32 = HelmAC.u32
local STRONGEST = { 'ban', 'kick', 'warn' }

function HelmRules.set(list)
    local out = {}
    for _, r in ipairs(list or {}) do
        if type(r) == 'table' and type(r.event) == 'string' and type(r.actions) == 'table' then
            local has = {}
            for _, a in ipairs(r.actions) do has[a] = true end
            out[r.event] = out[r.event] or {}
            table.insert(out[r.event], { id = r.id, name = r.name or 'rule', ast = type(r.ast) == 'table' and r.ast or nil, has = has })
        end
    end
    byEvent = out
end

function HelmRules.has(event) return byEvent[event] ~= nil end

local function lookup(ctx, path)
    local v = ctx
    for key in path:gmatch('[^.]+') do
        if type(v) ~= 'table' then return nil end
        v = v[key]
    end
    return v
end

local function text(v) return tostring(v):lower() end

local function equal(l, r)
    if type(l) == 'boolean' then
        if type(r) == 'boolean' then return l == r end
        if type(r) == 'number' then return l == (r ~= 0) end
        return text(l) == text(r)
    end
    if type(l) == 'number' then
        if type(r) == 'number' then
            -- Model and weapon hashes arrive signed from some events and unsigned from others.
            if math.type(l) == 'integer' and math.type(r) == 'integer' then return u32(l) == u32(r) end
            return l == r
        end
        if type(r) == 'string' then return tostring(l) == r or u32(l) == u32(GetHashKey(r)) end
        if type(r) == 'boolean' then return (l ~= 0) == r end
        return false
    end
    if type(l) == 'string' then return text(l) == text(r) end
    return false
end

local function matchText(l, r, how)
    if type(l) == 'table' then
        for _, item in ipairs(l) do
            if matchText(item, r, how) then return true end
        end
        return false
    end
    if l == nil then return false end
    local a, b = text(l), text(r)
    if b == '' then return false end
    if how == 'contains' then return a:find(b, 1, true) ~= nil end
    if how == 'startswith' then return a:sub(1, #b) == b end
    return a:sub(-#b) == b
end

local function compare(l, cmp, r)
    if cmp == 'contains' or cmp == 'startswith' or cmp == 'endswith' then return matchText(l, r, cmp) end
    if cmp == '==' then
        if type(l) == 'table' then
            for _, item in ipairs(l) do
                if equal(item, r) then return true end
            end
            return false
        end
        return l ~= nil and equal(l, r)
    end
    if cmp == '!=' then return not compare(l, '==', r) end
    local a, b = tonumber(l), tonumber(r)
    if not a or not b then return false end
    if cmp == '>' then return a > b end
    if cmp == '>=' then return a >= b end
    if cmp == '<' then return a < b end
    if cmp == '<=' then return a <= b end
    return false
end

local function eval(node, ctx, depth)
    if type(node) ~= 'table' or depth > 16 then return false end
    local op = node.op
    if op == 'and' then
        for _, a in ipairs(node.args or {}) do
            if not eval(a, ctx, depth + 1) then return false end
        end
        return true
    elseif op == 'or' then
        for _, a in ipairs(node.args or {}) do
            if eval(a, ctx, depth + 1) then return true end
        end
        return false
    elseif op == 'not' then
        return not eval(node.arg, ctx, depth + 1)
    elseif op == 'cmp' then
        return type(node.field) == 'string' and compare(lookup(ctx, node.field), node.cmp, node.value)
    elseif op == 'truthy' then
        local v = type(node.field) == 'string' and lookup(ctx, node.field)
        return v ~= nil and v ~= false and v ~= 0 and v ~= ''
    end
    return false
end
HelmRules.eval = function(ast, ctx) return eval(ast, ctx, 0) end

local function summary(data)
    local out, n = {}, 0
    for k, v in pairs(data) do
        local t = type(v)
        if n < 24 and type(k) == 'string' and (t == 'number' or t == 'boolean' or (t == 'string' and #v <= 120)) then
            out[k] = v
            n = n + 1
        end
    end
    return out
end

function HelmRules.run(event, src, data)
    local rules = byEvent[event]
    if not rules or not HelmAC.active() then return false end
    src = tonumber(src)
    local connecting = event == 'playerConnecting'
    local known = src and src > 0 and (connecting or GetPlayerName(src) ~= nil)
    local ctx = {
        data = data,
        player = known and {
            id = src, name = GetPlayerName(src), license = HelmLicense(src),
            staff = HelmAC.isStaff(src), ping = not connecting and GetPlayerPing(src) or 0,
        } or {},
    }
    local blocked, by = false, nil
    for _, rule in ipairs(rules) do
        local ok, hit = pcall(eval, rule.ast, ctx, 0)
        if rule.ast == nil then ok, hit = true, true end
        if ok and hit then
            if rule.has.block then blocked, by = true, by or rule.name end
            if rule.has.trigger then TriggerEvent('helm:securityRule', rule.name, src, data) end
            if known then
                local action = nil
                if not HelmAC.bypass(src) then
                    for _, a in ipairs(STRONGEST) do
                        if rule.has[a] then action = a break end
                    end
                end
                if not action and rule.has.log then action = rule.has.block and 'block' or 'log' end
                if action then
                    if connecting then
                        action = action == 'ban' and 'ban' or (rule.has.block and 'block' or 'log')
                    end
                    HelmAC.ruleHit(src, rule, action, ('matched the security rule "%s" (%s)'):format(rule.name, event), summary(data))
                end
            end
        end
    end
    return blocked, by
end
