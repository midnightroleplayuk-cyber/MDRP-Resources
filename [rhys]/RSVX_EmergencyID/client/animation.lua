Anim = {}

local prop
local current

local function loadDict(dict)
    if not DoesAnimDictExist(dict) then return false end
    return pcall(lib.requestAnimDict, dict, 3000)
end

local function play(stage, flag)
    if not stage or not loadDict(stage.dict) then return end
    TaskPlayAnim(cache.ped, stage.dict, stage.clip, 4.0, 4.0, stage.duration or -1, flag or stage.flag or 48, 0.0, false, false, false)
end

function Anim.resolveProp(cfg)
    if not cfg then return nil end
    if IsModelInCdimage(cfg.model) then return cfg end
    local fb = cfg.fallback
    Utils.debug(('prop %s is not streamed, using fallback %s'):format(cfg.model, fb and fb.model or 'none'))
    if fb and IsModelInCdimage(fb.model) then return { model = fb.model, bone = fb.bone or cfg.bone, pos = fb.pos, rot = fb.rot } end
end

local function attachProp(cfg)
    cfg = Anim.resolveProp(cfg)
    if not cfg then return end
    local ok, model = pcall(lib.requestModel, cfg.model, 3000)
    if not ok or not model then return end
    local coords = GetEntityCoords(cache.ped)
    prop = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
    SetEntityCollision(prop, false, false)
    AttachEntityToEntity(prop, cache.ped, GetPedBoneIndex(cache.ped, cfg.bone),
        cfg.pos.x, cfg.pos.y, cfg.pos.z, cfg.rot.x, cfg.rot.y, cfg.rot.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)
end

local function removeProp()
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    prop = nil
end

function Anim.start(deptKey)
    Anim.clear()
    local cfg = Config.Departments[deptKey].animation
    current = cfg
    local token = {}
    Anim.token = token
    play(cfg.retrieve)
    Wait(cfg.retrieve and cfg.retrieve.duration and math.floor(cfg.retrieve.duration * 0.6) or 0)
    if Anim.token ~= token then return end
    attachProp(cfg.prop)
    if cfg.retrieve and cfg.retrieve.duration then Wait(math.floor(cfg.retrieve.duration * 0.4)) end
    if Anim.token ~= token then return end
    play(cfg.hold, cfg.hold and cfg.hold.flag or 49)
    Anim.freeze(cfg.hold, function() return Anim.token == token end)
end

-- Hold clips that aren't loops (the badge flash lowers the arm halfway) are pinned at freezeAt.
function Anim.freeze(hold, alive)
    if not hold or not hold.freezeAt then return end
    CreateThread(function()
        while alive() do
            local ped = cache.ped
            if IsEntityPlayingAnim(ped, hold.dict, hold.clip, 3) and GetEntityAnimCurrentTime(ped, hold.dict, hold.clip) >= hold.freezeAt then
                SetEntityAnimCurrentTime(ped, hold.dict, hold.clip, hold.freezeAt)
                SetEntityAnimSpeed(ped, hold.dict, hold.clip, 0.0)
            end
            Wait(0)
        end
    end)
end

function Anim.stop()
    local cfg = current
    Anim.token = nil
    current = nil
    if not cfg then return removeProp() end
    if cfg.hold then StopAnimTask(cache.ped, cfg.hold.dict, cfg.hold.clip, 2.0) end
    if cfg.putAway then
        play(cfg.putAway)
        SetTimeout(math.floor((cfg.putAway.duration or 600) * 0.5), removeProp)
        SetTimeout(cfg.putAway.duration or 600, function()
            StopAnimTask(cache.ped, cfg.putAway.dict, cfg.putAway.clip, 2.0)
        end)
    else
        removeProp()
    end
end

function Anim.clear()
    Anim.token = nil
    if current and current.hold then StopAnimTask(cache.ped, current.hold.dict, current.hold.clip, 2.0) end
    current = nil
    removeProp()
end
