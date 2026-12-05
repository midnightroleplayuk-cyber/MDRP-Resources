Utils = {}

Utils.ItemToDept = {}
for key, dept in pairs(Config.Departments) do
    Utils.ItemToDept[dept.item] = key
end

function Utils.debug(...)
    if Config.Debug then print('^5[RSVX_EmergencyID]^7', ...) end
end

function Utils.jobAllowed(dept, jobName)
    for _, j in ipairs(dept.jobs) do
        if j == jobName then return true end
    end
    return false
end

function Utils.validCollar(v)
    if type(v) == 'number' then v = ('%d'):format(math.floor(v)) end
    v = v and tostring(v):gsub('%s', '')
    if v and v:match('^%d+$') and #v <= 6 then return v end
end
