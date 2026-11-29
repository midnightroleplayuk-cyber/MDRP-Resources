
local function SqlQuery(query, data)
    return exports.oxmysql:fetchSync(query, data or {})
end

local function SqlMutate(query, data)
    return exports.oxmysql:insertSync(query, data)
end


DB = {
    -- Shelf placement
    GetPlacedShelves = function()
        local query = [[
            SELECT *
            FROM kq_shroom_shelves;
        ]]

        return SqlQuery(query, {})
    end,

    AddPlacedShelf = function(player, tag, coords, rotation, routingBucket, metadata)
        local mutation = [[
            INSERT INTO kq_shroom_shelves (`placed_by`, `tag`, `coords`, `rotation`, `routing_bucket`, `metadata`)
            VALUES (@placed_by, @tag, @coords, @rotation, @routing_bucket, @metadata)
            ON DUPLICATE KEY UPDATE
              placed_by = @placed_by,
              metadata = @metadata;
        ]]

        local data = {
            ['@placed_by'] = GetPlayerLicense(player),
            ['@tag'] = tag,
            ['@coords'] = json.encode(coords),
            ['@rotation'] = json.encode(rotation),
            ['@routing_bucket'] = routingBucket,
            ['@metadata'] = json.encode(metadata),
        }


        return SqlMutate(mutation, data)
    end,

    DeletePlacedShelf = function(tag)
        local mutation = [[
            DELETE FROM kq_shroom_shelves
            WHERE tag = @tag;
        ]]

        local data = {
            ['@tag'] = tag,
        }

        return SqlMutate(mutation, data)
    end,

    UpdateShelfMetadata = function(tag, metadata)
        local mutation = [[
            UPDATE kq_shroom_shelves
            SET metadata = @metadata
            WHERE tag = @tag;
        ]]

        local data = {
            ['@tag'] = tag,
            ['@metadata'] = json.encode(metadata),
        }

        return SqlMutate(mutation, data)
    end,

    -- Table placement
    GetPlacedTables = function()
        local query = [[
            SELECT *
            FROM kq_shroom_tables;
        ]]

        return SqlQuery(query, {})
    end,

    AddPlacedTable = function(player, tag, coords, rotation, routingBucket, metadata)
        local mutation = [[
            INSERT INTO kq_shroom_tables (`placed_by`, `tag`, `coords`, `rotation`, `routing_bucket`, `metadata`)
            VALUES (@placed_by, @tag, @coords, @rotation, @routing_bucket, @metadata)
            ON DUPLICATE KEY UPDATE
              placed_by = @placed_by,
              metadata = @metadata;
        ]]

        local data = {
            ['@placed_by'] = GetPlayerLicense(player),
            ['@tag'] = tag,
            ['@coords'] = json.encode(coords),
            ['@rotation'] = json.encode(rotation),
            ['@routing_bucket'] = routingBucket,
            ['@metadata'] = json.encode(metadata),
        }


        return SqlMutate(mutation, data)
    end,

    DeletePlacedTable = function(tag)
        local mutation = [[
            DELETE FROM kq_shroom_tables
            WHERE tag = @tag;
        ]]

        local data = {
            ['@tag'] = tag,
        }

        return SqlMutate(mutation, data)
    end,

    -- Planter placement
    GetPlacedPlanters = function()
        local query = [[
            SELECT *
            FROM kq_shroom_planters;
        ]]

        return SqlQuery(query, {})
    end,

    AddPlacedPlanter = function(player, tag, coords, rotation, routingBucket, metadata)
        local mutation = [[
            INSERT INTO kq_shroom_planters (`placed_by`, `tag`, `coords`, `rotation`, `routing_bucket`, `metadata`)
            VALUES (@placed_by, @tag, @coords, @rotation, @routing_bucket, @metadata)
            ON DUPLICATE KEY UPDATE
              placed_by = @placed_by,
              metadata = @metadata;
        ]]

        local data = {
            ['@placed_by'] = GetPlayerLicense(player),
            ['@tag'] = tag,
            ['@coords'] = json.encode(coords),
            ['@rotation'] = json.encode(rotation),
            ['@routing_bucket'] = routingBucket,
            ['@metadata'] = json.encode(metadata),
        }


        return SqlMutate(mutation, data)
    end,

    DeletePlacedPlanter = function(tag)
        local mutation = [[
            DELETE FROM kq_shroom_planters
            WHERE tag = @tag;
        ]]

        local data = {
            ['@tag'] = tag,
        }

        return SqlMutate(mutation, data)
    end,

    UpdatePlanterMetadata = function(tag, metadata)
        local mutation = [[
            UPDATE kq_shroom_planters
            SET metadata = @metadata
            WHERE tag = @tag;
        ]]

        local data = {
            ['@tag'] = tag,
            ['@metadata'] = json.encode(metadata),
        }

        return SqlMutate(mutation, data)
    end,

    -- Drying rack placement
    GetPlacedDryingRacks = function()
        local query = [[
            SELECT *
            FROM kq_shroom_drying_racks;
        ]]

        return SqlQuery(query, {})
    end,

    AddPlacedDryingRack = function(player, tag, coords, rotation, routingBucket, metadata)
        local mutation = [[
            INSERT INTO kq_shroom_drying_racks (`placed_by`, `tag`, `coords`, `rotation`, `routing_bucket`, `metadata`)
            VALUES (@placed_by, @tag, @coords, @rotation, @routing_bucket, @metadata)
            ON DUPLICATE KEY UPDATE
              placed_by = @placed_by,
              metadata = @metadata;
        ]]

        local data = {
            ['@placed_by'] = GetPlayerLicense(player),
            ['@tag'] = tag,
            ['@coords'] = json.encode(coords),
            ['@rotation'] = json.encode(rotation),
            ['@routing_bucket'] = routingBucket,
            ['@metadata'] = json.encode(metadata),
        }


        return SqlMutate(mutation, data)
    end,

    DeletePlacedDryingRack = function(tag)
        local mutation = [[
            DELETE FROM kq_shroom_drying_racks
            WHERE tag = @tag;
        ]]

        local data = {
            ['@tag'] = tag,
        }

        return SqlMutate(mutation, data)
    end,

    UpdateDryingRackMetadata = function(tag, metadata)
        local mutation = [[
            UPDATE kq_shroom_drying_racks
            SET metadata = @metadata
            WHERE tag = @tag;
        ]]

        local data = {
            ['@tag'] = tag,
            ['@metadata'] = json.encode(metadata),
        }

        return SqlMutate(mutation, data)
    end,

    -- World object state (keyed by a stable coords-derived tag)
    GetObjectStates = function()
        local query = [[
            SELECT *
            FROM kq_shroom_states;
        ]]

        return SqlQuery(query, {})
    end,

    SaveObjectState = function(tag, state)
        local mutation = [[
            INSERT INTO kq_shroom_states (`tag`, `state`)
            VALUES (@tag, @state)
            ON DUPLICATE KEY UPDATE
              state = @state;
        ]]

        local data = {
            ['@tag'] = tag,
            ['@state'] = json.encode(state),
        }

        return SqlMutate(mutation, data)
    end,
}

DB.SqlMutate = SqlMutate
DB.SqlQuery = SqlQuery
