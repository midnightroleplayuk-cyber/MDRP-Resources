# kv-recycle on QBCore

The script now detects the framework itself (`Config.Framework = 'auto'` in config.lua):
kv-core -> original behaviour, qb-core / Qbox (qb-core bridge) -> QBCore mode.
No dependencies are declared in fxmanifest.lua, so just make sure your core starts BEFORE kv-recycle in server.cfg.

## What changes on QBCore
- Notifications use `QBCore:Notify`.
- The "!" + E + Enter boxes of kv-notify are replaced by a standard GTA help prompt: "Press E <action>" (Config.Interact = 'builtin').
- Rep is stored in player metadata `recycle_xp` (works the same as on kv-core, no SQL needed).
- Death check uses `metadata.isdead` / `metadata.inlaststand`.
- Reward items show the qb-inventory "+ item" popup (if qb-inventory is running).
- /recycleadmin needs the QBCore permission set in `Config.Admin.Permission` ('admin' by default; give yourself
  `add_principal identifier.license:xxxx qbcore.admin` in server.cfg or use your usual admin setup).

## Items
Every item in config.lua must exist in `qb-core/shared/items.lua` (or ox_inventory's items if you use it).
Default QBCore already has `steel`, `iron`, `aluminum`, `copper`. Add the missing ones (and put matching .png images in your
inventory's image folder), or rename them in config.lua to items you already have (e.g. QBCore's `metalscrap` instead of `scrap_metal`):

```lua
['scrap_metal']  = { name = 'scrap_metal',  label = 'Scrap Metal',  weight = 100, type = 'item', image = 'scrap_metal.png',  unique = false, useable = false, shouldClose = false, description = 'Scrap metal' },
['silver_ingot'] = { name = 'silver_ingot', label = 'Silver Ingot', weight = 500, type = 'item', image = 'silver_ingot.png', unique = false, useable = false, shouldClose = false, description = 'Silver ingot' },
['gold_ingot']   = { name = 'gold_ingot',   label = 'Gold Ingot',   weight = 500, type = 'item', image = 'gold_ingot.png',   unique = false, useable = false, shouldClose = false, description = 'Gold ingot' },
['rusty_blade']  = { name = 'rusty_blade',  label = 'Rusty Blade',  weight = 300, type = 'item', image = 'rusty_blade.png',  unique = false, useable = false, shouldClose = false, description = 'A rusty blade' },
```

## Notes
- Needs `QBCore.Functions.CreateCallback` / `TriggerCallback` (present in qb-core). Plain Qbox without its qb-core callback compat is not covered.
- Both frameworks installed? Set `Config.Framework = 'qbcore'` (or 'kv') explicitly.
