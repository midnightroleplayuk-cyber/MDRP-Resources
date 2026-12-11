fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kv-recycle'
author 'KV'
description 'Recycle center job: 4 centers, enter via ped, clipboard ped gives collection spots, timing minigame, 30s collect, carry the box back, paid in scrap + cash. Rep per center. Works on kv-core and QBCore.'
version '1.2.0'

shared_scripts { 'config.lua', 'bridge/shared.lua' }
server_scripts { 'bridge/server.lua', 'server/main.lua', 'server/crates.lua' }
client_scripts { 'bridge/client.lua', 'client/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/script.js' }

-- no hard dependencies: kv-core / kv-notify (kv) or qb-core (QBCore) are detected at runtime, see bridge/shared.lua
