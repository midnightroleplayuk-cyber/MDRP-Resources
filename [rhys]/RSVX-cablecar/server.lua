local startTime = GetGameTimer()

lib.callback.register('RSVX_CableCar:getElapsed', function()
    return GetGameTimer() - startTime
end)
