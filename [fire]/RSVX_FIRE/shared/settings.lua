-- Settings changed in /fireadmin are stored in MySQL and published in GlobalState.rsvxFireSettings.
-- Both sides apply them on top of config/ so the config files stay the defaults.
local baseHydrants = Config.Water.hydrantModels
Config.HydrantPoints = {}

function ApplySettings(s)
    if type(s) ~= 'table' then return end
    if s.appliances then Config.Appliances = s.appliances end
    if s.departments and next(s.departments) then Config.Departments = s.departments end
    if s.grades and #s.grades > 0 then
        Config.Grades = {}
        for i, g in ipairs(s.grades) do Config.Grades[i - 1] = g.name end
    end
    if s.hydrants then
        local models, seen = {}, {}
        for _, list in ipairs({ baseHydrants, s.hydrants.models or {} }) do
            for _, m in ipairs(list) do
                if not seen[m] then seen[m] = true models[#models + 1] = m end
            end
        end
        Config.Water.hydrantModels = models
        Config.HydrantPoints = {}
        for i, p in ipairs(s.hydrants.points or {}) do Config.HydrantPoints[i] = vec3(p.x, p.y, p.z) end
    end
    for _, k in ipairs({ 'Pay', 'Dispatch', 'Alarms', 'Explosions' }) do
        local v = s[k:lower()]
        if v then for key, val in pairs(v) do Config[k][key] = val end end
    end
end

ApplySettings(GlobalState.rsvxFireSettings)
