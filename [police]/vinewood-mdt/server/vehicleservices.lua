-- Bridge to vinewood-vehicleservices (motor insurance on the MID, MOT and vehicle tax / SORN).
-- Everything here is optional: if the resource isn't running, the MDT carries on without it.
VS = {}

local function res()
    local cfg = Config.VehicleServices or {}
    if cfg.enabled == false then return nil end
    for _, name in ipairs({ cfg.resource or 'vinewood-vehicleservices', 'vinewood-motinsurance' }) do
        if GetResourceState(name) == 'started' then return exports[name], name end
    end
end

-- rpxroadsafety is used instead when vinewood-vehicleservices isn't running (server/roadsafety.lua).
local function useRS()
    return not res() and RS and RS.Running() and (Config.RoadSafety or {}).VehicleChecks ~= false
end

function VS.Running()
    local _, name = res()
    if name then return name end
    if useRS() then return RS.Running() end
end

local function call(fn, ...)
    local r = res()
    if not r then return nil end
    local ok, out = pcall(r[fn], r, ...)
    if not ok then
        print(('[vinewood-mdt] vehicleservices %s failed: %s'):format(fn, tostring(out)))
        return nil
    end
    return out
end

--- { insurance = {...}, mot = {...}, tax = {...} } or nil
function VS.Status(plate)
    if useRS() then return RS.Status(plate) end
    return call('GetVehicleStatus', plate)
end

--- { [PLATEKEY] = { insured, insurance, mot, tax } } (keys match ANPR_Key)
function VS.Bulk(plates)
    if not plates or #plates == 0 then return {} end
    local out = useRS() and {} or (call('GetStatusBulk', plates) or {})
    -- rpxroadsafety: tax / insurance / MOT when it's the source, and its stolen / wanted / seized flags either way.
    if RS and RS.Running() then
        for k, e in pairs(RS.Bulk(plates)) do
            if useRS() and e.services then out[k] = e
            elseif out[k] then out[k].rsFlags = e.rsFlags
            elseif #e.rsFlags > 0 then out[k] = { rsFlags = e.rsFlags, flagsOnly = true } end
        end
    end
    return out
end

--- true/false, or nil if vehicleservices isn't running
function VS.InsuredToDrive(plate, cid)
    if useRS() then
        -- rpxroadsafety insures the vehicle, not named drivers.
        local s = RS.Status(plate)
        if s then return s.insurance.status == 'insured' end
        return nil
    end
    return call('IsInsuredToDrive', plate, cid)
end

--- Short status list for tables and pills: { {label, level} }, worst first.
function VS.Flags(s)
    local out = {}
    if not s then return out end
    for _, f in ipairs(s.rsFlags or {}) do
        out[#out + 1] = { label = f.label .. ' (road safety)', level = 'red' }
    end
    if s.flagsOnly then return out end
    local cfg = Config.VehicleServices or {}
    if cfg.ShowInsurance ~= false and not s.insured then
        out[#out + 1] = { label = s.insurance == 'void' and 'Insurance void' or 'No insurance', level = 'red' }
    end
    if cfg.ShowMOT ~= false then
        if s.mot == 'dangerous' then out[#out + 1] = { label = 'MOT fail - dangerous', level = 'red' }
        elseif s.mot ~= 'valid' then out[#out + 1] = { label = 'No MOT', level = 'amber' } end
    end
    if cfg.ShowTax ~= false then
        if s.tax == 'sorn' then out[#out + 1] = { label = 'SORN', level = 'amber' }
        elseif s.tax ~= 'taxed' then out[#out + 1] = { label = 'Untaxed', level = 'amber' } end
    end
    return out
end
