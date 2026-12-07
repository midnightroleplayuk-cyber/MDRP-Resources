# Apex Laundry

Standalone money-laundering machines for FiveM. Walk up to a
laundromat dryer, load it with cleaning supplies, feed in dirty
money, wait out the wash cycle, then collect the laundered cash
minus a configurable tax. Each machine can be upgraded for more
capacity and faster washes.

**Compatible with ESX Legacy, QBCore and QBox** — the framework is
auto-detected at runtime, no config change required.

This resource replaces the original VRP version: same gameplay,
rebuilt on the Apex architecture (framework bridge, Apex callback
bus, oxmysql persistence) with a fully redesigned premium NUI that
shares the `apex_banking` design system (Apex blue `#1F5EFF`).

---

## Features

- **Cleaner fuel system** — deposit a consumable item to power washes.
- **Wash cycles** — convert dirty money → clean money, time scales
  with the amount; a tax is skimmed off the top.
- **Two upgrade tracks** (5 levels each):
  - **Efficiency** — raises the maximum amount per wash.
  - **Potency** — cuts the wash time.
- **Per-machine access rules** — public, or any mix of **jobs** (with
  a minimum grade), **gangs** (minimum rank or **leader only**),
  **specific players** (sell a machine to one buyer), framework groups
  and ACE. Gangs work with **rcore_gangs**, **apex_gangs** and the
  QBCore / QBox native gangs, auto-detected.
- **Daily laundering limit** (`Config.dailyLimit`, off by default) —
  one shared daily allowance per gang, configurable reset time and
  timezone, saved in the database, shown in the UI (used / left /
  resets in), with admin reset / adjust commands.
- **Restart-safe** — running washes persist in the database and
  resume exactly where they left off.
- **5 languages** out of the box (EN, PT, ES, FR, DE).
- **In-game machine creator** — `/laundrycreator` names the machine,
  picks the model and who can use it, then places it with a ghost prop
  (rotate, height, push/pull, **invisible-prop mode**). Persisted in
  the database and synced to every player.
- **Admin panel** — `/laundryadmin` lists every machine with its state
  and rule: Teleport, Edit access, Rename, Reset, Remove, Place new.
- **Per-player Settings** — an in-menu panel to change the brand colour,
  background, position, opacity and size. Saved per-player (KVP);
  `Config.theme` is the default applied to everyone on boot.
- **Premium NUI** — animated progress ring, live capacity gauge,
  count-ups, segmented upgrade meters; re-skins from one hex
  (default palette = apex_bossmenu pink `#ff5be4`, flat / no gradients).
- **Plug-and-play integrations** — auto-detects ox_inventory /
  qb-inventory, ox_target / qb-target, and notify resources
  (apex_notify, ox_lib, okok, mythic, …). All editable in
  `shared/integrations.lua`.

---

## Installation

1. Drop `apex_laundry` into your `resources` folder.
2. Ensure **oxmysql** is started before it. The SQL table is created
   automatically on first boot (or import `[SQL]/apex_laundry.sql`).
3. Create the items — see [`installation/items.md`](installation/items.md).
4. Add to your `server.cfg`:
   ```
   ensure apex_laundry
   ```
5. Grant admins the ACE perm for `/laundryadmin`:
   ```
   add_ace group.admin apex_laundry.admin allow
   ```
6. Edit `shared/config.lua` — set your **machine locations**, items,
   economy values and theme. Restart, or run `apex_laundry_reload`
   on the server console to broadcast new locations without a
   full restart.

---

## Configuration highlights (`shared/config.lua`)

| Setting | What it does |
|---|---|
| `Config.locale` | UI language: `en` / `pt` / `es` / `fr` / `de` |
| `Config.framework` | `auto` (default) or force `esx` / `qb` / `qbx` |
| `Config.features` | Toggle whole subsystems (cleaners, washing, cancel, upgrades, blips, …) |
| `Config.items` | Item names for dirty money / clean money / cleaner |
| `Config.economy` | Base value, wash time, cleaner cost, tax %, payout & upgrade-payment accounts, caps |
| `Config.upgrades` | Efficiency / potency level tables (limits, time reduction, prices) |
| `Config.machines` | Static laundromats: id, label, coords, prop, blip, permission |
| `Config.creatorDefaultPermission` | Fallback rule for placed machines that have none saved |
| `Config.providers.gangs` | Gang system for the Gangs rule: `auto` (rcore_gangs → apex_gangs → framework), or force one |
| `Config.gangRankLabels` | Rank choices for gang systems without numeric grades (rcore_gangs) |
| `Config.creatorRemoveDistance` | Search radius of `/removelaundry` (metres) |
| `Config.markerZOffset` | Vertical offset of the floating 3D marker (negative = lower) |
| `Config.dailyLimit` | Daily laundering allowance per gang: on/off, default + per-gang limit, no-gang rule, reset hour + UTC offset, refund on cancel |
| `Config.theme` | Default palette for everyone (brand `#ff5be4`, flat). Players override via in-menu Settings |

