# Sky Fire Job — Installation

Sky Base, Sky Jobs Base and both hose models are included with your Fire Job purchase. Complete every setup step before testing. Download current `sky_base`, `sky_jobs_base` and `sky_firejob` from your owning Cfx.re Portal account. Copy the complete resource folders into `resources/`; keep their names and supplied files/UI.

## 1. Dependencies and startup

Configure Base's actual framework, SQL, inventory and integrations. Start those providers first. Put these permissions before the Sky starts in `server.cfg`:

```cfg
add_ace resource.sky_base command.add_ace allow
add_filesystem_permission sky_base write sky_jobs_base
add_filesystem_permission sky_base write sky_firejob

ensure sky_base
ensure sky_jobs_base
ensure sky_firejob
```

Leave `Config.AutoExecuteQuery = true` for automatic tables/upgrades. Apply the included `import.sql` manually only when you disable that option. Fully restart after startup permission changes.

## 2. Required: both hose weapons

Both nozzle models are included and use separate weapon names:

| Nozzle | Weapon | Model setting |
| --- | --- | --- |
| Normal | `WEAPON_SKY_HOSE` | `normal` |
| EU / Hohlstrahlrohr | `WEAPON_SKY_HOSE_EU` | `hohlstrahlrohr` |

**ox_inventory:** merge both names into its ignore list in `server.cfg`, **before `ensure ox_inventory`**:

```cfg
setr inventory:ignoreweapons ["WEAPON_SKY_HOSE","WEAPON_SKY_HOSE_EU"]
```

Keep any existing names in the same combined array. Current supported ox versions read this convar; editing `init.lua` is unnecessary. For older versions/other inventories, follow the full guide below. Jaksam versions exposing `IGNORED_WEAPONS` need both names in that existing table. Allow both weapons in your anticheat where it checks weapons.

Restart the whole server and reconnect after inventory/startup changes. Select the nozzle in **/jobconfig > Fire Jobs > Hose > Nozzle > Nozzle model**. Changing models returns deployed attack hoses. This is separate from water/foam selection and simple/enhanced pump panels.

## 3. Required: items and station

Register enabled Fire items using the inventory guide and copy `config/inventory` icons. Exact supplied IDs include `oil_absorbent`, `broom`, `foam_canister`, `fire_air_bottle` and `fire_protective_mask`. Add monitor/bucket/cushion/mount/divider items for those features and stock accessible shops/storage. By default, take rescue tools from a nearby fire vehicle listed in `Config.Hose.vehicles`; this mode does not require rescue-tool inventory items. In `/jobconfig > Fire Jobs > Vehicle Rescue > General`, turn off **Take tools from fire vehicles** only if you want the inventory-based mode; that mode requires the existing `glas_hammer` and `hydrualic_spreader` items.

Assign an administrator group. In `/jobconfig > Fire Jobs`, configure the actual framework job/grades, station, duty, garage and storage. Grant `/setboss <job> <topGrade>` using the real values. Keep one salary system.

Match protective clothing IDs to your uniforms. Air-cylinder refill/storage needs a metadata-capable inventory and pressure saving enabled. Place refill points under **Fire Stations**; follow the gear guide. Whitelist Sky resources in anticheat resource protection.

## 4. First in-game check

1. Join as a firefighter, go on duty and take a supported vehicle (example: `firetruk`).
2. Enhanced panel: start its engine, get out, open Hose Control, start the pump, select **Tank → Pump**, open an outlet, then take the hose. A carried hose alone does not produce water.
3. Extinguish a controlled fire. Repeat for each intended nozzle; check equipment with a second nearby player.
4. Rescue: take the required rescue tool from a configured fire vehicle, staying within the configured pickup distance (4 metres by default). Remove a window on a sufficiently damaged test vehicle, switch to the spreader and use it on **the same side**. The removed door is expected. Return the tool afterwards and test your actual repairkit.

Before updates, back up SQL/configuration and replace the complete program files. Merge settings; keep saved stations, missions, reports and player data.

- [Full installation and inventory compatibility](https://www.sky-systems.net/docs/jobs/firejob/setup/installation)
- [Safe updates](https://www.sky-systems.net/docs/jobs/firejob/setup/updating)
- [Inventory definitions](https://www.sky-systems.net/docs/jobs/firejob/reference/inventory-items)
- [Hoses and pump](https://www.sky-systems.net/docs/jobs/firejob/features/fire-and-hose-system)
- [Protective gear and air](https://www.sky-systems.net/docs/jobs/firejob/features/protective-gear-and-air)
- [Special equipment](https://www.sky-systems.net/docs/jobs/firejob/features/special-equipment)
- [Troubleshooting](https://www.sky-systems.net/docs/jobs/firejob/troubleshooting)
- [Support](https://discord.gg/sky-systems) — include versions, inventory, exact error and reproduction steps.
