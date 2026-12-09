local function getFramework()
    if Config.Framework ~= 'auto' then
        return Config.Framework
    end

    if GetResourceState('qbx_core') == 'started' then
        return 'qbox'
    end

    if GetResourceState('qb-core') == 'started' then
        return 'qb'
    end

    if GetResourceState('es_extended') == 'started' then
        return 'esx'
    end
end

local RuntimeDepartments = {}
local TargetZones = {}
local allowedStatuses = {
    received = true,
    in_review = true,
    resolved = true,
    closed = true,
}

local function deepCopy(value)
    if type(value) ~= 'table' then
        return value
    end

    local copy = {}
    for key, entry in pairs(value) do
        copy[key] = deepCopy(entry)
    end
    return copy
end

local function readCoordinates(coords)
    if type(coords) ~= 'table' and type(coords) ~= 'vector3' then
        return nil
    end

    local x, y, z = tonumber(coords.x), tonumber(coords.y), tonumber(coords.z)
    if not x or not y or not z
        or x ~= x or y ~= y or z ~= z
        or math.abs(x) > 10000 or math.abs(y) > 10000 or math.abs(z) > 10000 then
        return nil
    end

    return { x = x, y = y, z = z }
end

local function serialiseTargetZones(departmentId)
    local zones = {}
    for _, coords in ipairs(TargetZones[departmentId] or {}) do
        zones[#zones + 1] = {
            x = coords.x,
            y = coords.y,
            z = coords.z,
        }
    end
    return zones
end

