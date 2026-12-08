--[[
    Apex Scriptz: apex_bossmenu
    The most complete standalone Boss Menu on the market.

    Features at a glance:
      • Full employee management (hire / fire / promote / demote)
      • Per-rank wages + per-rank schedules + auto-payroll loop
      • One-off bonus payments to online employees
      • Society treasury with deposit / withdraw / history
      • Boss notebook (notes that survive restarts)
      • Storage stash (shared society stash)
      • Online + offline employee directory
      • Real-time PLAYERS tab with live map (GTA V tiles)
      • Player blips coloured by job + staff badge
      • Audit log of every boss action
      • Discord webhook integration for every event
      • Optional integrations: ox_inventory, ox_target, ox_lib,
        apex_notify, qb-target, qb-inventory, qs-inventory,
        mythic_notify, okokNotify.
      • Multi-framework: ESX Legacy, QBCore, QBox.
]]

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author      'Apex Scriptz'
description 'The most complete standalone Boss Menu on the market'
version     '2.6.1'
-- 2.6.0 -- WHERE THE MONEY GOES, AND WHO GETS IT. Every payment to a player
--          used to land in cash, with no setting to change it. Each one now
--          has its own account, and 'bank' or any custom framework account
--          (black_money, crypto, ...) works on ESX, QBCore and QBox:
--            Config.payroll.account / accountByJob   wages
--            Config.bonuses.account                  bonuses (pending ones too)
--            Config.treasury.depositAccounts /
--            Config.treasury.withdrawAccounts        the boss's side of the
--                                                    treasury; with two
--                                                    entries the boss picks
--                                                    Cash or Bank in the tab
--          Nothing changes on a server that keeps them on 'cash', and a
--          config from before 2.6.0 keeps paying cash.
--
--          NEW PAYROLL RULES: requireOnDuty (QB/QBox onduty, ESX Legacy
--          onDuty, or Config.hours clock-ins), minMinutesOnJob (no wage for
--          logging in one minute before payday), income tax withheld from
--          every wage and paid into a chosen treasury, allowManualRun +
--          manualRunCooldown for the "Run payroll now" button, notify. The
--          Payroll tab shows the rules in force. payFromTreasury = false
--          (wages paid by the state) existed in the config and did nothing;
--          it works now, and it switches the manual button off so a click
--          can never create money.
--
--          NEW LIMITS: Config.treasury.maxWithdrawPerDay caps what one boss
--          can withdraw from a company in 24 hours (stored, so a restart does
--          not reset it; a bonus a boss pays himself counts too).
--          Config.bonuses gains minAmount, requireReason and allowSelf.
--
--          FIXED ALONG THE WAY:
--          * Config.features did nothing on the server and almost nothing in
--            the panel. Switching a module off now hides its tab and buttons
--            and the server refuses its actions.
--          * The SendBonus export skipped every bonus rule (maximum,
--            cooldown, requireOnline). It runs the panel's own code now.
--          * A wage whose player left mid-payday vanished from the treasury.
--            It is refunded.
--          * Pending bonuses could be paid twice on QBox, where more than one
--            load event fires for the same login. Rows are claimed first.
--          * Config.hours was read by the code but missing from config.lua.
--          * "Wage paid" and the pending-bonus message were English only.
--          * The Overview "Announce" quick action opened nothing.
--          * The console warns once when the framework's own paycheck is
--            also on (employees would be paid twice).
--          New file: build/server/modules/money.lua. New table:
--          apex_bossmenu_withdrawals (created automatically).
--          New hooks: Integrations.PayPlayer and Integrations.OnPayout.
--
-- 2.5.1 -- ACE PERMISSIONS THAT WERE GRANTED READ AS DENIED. Every ace test
--          compared the native's answer to `true`, and an allowed principal
--          can come back as the integer 1, which is not equal to true in
--          Lua. On a server where that happens
--              add_ace group.admin apex_bossmenu.admin allow
--          did nothing: /bossadmin and /bossmenucreator answered "not
--          authorised", and Config.bossAces and every ace listed in
--          Config.access were ignored the same way. ESX admin groups and
--          QBCore permissions hid it, because those checks do not go
--          through the native; servers that rely on ACE alone were locked
--          out with the correct line in their server.cfg.
--
--          All ace tests now go through one function that accepts both
--          answers. Config.adminIdentifiers is matched without regard to
--          case or stray spaces. A refused command leaves one line in the
--          server console instead of only a toast, and /bossmenuwhoami
--          prints every ace the config consults with the raw answer, the
--          identifiers the player really carries, and the exact server.cfg
--          line that would let them in.
--
-- 2.5.0 -- HIGH POPULATION. On a full server (~170 players) the boss menu
--          could hold the server's main thread long enough for txAdmin to
--          stop receiving heartbeats and restart it, with the console showing
--          "Loop svMain seems hung" and a watchdog stack pointing at an
--          apex_bossmenu event. Nothing was wrong with the logic; the cost
--          was per PLAYER instead of per BOSS, so it was invisible at 30
--          slots and fatal at 170.
--
--          The live Players tab is what did it. The open panel re-polls it
--          every 2.5 seconds, and each poll walked EVERY connected player,
--          asking the framework three separate times per person (job, then
--          name, then identifier -- each one a cross-resource call that
--          serialises the whole PlayerData table) plus an admin check that
--          fetched a fourth and ran up to ten ACE lookups, purely to decide a
--          staff badge. It then discarded every row outside the viewer's own
--          company, which with the default bossSeesOwnJobOnly is nearly all
--          of them. Measured on a 170-player test server: 511 cross-resource
--          calls and 1875 ACE lookups per poll, in one loop with no yield.
--          It is now 1 and 0.
--
--          Every list reads an in-memory roster instead of the framework.
--          That roster is kept current by the framework's own job events AND
--          by a reconciliation sweep that re-checks a slice of the player
--          table at a time -- a flat cost that does not grow with player
--          count, and which also makes the roster correct on servers whose
--          job changes fire no event this resource can hear. Every remaining
--          loop over the player table yields. Fire, bonus and promote resolve
--          a player through an identifier index instead of walking the server
--          and fetching each player object to compare a string.
--
--          Also: framework, permission, job-table, export-probe and zone
--          lookups are all cached with explicit invalidation; the coord watch
--          is scoped to the company being viewed instead of broadcast to
--          everyone; the hours flush writes one batched statement per table
--          instead of one INSERT per player; payroll persists a grade in one
--          batch instead of two queries per employee; the treasury stopped
--          re-creating its row and re-reading the shadow on every balance
--          check; zone broadcasts debounce; and treasury refresh and
--          announcements go to the company rather than to all 170 players.
--          Config.performance and Config.permCacheSeconds expose the knobs.
--
--          FLOOD CONTROL: every UI callback is a net event, so the client
--          decides what runs on the server and how often. One request of a
--          given name is now allowed in flight per player, polled reads have
--          a minimum interval, and coord reports, zone requests, stash opens
--          and clock in/out are throttled. All of them still answer, so no
--          client-side callback is ever left pending.
--
--          FIXED ALONG THE WAY, all silent until now:
--          * apex_bossmenu:notify_passthrough was an unauthenticated net
--            event -- any client could send a notification to any player, or
--            to everyone at once, as fast as it could send events. It is now
--            server-callers only.
--          * apex_bossmenu:clockIn / clockOut had two handlers each, and the
--            second took the player id from the payload, so a client could
--            clock somebody else in or out. One handler now, and the payload
--            id is only honoured from server-side callers.
--          * Every employee's "total paid" was really their LAST wage: the
--            payroll upsert assigned total_paid = 0 and the follow-up UPDATE
--            then added that tick's wage on top. It accumulates now. The same
--            statement also stopped writing NULL over an employee's name when
--            the caller did not know it.
--          * The RunPayroll export triggered an event nothing has ever
--            listened for, returned a grade count and paid nobody.
--          * The multi-job history and the Logs tab used `LIMIT ?`. oxmysql
--            runs prepared statements and MySQL rejects a placeholder there,
--            so both queries errored and both lists came back empty.
--          * On QBox, half the resource listened for QBCore:Server:* /
--            qbx_core:Server:* event names that qbx_core renamed to
--            all-lowercase. FiveM event names are case-sensitive, so weekly
--            hours never started, zones were never pushed on player load and
--            pending bonuses were never drained. Both spellings are
--            registered now.
-- 2.4.3 -- TREASURY on QBCore showed 0 while the job's `bank_accounts` row
--          held a real balance. qb-banking answers GetAccountBalance out of
--          an in-memory table it loads ONCE when it starts, and only its own
--          AddMoney/RemoveMoney refresh that copy -- so a company credited by
--          any script that writes `bank_accounts` with raw SQL stayed
--          invisible to the boss menu until qb-banking itself was restarted.
--          Nothing failed, so there was no error in the server console or in
--          F8, and with societyIsSourceOfTruth on that stale 0 was written
--          back over the local shadow row as well. Framework.GetSocietyMoney
--          (shared/framework.lua) now reads `bank_accounts.account_balance`
--          directly and keeps the export as the fallback for forks whose
--          schema differs -- probed once, server-side only -- so raw-SQL and
--          export-driven credits both show up. Writes are unchanged: they
--          still go through qb-banking, which updates its cache and the table
--          together with a relative UPDATE, so no money was ever lost and no
--          data repair is needed. The shadow row self-corrects on next read.
-- 2.4.1 -- BOSS DETECTION on ESX: a job created after the base setup had no
--          boss at all, so the menu never opened for anyone on it while the
--          jobs ESX ships kept working. ESX has no per-grade isboss flag --
--          there the boss is the grade NAMED "boss" in job_grades -- but the
--          resource decided it from the grade NUMBER alone (grade >=
--          Config.jobs.defaultBossGradeMin, default 4). Every stock ESX job
--          puts its boss on grade 4, so that looked correct; a custom job
--          built with four grades has its boss on grade 3, and nobody on it
--          was ever a boss. No error, no log: the in-world marker was simply
--          never drawn and the bootstrap callback answered not_boss.
--          There is now ONE boss rule (Framework.GradeIsBoss in
--          shared/framework.lua), used by the server gate, by the in-world
--          marker and by the discovered job table so the three cannot
--          disagree: per-job override, then the NAME of the grade, then the
--          highest grade the job actually has, then the old numeric floor.
--          A job with a single grade (unemployed) is never affected. NEW in
--          Config.jobs: bossGradeNames and topGradeIsBoss. Also fixed: the
--          server gate ignored the Config.jobs.overrides bossGrades that the
--          client honoured, so an overridden job showed a marker and was
--          then refused on E; and a local job re-read can no longer undo the
--          boss verdict the server has already sent.
-- 2.4.0: NOTIFICATIONS: server error codes ('too_big', 'not_boss',
--          'insufficient_treasury'…) are translated into real sentences
--          in all five locales instead of leaking raw snake_case to the
--          player, and the message itself now takes the notification's
--          primary line instead of sitting in small grey sub-text under
--          a generic "Boss Menu" title. Unknown codes are humanised, so
--          a raw token can never reach the screen from any path.
--          UI: the built-in toast was rebuilt on the Apex design system
--          (icon tile, kind eyebrow, duration bar, glass border, inner
--          light, two-layer shadows); inputs are recessed wells and
--          keyboard focus finally has a visible ring.
--          PERFORMANCE: the resource now idles at zero. The job/boss
--          verdict is pushed BY THE SERVER on join, on zone sync and on
--          every hire/fire/promote/demote, so the client stops polling
--          the framework (it used to pull the entire core object across
--          the export boundary every 4 seconds). Coord reporting only
--          runs while a boss is actually watching the map, the panel key
--          loop and the marker render loop only exist while in use, the
--          proximity scan sleeps proportionally to the distance to the
--          nearest zone, and the 3D marker is capped at ~30 updates/s
--          and positioned with a composited transform (no per-frame
--          layout, no drop-shadow filter on the NUI page). Employee
--          portraits no longer spin a frame slot each while rendering.
--          Payroll reads every payday in ONE query instead of one per
--          job per grade. Fixed: the live Players map could go stale
--          while a boss was still watching it.
--          QBCORE: society money is now routed to the provider that
--          actually exposes the export instead of the first resource
--          that happens to be running: current qb-management dropped
--          GetAccount/AddMoney/RemoveMoney in favour of qb-banking, so
--          with syncSocietyMoney on, the balance read 0 and deposits
--          never reached the job account (silently, because a missing
--          export must never crash). The boss stash opens through the
--          current qb-inventory server export: that build removed
--          'inventory:server:OpenInventory', so the old path opened
--          nothing at all. The job list is read live via qb-core's
--          GetShared('Jobs') instead of a snapshot taken at boot, so a
--          job added afterwards is no longer invisible. Offline
--          employees are filtered in SQL instead of pulling and
--          decoding every row of `players` on each list.
-- 2.1.0: Boss access can now be granted by ACE group (Config.bossAces)
--          so a staff hierarchy (e.g. "Community Management" and above)
--          can hire/fire regardless of in-game job grade: works on ESX,
--          QBCore and QBox. FIRE now actually sticks: the fired job is
--          wiped from the employee's multi-job history so they can't
--          re-equip it from /jobs and walk back in (Config.multiJob.
--          clearHistoryOnFire). Multi-job can be fully disabled from the
--          config (no command, no keybind). NEW: weekly operating-hours
--          tracker: per-business coverage + per-employee hours, an owner
--          Hours tab, an admin god-mode report + /bosshours command, a
--          configurable weekly quota, SQL persistence and ClockIn/ClockOut
--          exports + OnClockIn/OnClockOut hooks for duty scripts.
-- 2.0.1: Fix "No such export getSharedObject in resource es_extended"
--          SCRIPT ERROR on QB/QBox servers. Indexing exports.<res>.<fn>
--          as a truthiness check (e.g. exports.es_extended.getSharedObject
--          or exports.qbx_core.GetCoreObject) RAISES a hard Lua error when
--          the resource is stopped or the export was dropped (modern QBox
--          removed GetCoreObject). All framework export lookups now route
--          through the nil-safe Framework.CallExport() (GetResourceState
--          gate + pcall), so a missing export degrades to nil instead of
--          crashing. Affected: shared/framework.lua, server/apex_lib.lua
--          (admin check), client/zones.lua (cached job).
-- 1.0.2: Fix QBCore/QBox admin detection (qbcore.god/admin/mod ACEs +
--          correct QBCore.Functions.GetPermission/HasPermission lookup),
--          so /bossadmin & /bossmenucreator work and zones can be placed.
--          Also fixed an empty job list on QBox builds without
--          GetCoreObject() (GetSharedJobs now reads qbx_core:GetJobs()).

