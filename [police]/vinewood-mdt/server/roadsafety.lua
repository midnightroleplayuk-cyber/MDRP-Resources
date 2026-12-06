-- Bridge to rpxroadsafety (speed / ANPR cameras, vehicle tax and insurance, stolen / wanted / seized flags).
-- Everything here is optional: if the resource isn't running, the MDT carries on without it.
RS = {}
local C = Config.RoadSafety or {}

local function res()
    if C.enabled == false then return nil end
    local name = C.resource or 'rpxroadsafety'
    if GetResourceState(name) == 'started' then return exports[name], name end
end

function RS.Running()
    local _, name = res()
    return name
end

local function call(fn, ...)
    local r = res()
    if not r then return nil end
    local ok, out = pcall(r[fn], r, ...)
    if not ok then
        print(('[vinewood-mdt] rpxroadsafety %s failed: %s'):format(fn, tostring(out)))
        return nil
    end
    return out
end

--- Its full vehicle record, or nil.
function RS.Record(plate)
    if type(plate) ~= 'string' or plate == '' then return nil end
    local v = call('GetVehicleRecord', plate)
    return type(v) == 'table' and v or nil
end

local FLAG_LABEL = { stolen = 'Stolen', wanted = 'Wanted', seized = 'Seized' }
local function flagList(v)
    local out = {}
    if C.ShowFlags == false or type(v.flags) ~= 'table' then return out end
    for _, k in ipairs({ 'stolen', 'wanted', 'seized' }) do
        local f = v.flags[k]
        if f then out[#out + 1] = { kind = k, label = FLAG_LABEL[k], reason = type(f) == 'table' and f.reason or nil, by = type(f) == 'table' and f.by or nil } end
    end
    return out
end
RS.FlagList = flagList

local function st(x) return type(x) == 'table' and x[1] or 'none' end
local function dt(x) return type(x) == 'table' and x[2] or nil end

--- Same shape as vinewood-vehicleservices' GetVehicleStatus, for the vehicle record.
function RS.Status(plate)
    if C.VehicleChecks == false then return nil end
    local v = RS.Record(plate)
    if not v or v.owned == false then return nil end
    local ins, mot, tax = st(v.ins), st(v.mot), st(v.tax)
    return {
        insurance = { status = ins == 'valid' and 'insured' or ins, expires = dt(v.ins) },
        mot = { status = mot, expires = mot == 'valid' and dt(v.mot) or nil },
        tax = { status = tax == 'valid' and 'taxed' or (tax == 'expired' and 'untaxed' or tax), expires = dt(v.tax) },
        source = 'rpxroadsafety',
    }
end

--- Same shape as vinewood-vehicleservices' GetStatusBulk: { [PLATEKEY] = { insured, insurance, mot, tax, rsFlags } }
function RS.Bulk(plates)
    local out = {}
    for i, p in ipairs(plates or {}) do
        if i > 40 then break end
        local v = RS.Record(p)
        if v then
            local e = { rsFlags = flagList(v) }
            if C.VehicleChecks ~= false and v.owned ~= false then
                local ins, mot, tax = st(v.ins), st(v.mot), st(v.tax)
                e.insured = ins == 'valid'
                e.insurance = ins == 'valid' and 'insured' or ins
                e.mot = (mot == 'valid' or mot == 'exempt') and 'valid' or mot
                e.tax = tax == 'valid' and 'taxed' or 'untaxed'
                e.services = true
            end
            out[ANPR_Key(p)] = e
        end
    end
    return out
end

--- Set a flag ('stolen' | 'wanted' | 'seized'). Permission checks are done by the MDT first.
function RS.SetFlag(plate, flag, reason, by)
    if C.SyncFlags == false or not RS.Running() then return end
    call('SetVehicleFlag', plate, flag, tostring(reason or 'Set on the MDT'):sub(1, 160), tostring(by or 'MDT'):sub(1, 80))
end

--- Camera by id, for fine locations.
function RS.Camera(id)
    for _, c in ipairs(call('GetCameras') or {}) do
        if c.id == id then return c end
    end
end