---

## Daily laundering limit

Turn it on with `Config.dailyLimit.enabled = true`. Example: every gang
may launder **$100,000 a day**, reset at **5 AM GMT+8**:

```lua
Config.dailyLimit = {
    enabled = true, scope = 'gang', limit = 100000,
    gangLimits = { ballas = 250000 },   -- optional per-gang limit
    noGang = 'player', playerLimit = 100000,
    resetHour = 5, resetMinute = 0, utcOffset = 8,
    refundOnCancel = true,
}
```

- All members of a gang share **one** pool, on every machine.
- It counts the dirty amount fed in. A wash bigger than what is left
  is refused before any money leaves the inventory; the UI shows used
  / left / time to reset and the **Max** button stops at what is left.
- Usage is stored in `apex_laundry_daily` (created on boot): restarts
  do not refill the pool.
- Machine upgrades change capacity and speed only, never this limit.
- Players with no gang: `noGang = 'player'` (own pool of
  `playerLimit`), `'unlimited'` or `'block'`. `scope = 'player'` gives
  everyone their own pool. `Integrations.OnDailyScope` lets you build
  your own pools (orgs, several gangs together).

---

## Who can use a machine

A machine is **never tied to one player by default**: whoever passes
its access rule shares it (cleaner stock, upgrades and the running wash
belong to the machine). The rule is set in the creator menu when you
place it, or later from `/laundryadmin → Access`. A player passes when
they match **any one** branch:

| Branch | Who gets in | Typical use |
|---|---|---|
| **Public** | everyone | a city laundromat |
| **Jobs** | a job at or above a minimum grade | a gang that exists as a job |
| **Gangs** | a gang at or above a minimum rank, or **Leader only** | the gang leader buys a machine for his block |
| **Players** | the listed players only (citizenid / identifier) | you sell a machine to one person |

Mix them freely: *owners = the buyer* **plus** *gang = his crew* means
both the buyer and the whole gang can use it.

**Gang systems.** `Config.providers.gangs = 'auto'` picks, in order,
`rcore_gangs`, `apex_gangs`, then the framework's own gangs (QBCore /
QBox `PlayerData.gang`). rcore_gangs has no numeric grades, so its
ranks are *Any member* / *Privileged rank* / *Leader only* (the leader
is `superaccess`). The "Add gang…" list shows the gangs of the players
currently online (rcore has no list-all export) and you can always type
a gang name / tag by hand. Any other gang script: override
`Integrations.OnGetPlayerGang` in `shared/integrations.lua`.

**Finding a player's identifier.** Pick them from the "Add online
player…" list while they are on, or have them run `/laundrywhoami`,
which prints their identifier, gang and rank, and the verdict + reason
for every machine.

In `shared/config.lua` the same rules look like:

```lua
permission = { gangs  = { ballas = 'leader' } }      -- leader only
permission = { gangs  = { ballas = 0 } }             -- whole gang
permission = { owners = { 'ABC12345' } }             -- one buyer
permission = { jobGrades = { police = 3 } }          -- job, grade 3+
```

---

## Commands

