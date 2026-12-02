DB = {}

local schema = {
    [[CREATE TABLE IF NOT EXISTS `rsvx_darts_boards` (
        `id` INT NOT NULL AUTO_INCREMENT,
        `label` VARCHAR(64) NOT NULL DEFAULT 'Dartboard',
        `x` DOUBLE NOT NULL,
        `y` DOUBLE NOT NULL,
        `z` DOUBLE NOT NULL,
        `heading` DOUBLE NOT NULL,
        `spawn_prop` TINYINT(1) NOT NULL DEFAULT 1,
        `created_by` VARCHAR(64) NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`)
    )]],
    [[CREATE TABLE IF NOT EXISTS `rsvx_darts_stats` (
        `identifier` VARCHAR(64) NOT NULL,
        `name` VARCHAR(64) NOT NULL,
        `played` INT NOT NULL DEFAULT 0,
        `won` INT NOT NULL DEFAULT 0,
        `darts` INT NOT NULL DEFAULT 0,
        `x01_darts` INT NOT NULL DEFAULT 0,
        `x01_scored` INT NOT NULL DEFAULT 0,
        `ton80` INT NOT NULL DEFAULT 0,
        `bulls` INT NOT NULL DEFAULT 0,
        `high_checkout` INT NOT NULL DEFAULT 0,
        `best_leg` INT NOT NULL DEFAULT 0,
        `earnings` INT NOT NULL DEFAULT 0,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`identifier`)
    )]],
    [[CREATE TABLE IF NOT EXISTS `rsvx_darts_matches` (
        `id` INT NOT NULL AUTO_INCREMENT,
        `board_id` INT NOT NULL,
        `mode` VARCHAR(16) NOT NULL,
        `legs` TINYINT NOT NULL,
        `wager` INT NOT NULL DEFAULT 0,
        `winner` VARCHAR(64) NULL,
        `players` TEXT NOT NULL,
        `played_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`)
    )]],
}

function DB.Init()
    for _, q in ipairs(schema) do
        MySQL.query.await(q)
    end
end

function DB.LoadBoards()
    return MySQL.query.await('SELECT * FROM `rsvx_darts_boards`') or {}
end

function DB.AddBoard(b)
    return MySQL.insert.await(
        'INSERT INTO `rsvx_darts_boards` (label, x, y, z, heading, spawn_prop, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { b.label, b.x, b.y, b.z, b.heading, b.prop and 1 or 0, b.createdBy }
    )
end

function DB.RemoveBoard(id)
    MySQL.update.await('DELETE FROM `rsvx_darts_boards` WHERE id = ?', { id })
end

function DB.SaveStats(p, won, earnings)
    local s = p.stats
    MySQL.insert([[
        INSERT INTO `rsvx_darts_stats`
            (identifier, name, played, won, darts, x01_darts, x01_scored, ton80, bulls, high_checkout, best_leg, earnings)
        VALUES (?, ?, 1, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            name = VALUES(name),
            played = played + 1,
            won = won + VALUES(won),
            darts = darts + VALUES(darts),
            x01_darts = x01_darts + VALUES(x01_darts),
            x01_scored = x01_scored + VALUES(x01_scored),
            ton80 = ton80 + VALUES(ton80),
            bulls = bulls + VALUES(bulls),
            high_checkout = GREATEST(high_checkout, VALUES(high_checkout)),
            best_leg = CASE WHEN VALUES(best_leg) > 0 AND (best_leg = 0 OR VALUES(best_leg) < best_leg) THEN VALUES(best_leg) ELSE best_leg END,
            earnings = earnings + VALUES(earnings)
    ]], {
        p.id, p.name, won and 1 or 0, s.darts, s.x01Darts, s.x01Scored, s.ton80, s.bulls, s.highCheckout, s.bestLeg, earnings or 0,
    })
end

function DB.SaveMatch(m, winnerName)
    local names = {}
    for i, p in ipairs(m.allPlayers) do names[i] = { id = p.id, name = p.name, legs = p.legs } end
    MySQL.insert(
        'INSERT INTO `rsvx_darts_matches` (board_id, mode, legs, wager, winner, players) VALUES (?, ?, ?, ?, ?, ?)',
        { m.boardId, m.mode.id, m.legsToWin, m.wager, winnerName, json.encode(names) }
    )
end

function DB.Leaderboard(limit)
    return MySQL.query.await([[
        SELECT name, played, won, x01_darts, x01_scored, ton80, bulls, high_checkout, best_leg
        FROM `rsvx_darts_stats`
        ORDER BY won DESC, played ASC
        LIMIT ?
    ]], { limit }) or {}
end

function DB.GetStats(identifier)
    return MySQL.single.await('SELECT * FROM `rsvx_darts_stats` WHERE identifier = ?', { identifier })
end