local function resetRuntimeConfiguration()
    for departmentId, department in pairs(Config.Departments) do
        RuntimeDepartments[departmentId] = deepCopy(department)
        TargetZones[departmentId] = {}

        for _, coords in ipairs(Config.Target.zones[departmentId] or {}) do
            local location = readCoordinates(coords)
            if location then
                TargetZones[departmentId][#TargetZones[departmentId] + 1] = vector3(location.x, location.y, location.z)
            else
                print(('[kp_complaints] Skipping invalid default desk location for %s.'):format(departmentId))
            end
        end
    end
end

resetRuntimeConfiguration()

local function getPlayerJob(source)
    local framework = getFramework()
    local job
    local player

    if framework == 'qb' then
        local core = exports['qb-core']:GetCoreObject()
        player = core.Functions.GetPlayer(source)
        job = player and player.PlayerData and player.PlayerData.job
    elseif framework == 'qbox' then
        player = exports.qbx_core:GetPlayer(source)
        job = player and player.PlayerData and player.PlayerData.job
    elseif framework == 'esx' then
        local esx = exports.es_extended:getSharedObject()
        player = esx.GetPlayerFromId(source)
        if player then
            job = player.getJob()
        end
    end

    if not job then
        return nil
    end

    local grade = job.grade
    if type(grade) == 'table' then
        grade = grade.level or grade.grade
    end

    return job.name, tonumber(grade) or 0, player
end

local function isWithinReviewGrades(department, grade)
    local range = department.reviewGrades or {}
    local minimumGrade = tonumber(range.min) or 0
    local maximumGrade = tonumber(range.max)
    return grade >= minimumGrade and (not maximumGrade or grade <= maximumGrade)
end

local function getDepartmentJobAccess(source, departmentId)
    local department = RuntimeDepartments[departmentId]
    if not department then
        return nil
    end

    local jobName, grade = getPlayerJob(source)
    local minimumGrade = jobName and department.jobs and tonumber(department.jobs[jobName])
    if not minimumGrade or grade < minimumGrade then
        return nil
    end

    return department, grade
end

local function getAccessibleDepartments(source)
    local jobName, grade = getPlayerJob(source)
    local accessible = {}

    if not jobName then
        return accessible
    end

    for departmentId, department in pairs(RuntimeDepartments) do
        local minimumJobGrade = department.jobs and tonumber(department.jobs[jobName])
        if minimumJobGrade and grade >= minimumJobGrade and isWithinReviewGrades(department, grade) then
            accessible[departmentId] = department
        end
    end

    return accessible
end

local function getAuthorizedDepartment(source, departmentId)
    if type(departmentId) ~= 'string' or #departmentId > 32 then
        return nil
    end

    local department, grade = getDepartmentJobAccess(source, departmentId)
    if department and isWithinReviewGrades(department, grade) then
        return department
    end
end

local function getTargetConfiguration()
    local target = {
        zones = {},
        jobs = {},
    }

    for departmentId, department in pairs(RuntimeDepartments) do
        target.zones[departmentId] = serialiseTargetZones(departmentId)
        target.jobs[departmentId] = {}

        local function addJobs(jobs, minimumGrade, maximumGrade)
            for jobName, jobGrade in pairs(jobs or {}) do
                local requiredGrade = math.max(tonumber(jobGrade) or 0, minimumGrade or 0)
                local maximum = maximumGrade or 1000
                if requiredGrade <= maximum then
                    local ranges = target.jobs[departmentId][jobName]
                    if not ranges then
                        ranges = {}
                        target.jobs[departmentId][jobName] = ranges
                    end
                    ranges[#ranges + 1] = { min = requiredGrade, max = maximum }
                end
            end
        end

        addJobs(department.jobs, 0, 1000)
    end

    return target
end

local function isNearDepartmentDesk(source, departmentId)
    local coordinates = TargetZones[departmentId]
    if not coordinates or #coordinates == 0 then
        return false
    end

    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then
        return false
    end

    local playerCoordinates = GetEntityCoords(ped)
    local maximumDistance = tonumber(Config.Target.distance) or 2.0
    if maximumDistance < 0 then
        return false
    end

    for _, deskCoordinates in ipairs(coordinates) do
        if #(playerCoordinates - deskCoordinates) <= maximumDistance then
            return true
        end
    end

    return false
end

local function getSubmitter(source, player)
    local identifier = GetPlayerIdentifierByType(source, 'license')
    if not identifier then
        local identifiers = GetPlayerIdentifiers(source)
        identifier = identifiers and identifiers[1]
    end

    if not identifier then
        return nil, nil
    end

    local name = GetPlayerName(source) or 'Unknown'
    if player and player.PlayerData and player.PlayerData.charinfo then
        local charinfo = player.PlayerData.charinfo
        local firstName = charinfo.firstname
        local lastName = charinfo.lastname
        if firstName and lastName then
            name = ('%s %s'):format(firstName, lastName)
        end
    elseif player and player.getName then
        name = player.getName()
    end

    return identifier, name:sub(1, 100)
end

local function getFieldOptions(field)
    local options = {}
    for _, option in ipairs(field.options or {}) do
        if type(option) == 'table' then
            options[tostring(option.value)] = true
        else
            options[tostring(option)] = true
        end
    end
    return options
end

local function isValidDate(value)
    local year, month, day = value:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
    year, month, day = tonumber(year), tonumber(month), tonumber(day)
    if not year or month < 1 or month > 12 or day < 1 then
        return false
    end

    local daysInMonth = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
    if month == 2 and (year % 400 == 0 or (year % 4 == 0 and year % 100 ~= 0)) then
        daysInMonth[2] = 29
    end

    return day <= daysInMonth[month]
end

local function validateForm(department, submitted)
    if type(submitted) ~= 'table' then
        return nil, 'Invalid form data.'
    end

    local allowedFields = {}
    for _, field in ipairs(department.form.fields or {}) do
        allowedFields[field.name] = field
    end

    for key in pairs(submitted) do
        if type(key) ~= 'string' or not allowedFields[key] then
            return nil, 'The form contains an unsupported field.'
        end
    end

    local values = {}
    for _, field in ipairs(department.form.fields or {}) do
        local value = submitted[field.name]
        if value == nil then
            value = ''
        end

        if type(value) ~= 'string' then
            return nil, ('Invalid value for %s.'):format(field.label)
        end

        value = value:gsub('^%s+', ''):gsub('%s+$', '')
        if field.required and value == '' then
            return nil, ('%s is required.'):format(field.label)
        end

        local maxLength = tonumber(field.maxLength) or 3000
        if #value > maxLength then
            return nil, ('%s is too long.'):format(field.label)
        end

        if value ~= '' then
            if field.type == 'number' and not tonumber(value) then
                return nil, ('%s must be a number.'):format(field.label)
            elseif field.type == 'date' and not isValidDate(value) then
                return nil, ('%s must be a valid date.'):format(field.label)
            elseif field.type == 'select' and not getFieldOptions(field)[value] then
                return nil, ('Choose a valid option for %s.'):format(field.label)
            elseif field.type ~= 'text'
                and field.type ~= 'textarea'
                and field.type ~= 'date'
                and field.type ~= 'number'
                and field.type ~= 'select' then
                return nil, ('Unsupported form field type: %s.'):format(tostring(field.type))
            end
        end

        values[field.name] = value
    end

    return values
end

lib.callback.register('kp_complaints:getTargetConfig', function()
    return getTargetConfiguration()
end)

lib.callback.register('kp_complaints:getBootstrap', function(source, targetDepartment)
    if type(targetDepartment) ~= 'string' or #targetDepartment > 32 then
        return { ok = false, error = 'Use a configured department desk to open this form.' }
    end

    local department = RuntimeDepartments[targetDepartment]
    if not department then
        return { ok = false, error = 'Invalid complaints desk.' }
    end

    if not isNearDepartmentDesk(source, targetDepartment) then
        return { ok = false, error = "You must be at this department's complaints desk." }
    end

    local hasDepartmentJob = getDepartmentJobAccess(source, targetDepartment) ~= nil
    if department.publicSubmissions == false and not hasDepartmentJob then
        return { ok = false, error = 'This complaints desk is restricted to its department.' }
    end

    local accessible = getAccessibleDepartments(source)

    return {
        ok = true,
        departments = {
            {
                id = targetDepartment,
                label = department.label,
                icon = department.icon,
                image = department.image,
                tabletStyle = department.tabletStyle or Config.TabletStyle,
                canReview = accessible[targetDepartment] ~= nil,
                form = deepCopy(department.form),
            },
        },
        tabletStyles = Config.AllowedTabletStyles,
        defaultStyle = Config.TabletStyle,
    }
end)

lib.callback.register('kp_complaints:list', function(source, departmentId)
    if not getAuthorizedDepartment(source, departmentId) then
        return { ok = false, error = 'You are not authorised to view this department.' }
    end

    local limit = math.max(1, tonumber(Config.MaxVisibleComplaints) or 50)
    local rows = MySQL.query.await([[
        SELECT id, department_reference, submitter_name, form_data, status, assigned_name, created_at
        FROM kp_complaints
        WHERE department = ?
        ORDER BY created_at DESC
        LIMIT ?
    ]], { departmentId, limit })
    if not rows then
        return { ok = false, error = 'Could not load department complaints.' }
    end

    local complaints = {}
    for _, row in ipairs(rows) do
        local decoded, data = pcall(json.decode, row.form_data)
        if decoded and type(data) == 'table' then
            complaints[#complaints + 1] = {
                id = row.id,
                reference = row.department_reference,
                submitter = row.submitter_name,
                status = row.status,
                assignedName = row.assigned_name,
                createdAt = row.created_at,
                data = data,
            }
        else
            print(('[kp_complaints] Could not decode complaint %s; skipping malformed record.'):format(row.id))
        end
    end

    local assignees = {}
    for _, playerId in ipairs(GetPlayers()) do
        local serverId = tonumber(playerId)
        if serverId and getAuthorizedDepartment(serverId, departmentId) then
            local _, _, player = getPlayerJob(serverId)
            local identifier, name = getSubmitter(serverId, player)
            if identifier then
                assignees[#assignees + 1] = { serverId = serverId, name = name }
            end
        end
    end
    table.sort(assignees, function(left, right)
        return left.name < right.name
    end)

    return { ok = true, complaints = complaints, assignees = assignees }
end)

lib.callback.register('kp_complaints:getComplaintDetail', function(source, departmentId, complaintId)
    if not getAuthorizedDepartment(source, departmentId) then
        return { ok = false, error = 'You are not authorised to view this department.' }
    end

    local id = tostring(complaintId or '')
    if #id > 20 or not id:match('^%d+$') then
        return { ok = false, error = 'Invalid complaint reference.' }
    end

    local row = MySQL.single.await([[
        SELECT id, department_reference, submitter_name, form_data, status, assigned_name, created_at
        FROM kp_complaints
        WHERE id = ? AND department = ?
        LIMIT 1
    ]], { id, departmentId })
    if not row then
        return { ok = false, error = 'This complaint is not available in the selected department.' }
    end

    local decoded, data = pcall(json.decode, row.form_data)
    if not decoded or type(data) ~= 'table' then
        return { ok = false, error = 'The complaint data could not be read.' }
    end

    local rows = MySQL.query.await([[
        SELECT author_name, note, created_at
        FROM kp_complaints_notes
        WHERE complaint_id = ? AND department = ?
        ORDER BY created_at ASC, id ASC
    ]], { id, departmentId })
    if not rows then
        return { ok = false, error = 'Could not load internal notes.' }
    end

    local notes = {}
    for _, note in ipairs(rows) do
        notes[#notes + 1] = {
            author = note.author_name,
            note = note.note,
            createdAt = note.created_at,
        }
    end

    return {
        ok = true,
        complaint = {
            id = row.id,
            reference = row.department_reference,
            submitter = row.submitter_name,
            status = row.status,
            assignedName = row.assigned_name,
            createdAt = row.created_at,
            data = data,
            notes = notes,
        },
    }
end)

lib.callback.register('kp_complaints:updateWorkflow', function(source, departmentId, complaintId, status, assignee)
    if not getAuthorizedDepartment(source, departmentId) then
        return { ok = false, error = 'You are not authorised to update this department.' }
    end

    if type(status) ~= 'string' or not allowedStatuses[status] then
        return { ok = false, error = 'Choose a valid complaint status.' }
    end

    local id = tostring(complaintId or '')
    if #id > 20 or not id:match('^%d+$') then
        return { ok = false, error = 'Invalid complaint reference.' }
    end

    local row = MySQL.single.await([[
        SELECT assigned_identifier, assigned_name
        FROM kp_complaints
        WHERE id = ? AND department = ?
        LIMIT 1
    ]], { id, departmentId })
    if not row then
        return { ok = false, error = 'This complaint is not available in the selected department.' }
    end

    if assignee == 'keep' then
        local result = MySQL.update.await([[
            UPDATE kp_complaints
            SET status = ?
            WHERE id = ? AND department = ?
        ]], { status, id, departmentId })
        if result == nil then
            return { ok = false, error = 'Could not update the complaint.' }
        end
    elseif assignee == 'clear' then
        local result = MySQL.update.await([[
            UPDATE kp_complaints
            SET status = ?, assigned_identifier = NULL, assigned_name = NULL
            WHERE id = ? AND department = ?
        ]], { status, id, departmentId })
        if result == nil then
            return { ok = false, error = 'Could not update the complaint.' }
        end
    else
        local assigneeSource = tonumber(assignee)
        if not assigneeSource or assigneeSource ~= math.floor(assigneeSource) then
            return { ok = false, error = 'Choose a valid department staff member.' }
        end
        if not getAuthorizedDepartment(assigneeSource, departmentId) then
            return { ok = false, error = 'The selected assignee is not authorised for this department.' }
        end

        local _, _, assigneePlayer = getPlayerJob(assigneeSource)
        local identifier, name = getSubmitter(assigneeSource, assigneePlayer)
        if not identifier then
            return { ok = false, error = 'The selected assignee has no valid player identifier.' }
        end

        local result = MySQL.update.await([[
            UPDATE kp_complaints
            SET status = ?, assigned_identifier = ?, assigned_name = ?
            WHERE id = ? AND department = ?
        ]], { status, identifier, name, id, departmentId })
        if result == nil then
            return { ok = false, error = 'Could not update the complaint.' }
        end
    end

    return { ok = true }
end)

lib.callback.register('kp_complaints:deleteComplaint', function(source, departmentId, complaintId)
    if not getAuthorizedDepartment(source, departmentId) then
        return { ok = false, error = 'You are not authorised to delete complaints in this department.' }
    end

    local id = tostring(complaintId or '')
    if #id > 20 or not id:match('^%d+$') then
        return { ok = false, error = 'Invalid complaint reference.' }
    end

    local result = MySQL.update.await([[
        DELETE complaint, note
        FROM kp_complaints AS complaint
        LEFT JOIN kp_complaints_notes AS note
            ON note.complaint_id = complaint.id AND note.department = complaint.department
        WHERE complaint.id = ? AND complaint.department = ? AND complaint.status = 'resolved'
    ]], { id, departmentId })
    if result == nil then
        return { ok = false, error = 'Could not delete the complaint.' }
    end
    if result == 0 then
        return { ok = false, error = 'Only resolved complaints in this department can be deleted.' }
    end

    return { ok = true }
end)

lib.callback.register('kp_complaints:addInternalNote', function(source, departmentId, complaintId, note)
    if not getAuthorizedDepartment(source, departmentId) then
        return { ok = false, error = 'You are not authorised to add notes to this department.' }
    end

    local id = tostring(complaintId or '')
    if #id > 20 or not id:match('^%d+$') then
        return { ok = false, error = 'Invalid complaint reference.' }
    end
    if type(note) ~= 'string' then
        return { ok = false, error = 'Enter an internal note.' }
    end

    note = note:gsub('^%s+', ''):gsub('%s+$', '')
    if note == '' or #note > 2000 then
        return { ok = false, error = 'Internal notes must be 1 to 2000 characters.' }
    end

    local complaint = MySQL.single.await([[
        SELECT id
        FROM kp_complaints
        WHERE id = ? AND department = ?
        LIMIT 1
    ]], { id, departmentId })
    if not complaint then
        return { ok = false, error = 'This complaint is not available in the selected department.' }
    end

    local _, _, player = getPlayerJob(source)
    local identifier, authorName = getSubmitter(source, player)
    if not identifier then
        return { ok = false, error = 'Your player identifier is unavailable; the note was not saved.' }
    end

    local noteId = MySQL.insert.await([[
        INSERT INTO kp_complaints_notes (complaint_id, department, author_identifier, author_name, note)
        VALUES (?, ?, ?, ?, ?)
    ]], { id, departmentId, identifier, authorName, note })
    if not noteId then
        return { ok = false, error = 'The internal note could not be saved.' }
    end

    return { ok = true, id = noteId }
end)

lib.callback.register('kp_complaints:submit', function(source, departmentId, submitted)
    local department = type(departmentId) == 'string' and RuntimeDepartments[departmentId] or nil
    if not department then
        return { ok = false, error = 'Unknown complaints department.' }
    end

    if department.publicSubmissions == false and not getDepartmentJobAccess(source, departmentId) then
        return { ok = false, error = 'You are not authorised to submit to this department.' }
    end

    if not isNearDepartmentDesk(source, departmentId) then
        return { ok = false, error = "You must be at this department's complaints desk to submit." }
    end

    local values, validationError = validateForm(department, submitted)
    if not values then
        return { ok = false, error = validationError }
    end

    local _, _, player = getPlayerJob(source)
    local identifier, submitterName = getSubmitter(source, player)
    if not identifier then
        return { ok = false, error = 'Your player identifier is unavailable; the complaint was not saved.' }
    end

    local departmentReference = tonumber(MySQL.insert.await([[
        INSERT INTO kp_complaints_department_sequences (department, last_reference)
        VALUES (?, LAST_INSERT_ID(1))
        ON DUPLICATE KEY UPDATE last_reference = LAST_INSERT_ID(last_reference + 1)
    ]], { departmentId }))
    if not departmentReference or departmentReference < 1 then
        return { ok = false, error = 'A department complaint reference could not be created.' }
    end

    local complaintId = MySQL.insert.await([[
        INSERT INTO kp_complaints (department, department_reference, submitter_identifier, submitter_name, form_data)
        VALUES (?, ?, ?, ?, ?)
    ]], { departmentId, departmentReference, identifier, submitterName, json.encode(values) })

    if not complaintId then
        return { ok = false, error = 'The complaint could not be saved. Please try again.' }
    end

    return { ok = true, id = complaintId, reference = departmentReference }
end)