| Command | Who | Description |
|---|---|---|
| `/laundryadmin` | admin | **Admin panel**: every machine with state + rule; Teleport, Edit access, Rename, Reset, Remove, Place new |
| `/laundrycreator` | admin | Place a new laundromat: name, model, access, then the ghost prop (scroll = rotate, shift+scroll = push/pull, ↑/↓ = height, **G = invisible**, E = place, X = cancel) |
| `/removelaundry` | admin | Delete the closest placed laundromat (within `Config.creatorRemoveDistance`); for anything further use the panel |
| `/laundrywhoami` | anyone | Print how the script sees you: group / ACE / job / gang / identifier, and ACCESS or DENIED (with the reason) per machine |
| `laundryadmin list` | console | List every machine with its rule |
| `laundryadmin info <machineId>` | console | Print a machine's rule + state |
| `laundryadmin reset <machineId>` | console / admin | Wipe a machine's saved state |
| `laundryadmin daily list` | console / admin | Every daily pool used today, and time to the next reset |
| `laundryadmin daily info <target>` | console / admin | A pool's limit, used and left |
| `laundryadmin daily reset <target>` | console / admin | Set today's usage back to 0 |
| `laundryadmin daily set <target> <used>` | console / admin | Set today's usage |
| `laundryadmin daily add <target> <amount>` | console / admin | Add usage (negative gives allowance back) |
| `laundryadmin daily limit <target> <amount\|default>` | console / admin | Saved per-pool limit, or back to the config value |
| `apex_laundry_reload` | console / admin | Rebuild machine list + broadcast to clients |

---

## Exports

**Client**
```lua
exports.apex_laundry:OpenMachine(machineId)
exports.apex_laundry:CloseMachine()
exports.apex_laundry:IsOpen()            --> boolean
exports.apex_laundry:CurrentMachine()    --> machineId | nil
```

**Server**
```lua
exports.apex_laundry:GetMachineState(machineId)     --> { cleaners, upgrades, progress }
exports.apex_laundry:GetMachineSnapshot(machineId)  --> NUI-shaped snapshot
exports.apex_laundry:ResetMachine(machineId)
exports.apex_laundry:CanUseMachine(src, machineId)  --> boolean
exports.apex_laundry:ExplainAccess(src, machineId)  --> boolean, reason
exports.apex_laundry:GetPlayerGang(src)             --> { provider, name, label, grade, leader } | nil
exports.apex_laundry:GetMachines()                  --> every machine (config + placed) with its rule
exports.apex_laundry:SetMachinePermission('placed_3', { gangs = { ballas = 'leader' } })
exports.apex_laundry:SetMachinePermission('placed_3', { owners = { 'ABC12345' } })

-- Daily allowance. target = 'ballas', 'gang:ballas', 'player:<identifier>' or an online server id
exports.apex_laundry:GetDailyAllowance(src)          --> { limit, used, remaining, resetIn, ... } | nil
exports.apex_laundry:GetDailyPool(target)
exports.apex_laundry:ResetDailyAllowance(target)
exports.apex_laundry:AddDailyUsage(target, amount)   -- negative = give back
exports.apex_laundry:SetDailyUsage(target, used)
exports.apex_laundry:SetDailyLimit(target, limit)    -- nil = back to config
```

---

## Integration hooks (`shared/integrations.lua`)

Open-source, escrow-safe. Override any of:
`ClientNotify`, `RegisterTargetEntity`, `Prompt`, `DrawWorldMarker`,
`OnGetPlayerGang`, `OnListGangs`, `OnDailyScope`, `CanUseMachine`, `OnWashStarted`,
`OnWashCollected`, `OnLog`.

---

## Changelog

**1.2.0**
- **Daily laundering limit** per gang (`Config.dailyLimit`, off by
  default): shared pool for all members, reset hour + UTC offset,
  per-gang limits, saved in the new `apex_laundry_daily` table.
- Washes over the remaining allowance are refused; the wash card shows
  used / left / reset countdown and Max respects it.
- Admin: `/laundryadmin daily list | info | reset | set | add | limit`
  (chat or console) + exports, logged to the admin webhook.
- New hook `Integrations.OnDailyScope`.

**1.1.0**
- Access rules gained **Gangs** (rcore_gangs / apex_gangs / QB gangs,
  minimum rank or leader only) and **Players** (lock a machine to the
  people you sold it to). Both are picked in the creator menu.
- New **admin panel** on `/laundryadmin` (it used to print a usage line
  to the server console only). Teleport, Edit access, Rename, Reset,
  Remove and Place new, for config and placed machines.
- The creator menu asks for a **machine name**.
- `/laundrywhoami` now prints the identifier, gang/rank and the reason
  behind every ACCESS / DENIED, for placed machines too.
- `/removelaundry` says how far it looked and points at the panel.
- New exports: `ExplainAccess`, `GetPlayerGang`, `GetMachines`,
  `SetMachinePermission`. `[SQL]` gained the `permission` column
  (added automatically on boot for existing installs).

---

_Apex Scriptz · v1.2.0_
