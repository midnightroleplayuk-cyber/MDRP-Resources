DB = {}

local encode, decode = json.encode, json.decode

local migrations = {
    [1] = {
        [[CREATE TABLE IF NOT EXISTS `rsvx_robbery_locations` (
            `id` VARCHAR(48) NOT NULL, `label` VARCHAR(100) NOT NULL, `enabled` TINYINT(1) NOT NULL DEFAULT 1,
            `loc_type` VARCHAR(32) NOT NULL DEFAULT 'convenience', `blip` LONGTEXT NULL, `ped` LONGTEXT NOT NULL,
            `zone` LONGTEXT NOT NULL, `settings` LONGTEXT NOT NULL, `cctv` LONGTEXT NULL,
            `created_at` INT NOT NULL, `updated_at` INT NOT NULL, PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
        [[CREATE TABLE IF NOT EXISTS `rsvx_robbery_registers` (
            `id` INT NOT NULL AUTO_INCREMENT, `location_id` VARCHAR(48) NOT NULL, `sort` INT NOT NULL DEFAULT 0,
            `coords` LONGTEXT NOT NULL, `model` VARCHAR(64) NULL, `spawn` TINYINT(1) NOT NULL DEFAULT 0,
            `loot_table` VARCHAR(48) NOT NULL DEFAULT 'register_default', `duration` INT NOT NULL DEFAULT 12000,
            PRIMARY KEY (`id`), KEY `location_id` (`location_id`),
            CONSTRAINT `fk_rsvx_reg_loc` FOREIGN KEY (`location_id`) REFERENCES `rsvx_robbery_locations` (`id`) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
        [[CREATE TABLE IF NOT EXISTS `rsvx_robbery_safes` (
            `id` INT NOT NULL AUTO_INCREMENT, `location_id` VARCHAR(48) NOT NULL, `sort` INT NOT NULL DEFAULT 0,
            `coords` LONGTEXT NOT NULL, `model` VARCHAR(64) NULL, `spawn` TINYINT(1) NOT NULL DEFAULT 0,
            `combo_length` TINYINT NOT NULL DEFAULT 4, `loot_table` VARCHAR(48) NOT NULL DEFAULT 'safe_default',
            PRIMARY KEY (`id`), KEY `location_id` (`location_id`),
            CONSTRAINT `fk_rsvx_safe_loc` FOREIGN KEY (`location_id`) REFERENCES `rsvx_robbery_locations` (`id`) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
        [[CREATE TABLE IF NOT EXISTS `rsvx_robbery_rewards` (
            `name` VARCHAR(48) NOT NULL, `label` VARCHAR(100) NOT NULL, `data` LONGTEXT NOT NULL, PRIMARY KEY (`name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
        [[CREATE TABLE IF NOT EXISTS `rsvx_robbery_cooldowns` (
            `location_id` VARCHAR(48) NOT NULL, `ends_at` INT NOT NULL, PRIMARY KEY (`location_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
        [[CREATE TABLE IF NOT EXISTS `rsvx_robbery_history` (
            `id` INT NOT NULL AUTO_INCREMENT, `location_id` VARCHAR(48) NOT NULL, `started_at` INT NOT NULL,
            `ended_at` INT NULL, `outcome` VARCHAR(32) NULL, `participants` LONGTEXT NULL, `payout` LONGTEXT NULL,
            PRIMARY KEY (`id`), KEY `location_id` (`location_id`), KEY `started_at` (`started_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
        [[CREATE TABLE IF NOT EXISTS `rsvx_robbery_admin_logs` (
            `id` INT NOT NULL AUTO_INCREMENT, `admin_id` VARCHAR(64) NOT NULL, `admin_name` VARCHAR(100) NOT NULL,
            `action` VARCHAR(48) NOT NULL, `target` VARCHAR(48) NULL, `details` LONGTEXT NULL, `created_at` INT NOT NULL,
            PRIMARY KEY (`id`), KEY `created_at` (`created_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
    },
}

local defaultLoot = {
    register_default = {
        label = 'Register (default)',
        data = { type = 'cash', cashMin = 250, cashMax = 650, items = {}, rare = {} },
    },
    safe_default = {
        label = 'Safe (default)',
        data = {
            type = 'mixed', cashMin = 1200, cashMax = 3000,
            items = { { name = 'goldchain', min = 1, max = 2, chance = 35 } },
            rare = { { name = 'diamond', min = 1, max = 1, chance = 5 } },
        },
    },
}

function DB.getSetting(k)
    return MySQL.scalar.await('SELECT `v` FROM `rsvx_robbery_settings` WHERE `k` = ?', { k })
end

function DB.setSetting(k, v)
    MySQL.prepare.await('INSERT INTO `rsvx_robbery_settings` (`k`, `v`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `v` = VALUES(`v`)', { k, tostring(v) })
end

function DB.migrate()
    MySQL.query.await('CREATE TABLE IF NOT EXISTS `rsvx_robbery_settings` (`k` VARCHAR(64) NOT NULL, `v` LONGTEXT NULL, PRIMARY KEY (`k`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4')
    local current = tonumber(DB.getSetting('schema_version')) or 0
    for v = current + 1, SCHEMA_VERSION do
        for _, q in ipairs(migrations[v]) do MySQL.query.await(q) end
        DB.setSetting('schema_version', v)
        print(('[%s] database migrated to schema v%d'):format(RESOURCE, v))
    end
    if not DB.getSetting('emergency_disable') then DB.setSetting('emergency_disable', 0) end
    for name, loot in pairs(defaultLoot) do
        MySQL.prepare.await('INSERT IGNORE INTO `rsvx_robbery_rewards` (`name`, `label`, `data`) VALUES (?, ?, ?)', { name, loot.label, encode(loot.data) })
    end
end

local function rowToLocation(row)
    return {
        id = row.id,
        label = row.label,
        enabled = row.enabled == 1 or row.enabled == true,
        type = row.loc_type,
        blip = row.blip and decode(row.blip) or { enabled = false },
        ped = decode(row.ped),
        zone = decode(row.zone),
        settings = decode(row.settings),
        cctv = row.cctv and decode(row.cctv) or nil,
        registers = {},
        safes = {},
    }
end

function DB.loadLocations()
    local locs = {}
    for _, row in ipairs(MySQL.query.await('SELECT * FROM `rsvx_robbery_locations`') or {}) do
        locs[row.id] = rowToLocation(row)
    end
    for _, r in ipairs(MySQL.query.await('SELECT * FROM `rsvx_robbery_registers` ORDER BY `location_id`, `sort`') or {}) do
        local loc = locs[r.location_id]
        if loc then
            loc.registers[#loc.registers + 1] = {
                coords = decode(r.coords), model = r.model, spawn = r.spawn == 1,
                lootTable = r.loot_table, duration = r.duration,
            }
        end
    end
    for _, s in ipairs(MySQL.query.await('SELECT * FROM `rsvx_robbery_safes` ORDER BY `location_id`, `sort`') or {}) do
        local loc = locs[s.location_id]
        if loc then
            loc.safes[#loc.safes + 1] = {
                coords = decode(s.coords), model = s.model, spawn = s.spawn == 1,
                comboLength = s.combo_length, lootTable = s.loot_table,
            }
        end
    end
    return locs
end

function DB.saveLocation(loc)
    local now = os.time()
    local queries = {
        {
            query = [[INSERT INTO `rsvx_robbery_locations` (`id`,`label`,`enabled`,`loc_type`,`blip`,`ped`,`zone`,`settings`,`cctv`,`created_at`,`updated_at`)
                VALUES (?,?,?,?,?,?,?,?,?,?,?) ON DUPLICATE KEY UPDATE `label`=VALUES(`label`),`enabled`=VALUES(`enabled`),`loc_type`=VALUES(`loc_type`),
                `blip`=VALUES(`blip`),`ped`=VALUES(`ped`),`zone`=VALUES(`zone`),`settings`=VALUES(`settings`),`cctv`=VALUES(`cctv`),`updated_at`=VALUES(`updated_at`)]],
            values = { loc.id, loc.label, loc.enabled and 1 or 0, loc.type, encode(loc.blip), encode(loc.ped), encode(loc.zone), encode(loc.settings), loc.cctv and encode(loc.cctv) or nil, now, now },
        },
        { query = 'DELETE FROM `rsvx_robbery_registers` WHERE `location_id` = ?', values = { loc.id } },
        { query = 'DELETE FROM `rsvx_robbery_safes` WHERE `location_id` = ?', values = { loc.id } },
    }
    for i, r in ipairs(loc.registers) do
        queries[#queries + 1] = {
            query = 'INSERT INTO `rsvx_robbery_registers` (`location_id`,`sort`,`coords`,`model`,`spawn`,`loot_table`,`duration`) VALUES (?,?,?,?,?,?,?)',
            values = { loc.id, i, encode(r.coords), r.model, r.spawn and 1 or 0, r.lootTable, r.duration },
        }
    end
    for i, s in ipairs(loc.safes) do
        queries[#queries + 1] = {
            query = 'INSERT INTO `rsvx_robbery_safes` (`location_id`,`sort`,`coords`,`model`,`spawn`,`combo_length`,`loot_table`) VALUES (?,?,?,?,?,?,?)',
            values = { loc.id, i, encode(s.coords), s.model, s.spawn and 1 or 0, s.comboLength, s.lootTable },
        }
    end
    return MySQL.transaction.await(queries)
end

function DB.setEnabled(id, enabled)
    MySQL.prepare.await('UPDATE `rsvx_robbery_locations` SET `enabled` = ?, `updated_at` = ? WHERE `id` = ?', { enabled and 1 or 0, os.time(), id })
end

function DB.deleteLocation(id)
    MySQL.prepare.await('DELETE FROM `rsvx_robbery_locations` WHERE `id` = ?', { id })
    MySQL.prepare.await('DELETE FROM `rsvx_robbery_cooldowns` WHERE `location_id` = ?', { id })
end

function DB.loadLoot()
    local loot = {}
    for _, row in ipairs(MySQL.query.await('SELECT * FROM `rsvx_robbery_rewards`') or {}) do
        loot[row.name] = { label = row.label, data = decode(row.data) }
    end
    return loot
end

function DB.saveLoot(name, label, data)
    MySQL.prepare.await('INSERT INTO `rsvx_robbery_rewards` (`name`,`label`,`data`) VALUES (?,?,?) ON DUPLICATE KEY UPDATE `label`=VALUES(`label`),`data`=VALUES(`data`)', { name, label, encode(data) })
end

function DB.deleteLoot(name)
    MySQL.prepare.await('DELETE FROM `rsvx_robbery_rewards` WHERE `name` = ?', { name })
end

function DB.loadCooldowns()
    local list = {}
    for _, row in ipairs(MySQL.query.await('SELECT * FROM `rsvx_robbery_cooldowns` WHERE `ends_at` > ?', { os.time() }) or {}) do
        list[row.location_id] = row.ends_at
    end
    MySQL.prepare.await('DELETE FROM `rsvx_robbery_cooldowns` WHERE `ends_at` <= ?', { os.time() })
    return list
end

function DB.setCooldown(id, endsAt)
    MySQL.prepare('INSERT INTO `rsvx_robbery_cooldowns` (`location_id`,`ends_at`) VALUES (?,?) ON DUPLICATE KEY UPDATE `ends_at`=VALUES(`ends_at`)', { id, endsAt })
end

function DB.clearCooldown(id)
    MySQL.prepare('DELETE FROM `rsvx_robbery_cooldowns` WHERE `location_id` = ?', { id })
end

function DB.historyStart(id)
    return MySQL.insert.await('INSERT INTO `rsvx_robbery_history` (`location_id`,`started_at`) VALUES (?,?)', { id, os.time() })
end

function DB.historyEnd(hid, outcome, participants, payout)
    if not hid then return end
    MySQL.prepare('UPDATE `rsvx_robbery_history` SET `ended_at`=?, `outcome`=?, `participants`=?, `payout`=? WHERE `id`=?', { os.time(), outcome, encode(participants), encode(payout), hid })
end

function DB.closeInterrupted()
    MySQL.prepare.await("UPDATE `rsvx_robbery_history` SET `ended_at` = `started_at`, `outcome` = 'INTERRUPTED' WHERE `ended_at` IS NULL")
end

function DB.history(limit, locationId)
    if locationId and locationId ~= '' then
        return MySQL.query.await('SELECT * FROM `rsvx_robbery_history` WHERE `location_id` = ? ORDER BY `id` DESC LIMIT ?', { locationId, limit })
    end
    return MySQL.query.await('SELECT * FROM `rsvx_robbery_history` ORDER BY `id` DESC LIMIT ?', { limit })
end

function DB.adminLog(adminId, adminName, action, target, details)
    MySQL.insert('INSERT INTO `rsvx_robbery_admin_logs` (`admin_id`,`admin_name`,`action`,`target`,`details`,`created_at`) VALUES (?,?,?,?,?,?)',
        { adminId, adminName, action, target, details and encode(details) or nil, os.time() })
end

function DB.adminLogs(limit)
    return MySQL.query.await('SELECT * FROM `rsvx_robbery_admin_logs` ORDER BY `id` DESC LIMIT ?', { limit })
end