shared_scripts {
    'shared/config.lua',
    'shared/framework.lua',
    'shared/utils.lua',
    'build/locales/en.lua',
    'build/locales/pt.lua',
    'build/locales/es.lua',
    'build/locales/fr.lua',
    'build/locales/de.lua',
    'build/locales/*.lua',
    'shared/integrations.lua',     -- readable plug-in points (edit freely)
}

client_scripts {
    'build/client/apex_lib.lua',
    'build/client/sounds.lua',
    'build/client/target.lua',
    'build/client/zones.lua',
    'build/client/editor.lua',
    'build/client/main.lua',
    'build/client/runtime.lua',
    'build/client/modules/employees.lua',
    'build/client/modules/payroll.lua',
    'build/client/modules/treasury.lua',
    'build/client/modules/players.lua',
    'build/client/modules/stash.lua',
    'build/client/modules/multijob.lua',
    'build/client/exports.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'build/server/apex_lib.lua',
    'build/server/database.lua',
    'build/server/main.lua',
    'build/server/modules/money.lua',
    'build/server/modules/jobs.lua',
    'build/server/modules/employees.lua',
    'build/server/modules/ranks.lua',
    'build/server/modules/payroll.lua',
    'build/server/modules/treasury.lua',
    'build/server/modules/bonuses.lua',
    'build/server/modules/logs.lua',
    'build/server/modules/notes.lua',
    'build/server/modules/stash.lua',
    'build/server/modules/players.lua',
    'build/server/modules/announcements.lua',
    'build/server/modules/zones.lua',
    'build/server/modules/multijob.lua',
    'build/server/modules/hours.lua',
    'build/server/exports.lua',
}

