# apex_bossmenu

The most complete standalone Boss Menu on the market.

## Features

- Full employee management: hire, fire, promote, demote, locate, bonus.
- Per-rank wages **and** per-rank payment schedules (each grade can pay
  at its own cadence).
- Automatic payroll loop with your own rules: pay into **cash, bank or
  any framework account**, per job if you like, on-duty only, a minimum
  time on the job, income tax, or wages paid by the state.
- One-off bonus payments to online **and** offline employees (offline
  bonuses are queued and delivered on the next login).
- Society treasury: deposit, withdraw, balance and full history, from
  cash or bank, with an optional daily withdrawal limit per boss.
- **One company account with Apex Banking**: run apex_banking 2.3.1+ and
  the treasury IS the bank's company account (same balance, IBAN and
  history).
- Boss notebook: pinned notes everyone in the company can read.
- Private boss stash (ox / qb / qs / ps / codem / origen / tgiann / mf /
  chezza inventories).
- **Players tab with live GTA V map**: see online players, their job,
  vehicle and live coordinates in real time.
- Boss-driven announcements broadcast to every online employee.
- Weekly operating-hours tracker with a quota per business.
- Audit log of every action + Discord webhook integration.
- Multi-framework: ESX Legacy, QBCore, QBox.
- Multi-language locales: EN / PT / ES / FR / DE.
- Optional integrations: ox_target, qb-target, ox_inventory,
  qb-inventory, apex_notify, ox_lib, okokNotify, mythic_notify.
- Personal + admin theme broadcast (matches apex_banking palette).

## Installation

1. Drop the folder into your `resources` folder.
2. (Optional) Import `[SQL]/install.sql`. The tables also auto-create
   on first start.
3. `ensure apex_bossmenu` in `server.cfg` **after** your framework and
   `oxmysql` (and after `apex_banking` if you use it).
4. Admin access (needed to place boss zones with `/bossmenucreator`
   and to use `/bossadmin`) is auto-detected:
   - **ESX**: players in the `admin` / `superadmin` group.
   - **QBCore**: players with the `god` / `admin` / `mod` permission
     (the `qbcore.god` / `qbcore.admin` / `qbcore.mod` ACEs).
   - **QBox**: players in `group.admin` / `group.mod`.

   If your staff use a different setup, grant them the dedicated ACE
   (works on every framework):
   ```cfg
   add_ace group.admin apex_bossmenu.admin allow
   ```
   Not sure why you aren't recognised? Run `/bossmenuwhoami` in-game.
   It prints to the **server console** every ace the config looks for
   with the raw answer the server gave, the identifiers you really
   carry (and whether `Config.adminIdentifiers` matches one of them),
   and the exact `server.cfg` line that would let you in.

   Three things that catch people out:
   - `server.cfg` is only read when the **server** starts. Restarting
     the resource does not apply a new `add_ace` line; restart the
     server, or type the line into the live console.
   - `add_ace group.admin apex_bossmenu.admin allow` only helps players
     who are **in** `group.admin`. If you are not sure you are, grant it
     to yourself directly:
     `add_ace identifier.license:YOUR_LICENSE apex_bossmenu.admin allow`
   - A `discord:` entry in `Config.adminIdentifiers` only matches when
     Discord was running and linked **before** FiveM started.

## Opening the menu

There is **no `/boss` command**. A boss opens the menu by walking up to
an in-world **boss zone** and pressing **[E]** (or via target / textui,
see `Config.interaction`). An admin places these zones once with
`/bossmenucreator`. If no zone exists for a job, that job's bosses have
no way to open the menu, so create at least one zone per company.

