if Sky.Config.license ~= "ws_license" or Sky.Config.framework ~= "esx" then return end
if not IsDuplicityVersion() then return end

local RESOURCE = "ws_license"
local CALLBACK_TIMEOUT_MS = 5000

local function await_result(operation, ...)
    local result = promise.new()
    local pending = result
    local function settle(response)
        if not pending then return end
        local completed = pending
        pending = nil
        completed:resolve(response)
    end

    local args = table.pack(...)
    args[args.n + 1] = function(value)
        settle({ value = value })
    end
    local provider = exports[RESOURCE]
    provider[operation](provider, table.unpack(args, 1, args.n + 1))

    if pending then
        Citizen.SetTimeout(CALLBACK_TIMEOUT_MS, function()
            settle(false)
        end)
    end
    local response = Citizen.Await(result)
    if not response then
        Sky.Debug("warn", "[sky_base][license] ws_license %s callback timed out", operation)
    end
    return response
end

local function resolve_source(target, operation, license_type)
    local source = Sky.FW.RequireLicenseSource(target, operation, license_type)
    if source and Sky.FW.GetIdentifier(source) == target.identifier then
        return source
    end
end

function Sky.FW.IsLicenseProviderAvailable()
    return GetResourceState(RESOURCE) == "started"
end

function Sky.FW.CheckLicense(target, license_type)
    local source = resolve_source(target, "CheckLicense", license_type)
    if not source then return false end
    local has_license = exports[RESOURCE]:CheckLicense(source, license_type)
    return has_license == true and Sky.FW.GetIdentifier(source) == target.identifier
end

local function update_license(target, license_type, operation, should_have_license)
    local source = resolve_source(target, operation, license_type)
    if not source then return false end
    local provider = exports[RESOURCE]
    if not provider:IsValidLicenseType(license_type) or Sky.FW.GetIdentifier(source) ~= target.identifier then
        return false
    end

    local response = await_result(operation, source, license_type)
    if not response or response.value == false or not Sky.FW.IsLicenseProviderAvailable() then return false end
    if Sky.FW.GetIdentifier(source) ~= target.identifier then return false end

    -- The documented write callback signals completion. Verify the resulting license state.
    local has_license = provider:CheckLicense(source, license_type)
    return has_license == should_have_license and Sky.FW.GetIdentifier(source) == target.identifier
end

function Sky.FW.AddLicense(target, license_type)
    return update_license(target, license_type, "AddLicense", true)
end

function Sky.FW.RemoveLicense(target, license_type)
    return update_license(target, license_type, "RemoveLicense", false)
end

function Sky.FW.GetLicenses(target)
    local source = resolve_source(target, "GetLicenses", "-")
    if not source then return {} end

    local response = await_result("GetPlayerLicenses", source)
    if not response or type(response.value) ~= "table" or not Sky.FW.IsLicenseProviderAvailable() then return {} end
    if Sky.FW.GetIdentifier(source) ~= target.identifier then return {} end

    local licenses = {}
    local provider = exports[RESOURCE]
    for _, entry in pairs(response.value) do
        if type(entry) == "string" then
            licenses[#licenses + 1] = entry
        elseif type(entry) == "table" and type(entry.type) == "string" then
            local status = entry.status
            local active = status == nil or status == true or tonumber(status) == 1
            if active and (not entry.expiration_date or provider:CheckLicense(source, entry.type) == true) then
                licenses[#licenses + 1] = { type = entry.type, label = entry.label }
            end
        end
    end
    return Sky.FW.GetIdentifier(source) == target.identifier and licenses or {}
end

function Sky.FW.GetLicenseCatalog()
    local types = exports[RESOURCE]:GetLicenseTypes()
    return type(types) == "table" and types or {}
end
