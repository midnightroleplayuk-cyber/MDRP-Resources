Identity = {}

local function getPlayer(src)
    return exports.qbx_core:GetPlayer(src)
end
Identity.getPlayer = getPlayer

local function rankFor(dept, job)
    local level = job.grade and job.grade.level or 0
    local r = dept.ranks[level]
    if r then return r.label, r.short end
    return job.grade and job.grade.name or 'Unknown', nil
end

local function badgeFor(dept, pd, record)
    if record.collar_number then return record.collar_number end
    local src = dept.badgeSource
    if src == 'callsign' then
        local cs = pd.metadata and pd.metadata.callsign
        if cs and cs ~= '' and cs ~= 'NO CALLSIGN' then return tostring(cs) end
    elseif src == 'citizenid' then
        return pd.citizenid
    end
    return record.card_number:match('(%d+)$')
end

-- Returns payload or nil, reason. Everything comes from qbx_core + SQL, never the client.
function Identity.build(src, deptKey)
    local dept = Config.Departments[deptKey]
    local player = getPlayer(src)
    if not dept or not player then return nil, 'Identification unavailable.' end

    local pd = player.PlayerData
    if not Utils.jobAllowed(dept, pd.job.name) then
        return nil, ('You are not a member of the %s.'):format(dept.label)
    end
    if Config.Presentation.requireOnDuty and not pd.job.onduty then
        return nil, 'You must be on duty to present your identification.'
    end

    local record = DB.get(pd.citizenid, deptKey)
    if not record then return nil, 'No identification has been issued to you.' end
    if record.status == 'revoked' then return nil, 'Your identification has been revoked.' end

    local expired = record.expired == 1 or record.expired == true
    if expired and Config.Presentation.blockExpired then
        return nil, 'Your identification has expired.'
    end

    local rank, rankShort = rankFor(dept, pd.job)
    local level = pd.job.grade and pd.job.grade.level or 0

    return {
        dept = deptKey,
        style = dept.style,
        service = Config.ServiceName,
        departmentLabel = dept.label,
        departmentShort = dept.short,
        departmentName = dept.departmentName or pd.job.label,
        logo = dept.logo,
        colours = dept.colours,
        statement = dept.statement,
        cardTitle = dept.cardTitle,
        cardRole = dept.cardRole,
        firstName = pd.charinfo.firstname,
        lastName = pd.charinfo.lastname,
        rank = rank,
        rankShort = rankShort,
        badge = badgeFor(dept, pd, record),
        cardNumber = record.card_number,
        issued = record.issued_fmt,
        expires = record.expires_fmt,
        status = expired and 'EXPIRED' or 'VALID',
        station = record.station or dept.stations[level],
        specialisation = record.specialisation,
        photo = record.photo_url or record.photo_data,
    }
end

function Identity.citizenId(src)
    local p = getPlayer(src)
    return p and p.PlayerData.citizenid
end