> Prefer a keybind/command instead? The client export
> `exports.apex_bossmenu:Open()` opens the menu for the caller (it still
> validates that they're a boss), so you can bind it yourself.

## Commands

| Command | Who | What |
|---|---|---|
| `/bossadmin` | Admins (ACE) | Opens the boss menu in admin mode (sees every job). |
| `/bossmenucreator` | Admins (ACE) | In-world zone editor: place the boss-menu zones. |
| `/bosshours` | Admins | Weekly operating-hours report in the console. |
| `/bossmenuwhoami` | Anyone | Prints why you are / aren't treated as an admin (to server console). |
| `/bossmenudebug` | Anyone | Prints the zones the client currently sees + your distance to each. |
| `/bossmenuresync` | Anyone | Re-requests the zone list from the server. |
| `apex_bossmenu_reload` | Console / Admin | Refreshes jobs, ranks, permissions and caches. |

## Configuration

Everything user-facing lives in `shared/config.lua`. Every module can
be switched off in `Config.features` without losing its database
state: its tab and buttons hide and the server refuses its actions.

### Money: where it goes

Every payment has its own account. `'cash'` and `'bank'` work on ESX,
QBCore and QBox; any other name is passed to your framework as written
(`'black_money'`, `'crypto'`, ...).

| Setting | What it decides |
|---|---|
| `Config.payroll.account` | the account wages are paid into |
| `Config.payroll.accountByJob` | a different account for specific jobs |
| `Config.bonuses.account` | the account bonuses (and pending bonuses) are paid into |
| `Config.treasury.depositAccounts` | where a boss's deposit comes from |
| `Config.treasury.withdrawAccounts` | where a boss's withdrawal goes |

With two accounts in `depositAccounts` / `withdrawAccounts` the boss
picks Cash or Bank with a switch in the Treasury tab. A config from
before 2.6.0 has none of these keys and keeps paying cash.

### Payroll rules

| Setting | Effect |
|---|---|
| `enabled` | automatic paydays (false = manual payroll only) |
| `payFromTreasury` | `true` = the company pays, `false` = the state pays |
| `requireOnDuty` | only employees on duty are paid (QB/QBox `onduty`, ESX Legacy `onDuty`, or `Config.hours` clock-ins in `'duty'` mode) |
| `minMinutesOnJob` | no wage for someone who just logged in |
| `tax` | income tax withheld from every wage, paid into a chosen treasury |
| `allowManualRun` / `manualRunCooldown` | the "Run payroll now" button |
| `notify` | the "Salary paid" notification |

The Payroll tab shows the rules in force for the company.

> ESX, QBCore and QBox also pay salaries on their own from the same grade
> salary. Keep only ONE payroll running, or employees are paid twice. The
> console reminds you at boot (`Config.payroll.warnFrameworkPaycheck`).

### Treasury and Apex Banking

`Config.treasury.provider` decides where the company money lives:

| Value | Treasury |
|---|---|
| `'auto'` (default) | Apex Banking when apex_banking is running, otherwise the society settings |
| `'apex_banking'` | always the Apex Banking company account (moves pause while the bank is stopped) |
| `'society'` | the framework society account (`syncSocietyMoney` / `societyIsSourceOfTruth`) |
| `'local'` | this menu's own ledger only |

**With Apex Banking** the boss menu treasury and the bank's company
account are one account: same balance, same IBAN, same history. Deposits
at the bank show up here; paydays, bonuses and withdrawals made here show
up in the bank's company ledger, and wages / bonuses paid to `'bank'`
appear in each employee's bank history. With **apex_banking 2.3.2+** the
bank also hands payroll over to the boss menu (no double salaries),
sends bonuses made at the bank through the boss menu rules, and applies
`maxWithdrawPerDay` to withdrawals made at the bank.

### Limits

- `Config.treasury.maxWithdrawPerDay`: most one boss may withdraw from a
  company in 24 hours (stored, so a restart does not reset it). A bonus a
  boss pays himself counts too. Admins skip it (`adminBypassLimits`).
- `Config.bonuses`: `minAmount`, `maxAmount`, `cooldownSecs`,
  `requireOnline`, `requireReason`, `allowSelf`.

### Framework

`Config.framework = 'auto'` auto-detects ESX Legacy, QBCore **and QBox
(qbx_core)**. Force one with `'esx'` / `'qb'` / `'qbx'` only if you run
several cores at once.

### Notifications

`apex_notify` is **optional**: it is not a hard dependency, so the menu
starts even on servers that don't run it.

Pick a provider with `Config.providers.notify`:

| Value | Behaviour |
|---|---|
| `'auto'` (default) | Detect a notify script automatically (apex_notify → ox_lib → okokNotify → mythic_notify → your custom one → ESX → QB), then fall back to a **built-in NUI toast** so a notification is never lost. |
| `'apex_notify'` / `'ox_lib'` / `'okok'` / `'mythic'` / `'esx'` / `'qb'` | Force that specific provider. |
| `'custom'` | Use **your own** notify resource: see below. |
| `'none'` | Disable notifications entirely. |

`Config.notify.fallbackToBuiltin` (default `true`) controls whether the
built-in toast shows when the chosen provider is missing.

**Custom notify**: point the menu at any notify script without editing
protected files. In `Config.notify.custom`:

```lua
custom = {
    -- exports['my_notify']:Notify(message, type, duration)
    resource = 'my_notify',
    export   = 'Notify',
    args     = { '@message', '@type', '@duration' },
    -- or, event-based: TriggerEvent('my_notify:show', message, type)
    event    = '',
}
```

Tokens `@message`, `@type`, `@title`, `@duration` are replaced with the
real values in the order your notify expects; any other entry is passed
through literally. For full control you can instead implement
`Integrations.Notify(message, kind, title, duration)` in
`shared/integrations.lua` and `return true` once you've handled it.

## Exports

```lua
-- Server
exports.apex_bossmenu:IsBoss(source, job?)              -- bool
exports.apex_bossmenu:GetTreasury(job)                   -- number
exports.apex_bossmenu:AddTreasury(job, amount, label?)
exports.apex_bossmenu:RemoveTreasury(job, amount, label?) -- false when it cannot cover it
exports.apex_bossmenu:GetEmployees(job)                  -- array
exports.apex_bossmenu:SendBonus(actorSrc, identifier, amount, reason) -- same rules as the panel
exports.apex_bossmenu:RunPayroll(job)                    -- employees paid
exports.apex_bossmenu:GetSalaryAccount(job)              -- 'cash' | 'bank' | ...
exports.apex_bossmenu:IsTreasuryLinked()                 -- true while linked to Apex Banking
exports.apex_bossmenu:Log(category, payload)

-- Client
exports.apex_bossmenu:Open()
exports.apex_bossmenu:Close()
exports.apex_bossmenu:IsOpen()                            -- bool
```

## Integration hooks

Open-source plug-in points live in `shared/integrations.lua`:

- `Integrations.OnLog(payload)`: fires for every boss action.
- `Integrations.OnEmployeeUpdate(payload)`: an employee joins or changes job.
- `Integrations.OnBeforePayroll(payload)`: return `false` to skip a
  payment or a number to override the wage for one tick.
- `Integrations.PayPlayer(payload)`: take over a payment (e.g. your own
  banking resource). `true` = paid, `false` = failed, `nil` = default.
- `Integrations.OnPayout(payload)`: fires after every payment to a player
  (salary, bonus, withdrawal), e.g. for a bank statement.
- `Integrations.OnClockIn` / `OnClockOut`: operating-hours sessions.
- `Integrations.OnBossMenuToggle(payload)`: client side, opens / closes.
- `Integrations.OnVehicleSpawn(payload)`: spawn a society vehicle.

## Credits

- Map tiles: gtamap.xyz Atlas style.
- Built to share the colour palette and visual language of apex_banking.
