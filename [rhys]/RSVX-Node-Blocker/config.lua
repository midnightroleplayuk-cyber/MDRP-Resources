Config = {}

Config.Command = 'npczones'

Config.DebugCommand = 'npczones_debug'

Config.RefreshCommand = 'npczones_refresh'

-- prints how many zones/areas are live on your own client, handy for checking the caps below
Config.StatusCommand = 'npczones_status'

Config.Ace = 'npcblocker.manage'

-- Fresh table on purpose. The old npc_blocker_zones table and zones.json are never read or migrated,
-- so whatever bad data was crashing players is left behind.
Config.Table = 'rsvx_npcblocker_zones'

Config.ClearInterval = 1500

-- Distance gate. A zone is only applied while the player is within LoadDistance of its edge and is
-- removed again beyond UnloadDistance. Keep Unload bigger than Load so standing on the border can't flap.
Config.GateInterval = 1000
Config.LoadDistance = 250.0
Config.UnloadDistance = 350.0

Config.CellSize = 2.0
Config.MaxGrid = 100

-- Ped/scenario areas. These are conservative defaults, not known engine limits, raise them if you need to.
Config.MaxRects = 24            -- areas one zone may use
Config.MaxActivePedRects = 96   -- areas live at once on one client, across all zones

-- Road nodes. GTA keeps these in a network world-state pool of 20 slots that is replayed to every joining
-- player and kicks them when full, so everything here stays well under 20 (other resources may use slots too).
-- false: never touch road nodes, vehicle-blocking zones then delete NPC cars that enter instead.
Config.RoadNodes = true
Config.MaxRoadRects = 2          -- road areas one vehicle-blocking zone may use
Config.MaxVehicleZones = 4       -- how many zones may have vehicle blocking on (MaxVehicleZones * MaxRoadRects <= MaxActiveRoadRects)
Config.MaxActiveRoadRects = 8    -- road areas live at once on one client, hard stop
Config.MaxVehicleZoneSize = 300.0 -- metres across, vehicle-blocking zones only
-- Road nodes sit at road level, which can be a little under your lowest pin, and a box that starts exactly
-- at the pin height misses them. The road box is extended this far down (metres). Keep it under any road below.
Config.RoadZPad = 3.0
-- ms between re-applying road blocks on live zones (path nodes that stream in later come back on otherwise)
Config.RoadReapplyInterval = 30000
-- metres the road box reaches past the zone edge, so the node at a junction mouth is switched off too
-- (cars that get onto the first node keep driving the whole road). Too big and it catches the main road.
Config.RoadPad = 8.0
-- true: road switches use GTA's networked version, synced to every player and held in the 20 shared slots.
-- The server picks one nearby player per vehicle zone to hold it, so usage never goes above
-- MaxVehicleZones * MaxRoadRects however many players are there. false: each player switches roads locally.
Config.RoadNetwork = true

Config.MaxZones = 100
