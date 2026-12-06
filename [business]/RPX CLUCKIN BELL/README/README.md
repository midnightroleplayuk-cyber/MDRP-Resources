# RPX Cluckin' Bell Job (`rpxcluckinjob`)

Made by **RPX**

- 🌐 Website: https://rpx.tebex.io/
- 💬 Discord: https://discord.gg/EdYPhrHGr7

---

## MLO

This resource is pre-configured for the following MLO:

https://mods-zone.tebex.io/package/7453439

All coordinates in `shared/config.lua` (kiosks, duty location, stations, stashes, tills, blip, etc.) can be changed to fit a different MLO or location — just update the `vector3`/`vector4` values for each entry to match your own map.

## Features

- Duty system (clock in/out)
- Boss menu
- Kitchen stashes, stock room, food warmer, collection trays
- Prep Station, Fryer, Assembly Station, Dessert Station
- Drink Machine and Coffee Machine
- Customer order kiosk, staff POS till, Kitchen Display System (KDS)
- Stock transfer and manager supply ordering
- Billing (cash / bank)
- Blips, target zones (ox_target / qb-target), NPC duty/manager peds
- Server-side validation on crafting, billing, and stock actions

## Supported Frameworks

- QB-Core
- Qbox

## Supported Inventories

- ox_inventory
- qs-inventory
- ps-inventory
- qb-inventory
- codem-inventory

## Supported Target Systems

- ox_target
- qb-target

## Installation

1. Drop the `rpxcluckinjob` folder into your resources directory.
2. Add to `server.cfg` after your inventory/banking resources and ox_lib/oxmysql:
   ```
   ensure ox_lib
   ensure oxmysql
   ensure ox_target
   ensure rpxcluckinjob
   ```
3. Add every item referenced in `shared/items.lua` to your inventory's item list.
4. Add the `cluckinjob` job to your framework's jobs list.
5. Start the resource — the required MySQL tables are created automatically, no manual SQL needed.

## Support

For setup help, configuration questions, or support, join the Discord:
https://discord.gg/hZDMAB8n4B
