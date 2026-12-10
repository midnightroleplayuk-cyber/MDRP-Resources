-- Framework bridge (shared part). Lets the script run on kv-core OR QBCore (qb-core / Qbox with its qb-core bridge).
-- Config.Framework = 'auto' | 'kv' | 'qbcore'  (see config.lua)
Bridge = {}

local detected

local function isStarted(res) return GetResourceState(res) == 'started' end

-- Name of the framework in use ('kv' or 'qbcore'). Blocks (inside a thread / script top level) until the framework has started.
function Bridge.Framework()
    if detected then return detected end
    local want = (Config.Framework or 'auto'):lower()
    if want == 'qbox' or want == 'qb' or want == 'qb-core' then want = 'qbcore' end
    local waited = 0
    while not detected do
        if (want == 'auto' or want == 'kv') and isStarted('kv-core') then
            detected = 'kv'
        elseif (want == 'auto' or want == 'qbcore') and (isStarted('qb-core') or isStarted('qbx_core')) then
            detected = 'qbcore'
        else
            Wait(100)
            waited = waited + 100
            if waited == 30000 then
                print(('^1[kv-recycle] still waiting for a framework (Config.Framework = %s). Is kv-core / qb-core started before this resource?^7'):format(want))
            end
        end
    end
    return detected
end

local core
-- The framework core object (what GetCoreObject returns). Same API shape on both frameworks:
-- core.Functions.CreateCallback / TriggerCallback / GetPlayer ...
function Bridge.Core()
    if core then return core end
    if Bridge.Framework() == 'kv' then
        core = exports['kv-core']:GetCoreObject()
    else
        core = exports['qb-core']:GetCoreObject()
    end
    return core
end
