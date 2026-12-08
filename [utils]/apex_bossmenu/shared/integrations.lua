--[[
    Apex Boss Menu: Optional integrations
    ────────────────────────────────────────────────────────────
    Edit this file freely. It is an OPEN-SOURCE plug-in surface
    that lets you tap into other resources without touching the
    protected build files. Every hook is safe to leave nil: it
    will simply do nothing.

    Each function receives a single `payload` table. Return values
    are documented per-hook.
]]

Integrations = Integrations or {}

-- ── Server-side hooks ───────────────────────────────────────

-- Fires on every meaningful boss action (employee hire, payroll
-- run, treasury deposit / withdraw, bonus, etc.). Use this if
-- you want to ship your own logger (Loki / Logstash / your own
-- HTTP collector) instead of Discord webhooks.
--   payload = { category = 'payroll' | 'employee' | 'treasury'
--                       | 'bonus' | 'notes' | 'stash' | 'vehicles'
--                       | 'announce' | 'admin',
--               action   = 'string',
--               actor    = { src, identifier, name, job, grade },
--               target   = { src?, identifier?, name?, job? },
--               amount   = number?,
--               details  = table }
function Integrations.OnLog(payload) end

-- Fires every time a player joins or changes job. Use this to
-- mirror our `apex_bossmenu_employees` cache into your own
-- HRIS / Discord roles / etc.
--   payload = { src, identifier, name, job, grade, isBoss }
function Integrations.OnEmployeeUpdate(payload) end

-- Called BEFORE we pay out salaries for an employee. Return
-- `false` to skip the payment (e.g. employee is AFK / off-duty).
-- Return a number to OVERRIDE the wage just for this tick.
--   payload = { src, identifier, name, job, grade, wage }
function Integrations.OnBeforePayroll(payload)
    -- Example: if exports['my_duty']:isOffDuty(payload.src) then
    --     return false
    -- end
    return true
end

-- ── Money hooks ─────────────────────────────────────────────
-- Every payment the boss menu makes TO a player (wages, bonuses,
-- pending bonuses, treasury withdrawals, refunds) passes through
-- these two. The account comes from Config.payroll.account,
-- Config.bonuses.account and Config.treasury.withdrawAccounts.
--
--   payload = { src, identifier, account = 'cash' | 'bank' | ...,
--               amount, kind = 'salary' | 'bonus' | 'withdraw' | 'refund',
--               job, grade?, gross?, tax?, reason }
--   (for a salary: amount is what the employee receives, gross the
--    wage before income tax, tax what was withheld)

-- Take over the payment yourself, e.g. to pay into a banking
-- resource that does not use the framework's bank account.
--   return true  -> you paid it
--   return false -> it failed (the money goes back to the treasury)
--   return nil   -> not handled, the framework account is used (default)
-- Leave this as nil unless you really need it.
Integrations.PayPlayer = nil
-- Example:
-- function Integrations.PayPlayer(payload)
--     if payload.account ~= 'bank' then return nil end
--     return exports['my_banking']:AddMoney(payload.identifier, payload.amount, payload.reason) == true
-- end

-- Fires AFTER a payment landed. Use it to write a bank statement,
-- a phone notification or your own log line.
function Integrations.OnPayout(payload)
    -- Example (check your banking resource for the exact export):
    -- if payload.kind == 'salary' and payload.account == 'bank' then
    --     exports['my_banking']:AddStatement(payload.src, payload.amount, 'Salary')
    -- end
end

-- Fires after a new boss zone is saved in the in-world creator.
-- Use this to mirror zones into your own mapping/admin systems.
--   payload = { id, job, label, coords = { x, y, z, w }, radius }
function Integrations.OnZoneSaved(payload) end

-- Fires after a boss zone is removed.
--   payload = { id }
function Integrations.OnZoneRemoved(payload) end

-- Fires when a player switches job through the multi-job picker.
--   payload = { src, identifier, fromJob, toJob, grade }
function Integrations.OnJobSwitched(payload) end

-- ── Operating-hours hooks ───────────────────────────────────
-- Fire every time an employee CLOCKS IN (starts accruing weekly hours).
-- This is the exact place the client from the ticket asked about: mirror
-- the clock-in into your own SQL / HR dashboard here.
--   payload = { src, identifier, name, job, grade, weekKey, at }
-- Example:
--   MySQL.insert('INSERT INTO my_clockins (cid, job, ts) VALUES (?,?,?)',
--       { payload.identifier, payload.job, payload.at })
function Integrations.OnClockIn(payload) end

-- Fires every time an employee CLOCKS OUT (session closed, hours banked).
--   payload = { src, identifier, name, job, weekKey, at }
function Integrations.OnClockOut(payload) end

-- ── Client-side hooks ───────────────────────────────────────

-- Replace the built-in notify pipeline entirely. Return true if
-- you handled the notification yourself.
--   message, kind, title, duration
function Integrations.Notify(message, kind, title, duration) return false end

-- Fires whenever the boss UI opens / closes.
--   payload = { open = true/false, job = 'police' }
function Integrations.OnBossMenuToggle(payload) end

-- Fires when a boss spawns a society vehicle from the Garage tab.
-- Use this to plug in your vehicle-keys script.
--   payload = { plate, model, job }
function Integrations.OnVehicleSpawn(payload) end

-- Fires every time the local player enters / leaves a boss zone
-- (3D-marker mode). Useful for custom HUD pulses.
--   payload = { zoneId, job, label, entering = true/false }
function Integrations.OnZoneFocus(payload) end

return Integrations
