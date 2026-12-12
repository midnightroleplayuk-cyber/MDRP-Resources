local CLASSES = {
    { value = 'ordinary', label = 'Ordinary (wood, paper, furniture)' },
    { value = 'liquid', label = 'Flammable liquid' },
    { value = 'electrical', label = 'Electrical' },
    { value = 'gas', label = 'Gas' },
    { value = 'vehicle', label = 'Vehicle' },
    { value = 'metal', label = 'Metal' },
}

local function aim()
    local from = GetGameplayCamCoord()
    local to = from + FR.RotToDir(GetGameplayCamRot(2)) * 40.0
    local h = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 1 | 16, cache.ped, 7)
    local _, hit, coords = GetShapeTestResult(h)
    return hit == 1 and coords or nil
end

RegisterCommand('firetraining', function()
    if not FR.onDuty then return FR.Notify(L('not_on_duty'), 'error') end
    local input = lib.inputDialog('Training fire', {
        { type = 'select', label = 'Fire type', options = CLASSES, default = 'ordinary', required = true },
        { type = 'slider', label = 'Intensity', default = 50, min = 5, max = 100, step = 5 },
    })
    if not input then return end
    local cls, intensity = input[1], input[2]
    lib.showTextUI('**Training fire**  \n[E] place where you are aiming  \n[Backspace] finish')
    while true do
        for _, c in ipairs({ 24, 25, 37, 177, 200 }) do DisableControlAction(0, c, true) end
        local hit = aim()
        if hit then
            DrawMarker(28, hit.x, hit.y, hit.z, 0, 0, 0, 0, 0, 0, 0.35, 0.35, 0.35, 222, 2, 15, 200, false, false, 2, false, nil, nil, false)
            if IsControlJustPressed(0, 38) then
                local ok, res = lib.callback.await('rsvx_fire:training:fire', false, hit, cls, intensity)
                FR.Notify(ok and ('Training fire placed (%s).'):format(res) or res or 'Unable', ok and 'success' or 'error')
            end
        end
        if IsDisabledControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 200) then break end
        Wait(0)
    end
    lib.hideTextUI()
end, false)