ui_page 'build/html/index.html'

files {
    'build/html/index.html',
    'build/html/css/*.css',
    'build/html/js/*.js',
    'build/html/img/*',
}

-- Only HARD requirements live here. apex_notify is intentionally
-- NOT listed: it used to be a hard dependency, which meant the boss
-- menu silently refused to start on any server that doesn't run
-- apex_notify (it looked broken with no obvious error). Notifications
-- now auto-detect at runtime and fall back to a built-in NUI toast,
-- so a notify resource is fully optional.
dependencies {
    '/server:5104',
    'oxmysql',
}

-- ===========================================================================
-- ESCROWED BUILD
-- The config, the framework bridge (society / duty / Apex Banking lookups),
-- the integration hooks, the shared helpers, the locales, the SQL, the
-- README and the licence stay readable and editable. The client and server
-- Lua is protected. The NUI is never encrypted by the Cfx escrow.
-- ===========================================================================
escrow_ignore {
    'fxmanifest.lua',
    'LICENSE',
    'README.md',
    '[SQL]/install.sql',
    'shared/config.lua',
    'shared/framework.lua',
    'shared/integrations.lua',
    'shared/utils.lua',
    'build/locales/de.lua',
    'build/locales/en.lua',
    'build/locales/es.lua',
    'build/locales/fr.lua',
    'build/locales/pt.lua',
}

provide 'apex_bossmenu'

dependency '/assetpacks'