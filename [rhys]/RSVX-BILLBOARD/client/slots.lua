Slots = { pools = {}, byBoard = {}, retiring = {} }

local URL = ('nui://%s/html/board.html'):format(GetCurrentResourceName())
local CLEAR = json.encode({ action = 'clear' })

local function pool(tier)
    local p = Slots.pools[tier]
    if p then return p end
    if tier == 'far' then
        p = { max = Config.Streaming.lod.maxActive, res = Config.Streaming.lod.resolution, prefix = 'rsvx_bbl_', list = {} }
    else
        p = { max = Config.Streaming.maxActive, res = Config.Streaming.resolution, prefix = 'rsvx_bb_', list = {} }
    end
    Slots.pools[tier] = p
    return p
end

local function create(p, i, tier)
    local name = p.prefix .. i
    local txd = CreateRuntimeTxd(name)
    local dui = CreateDui(URL, p.res, p.res)
    local started = GetGameTimer()
    while not IsDuiAvailable(dui) and GetGameTimer() - started < 5000 do Wait(50) end
    CreateRuntimeTextureFromDuiHandle(txd, 'tex', GetDuiHandle(dui))
    Wait(300)
    return { tier = tier, txd = name, tex = 'tex', dui = dui, board = nil, targets = nil, payload = nil, ready = false }
end

local function push(slot)
    if slot.payload then SendDuiMessage(slot.dui, slot.payload) end
end

function Slots.send(slot, design)
    slot.payload = json.encode({ action = 'design', design = design })
    push(slot)
    local board, stamp = slot.board, slot.payload
    SetTimeout(400, function() if slot.board == board and slot.payload == stamp then push(slot) end end)
    SetTimeout(1500, function() if slot.board == board and slot.payload == stamp then push(slot) end end)
end

function Slots.applyTargets(slot, targets)
    slot.targets = targets
    for i = 1, #targets do
        AddReplaceTexture(targets[i][1], targets[i][2], slot.txd, slot.tex)
    end
end

function Slots.clearTargets(slot)
    if not slot.targets then return end
    for i = 1, #slot.targets do
        RemoveReplaceTexture(slot.targets[i][1], slot.targets[i][2])
    end
    slot.targets = nil
end

local function free(slot)
    Slots.clearTargets(slot)
    slot.board = nil
    slot.ready = false
    slot.payload = CLEAR
    push(slot)
end

function Slots.finishRetire(boardId)
    local slot = Slots.retiring[boardId]
    if not slot then return end
    free(slot)
    Slots.retiring[boardId] = nil
end

-- Keeps the old slot on screen until the replacement in the other tier has loaded
function Slots.retire(boardId)
    local slot = Slots.byBoard[boardId]
    if not slot then return end
    Slots.finishRetire(boardId)
    Slots.byBoard[boardId] = nil
    Slots.retiring[boardId] = slot
end

function Slots.release(boardId)
    Slots.finishRetire(boardId)
    local slot = Slots.byBoard[boardId]
    if not slot then return end
    free(slot)
    Slots.byBoard[boardId] = nil
end

function Slots.acquire(boardId, tier)
    if Slots.byBoard[boardId] then return Slots.byBoard[boardId] end
    local p = pool(tier)
    for i = 1, p.max do
        local slot = p.list[i]
        if not slot then
            slot = create(p, i, tier)
            p.list[i] = slot
        end
        if not slot.board then
            if Slots.byBoard[boardId] then return Slots.byBoard[boardId] end
            slot.board = boardId
            Slots.byBoard[boardId] = slot
            return slot
        end
    end
    return nil
end

function Slots.destroyAll()
    for _, p in pairs(Slots.pools) do
        for _, slot in pairs(p.list) do
            Slots.clearTargets(slot)
            if slot.dui then DestroyDui(slot.dui) end
        end
    end
    Slots.pools, Slots.byBoard, Slots.retiring = {}, {}, {}
end
